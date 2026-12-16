import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// Explicit exception thrown when device storage is full or database writes fail.
class StorageFullException implements Exception {
  const StorageFullException(this.message);
  final String message;

  @override
  String toString() => 'StorageFullException: $message';
}

class AppDatabaseException implements Exception {
  const AppDatabaseException(this.message, {this.cause});
  final String message;
  final Object? cause;

  @override
  String toString() => 'AppDatabaseException: $message';
}

enum DatabaseHealthState {
  uninitialized,
  healthy,
  recoveredFromCorruption,
  storageFull,
  error,
}

@immutable
class DatabaseStorageStats {
  const DatabaseStorageStats({
    required this.lessonProgressCount,
    required this.assessmentAttemptCount,
    required this.projectCount,
    required this.snippetCount,
    required this.bookmarkCount,
    required this.activityCount,
    required this.dailyChallengeCount,
  });

  const DatabaseStorageStats.empty()
    : lessonProgressCount = 0,
      assessmentAttemptCount = 0,
      projectCount = 0,
      snippetCount = 0,
      bookmarkCount = 0,
      activityCount = 0,
      dailyChallengeCount = 0;

  final int lessonProgressCount;
  final int assessmentAttemptCount;
  final int projectCount;
  final int snippetCount;
  final int bookmarkCount;
  final int activityCount;
  final int dailyChallengeCount;

  int get totalRecords =>
      lessonProgressCount +
      assessmentAttemptCount +
      projectCount +
      snippetCount +
      bookmarkCount +
      activityCount +
      dailyChallengeCount;
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() {
    db.close();
  });
  return db;
});

/// Manages SQLite lifecycle, migrations, foreign keys, storage-full errors,
/// and corruption recovery for offline learning data.
class AppDatabase {
  Database? _db;
  DatabaseHealthState _healthState = DatabaseHealthState.uninitialized;
  String? _lastError;

  DatabaseHealthState get healthState => _healthState;
  String? get lastError => _lastError;
  bool get isOpen => _db?.isOpen ?? false;

  /// Shares one in-flight open between concurrent callers (for example the
  /// dashboard's parallel reads on first launch) so the file and its
  /// migrations are only opened once.
  Future<Database>? _opening;

  Future<Database> open({String? overridePath}) {
    final db = _db;
    if (db != null && db.isOpen) return Future.value(db);
    return _opening ??= _openOnce(overridePath: overridePath).whenComplete(
      () => _opening = null,
    );
  }

  Future<Database> _openOnce({String? overridePath}) async {

    final dbPath =
        overridePath ??
        p.join(await getDatabasesPath(), DatabaseSchema.databaseFileName);

    try {
      _db = await _openAtPath(dbPath);
      if (_healthState == DatabaseHealthState.uninitialized) {
        _healthState = DatabaseHealthState.healthy;
      }
      return _db!;
    } on DatabaseException catch (e) {
      if (_isStorageFullError(e)) {
        _healthState = DatabaseHealthState.storageFull;
        _lastError = 'Device storage is full. Free space on your Android device before saving new progress.';
        throw StorageFullException(_lastError!);
      }

      // Attempt safe corruption recovery by moving the damaged file aside.
      if (overridePath == null || overridePath != inMemoryDatabasePath) {
        try {
          final file = File(dbPath);
          if (await file.exists()) {
            final backupPath =
                '$dbPath.corrupt.${DateTime.now().millisecondsSinceEpoch}';
            await file.rename(backupPath);
          }
          _db = await _openAtPath(dbPath);
          _healthState = DatabaseHealthState.recoveredFromCorruption;
          _lastError =
              'Local database was damaged and had to be recreated cleanly.';
          return _db!;
        } catch (recoveryErr) {
          _healthState = DatabaseHealthState.error;
          _lastError = 'Unable to open or recover local database: $recoveryErr';
          throw AppDatabaseException(_lastError!, cause: recoveryErr);
        }
      }

      _healthState = DatabaseHealthState.error;
      _lastError = 'Database error: $e';
      throw AppDatabaseException(_lastError!, cause: e);
    }
  }

  Future<Database> _openAtPath(String dbPath) {
    return openDatabase(
      dbPath,
      version: DatabaseSchema.currentVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        final batch = db.batch();
        for (final sql in DatabaseSchema.statementsForCreate()) {
          batch.execute(sql);
        }
        await batch.commit(noResult: true);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        final batch = db.batch();
        for (final sql in DatabaseSchema.statementsForUpgrade(
          oldVersion,
          newVersion,
        )) {
          batch.execute(sql);
        }
        await batch.commit(noResult: true);
      },
    );
  }

  Future<T> runWrite<T>(Future<T> Function(Database db) action) async {
    final db = await open();
    try {
      return await action(db);
    } on DatabaseException catch (e) {
      if (_isStorageFullError(e)) {
        _healthState = DatabaseHealthState.storageFull;
        _lastError = 'Device storage is full. Could not save changes to local SQLite database.';
        throw StorageFullException(_lastError!);
      }
      throw AppDatabaseException('Database write failed: $e', cause: e);
    }
  }

  Future<DatabaseStorageStats> getStorageStats() async {
    final db = await open();
    Future<int> countTable(String table) async {
      final rows = await db.rawQuery('SELECT COUNT(*) AS c FROM $table');
      return Sqflite.firstIntValue(rows) ?? 0;
    }

    return DatabaseStorageStats(
      lessonProgressCount: await countTable('lesson_progress'),
      assessmentAttemptCount: await countTable('assessment_attempts'),
      projectCount: await countTable('projects'),
      snippetCount: await countTable('snippets'),
      bookmarkCount: await countTable('bookmarks'),
      activityCount: await countTable('activity_log'),
      dailyChallengeCount: await countTable('daily_challenge_state'),
    );
  }

  Future<void> clearTemporaryActivity() async {
    await runWrite((db) async {
      await db.delete('activity_log');
    });
  }

  Future<void> resetAllData() async {
    await runWrite((db) async {
      await db.transaction((txn) async {
        await txn.delete('project_files');
        await txn.delete('projects');
        await txn.delete('lesson_progress');
        await txn.delete('assessment_attempts');
        await txn.delete('snippets');
        await txn.delete('bookmarks');
        await txn.delete('activity_log');
        await txn.delete('daily_challenge_state');
      });
    });
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }

  static bool _isStorageFullError(DatabaseException error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('sqlite_full') ||
        msg.contains('disk is full') ||
        msg.contains('no space left') ||
        msg.contains('code 13');
  }
}
