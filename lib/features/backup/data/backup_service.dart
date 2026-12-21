import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/app_backup.dart';

export '../domain/app_backup.dart' show BackupFormatException, backupFileName;

/// The learner's database tables, read and replaced as a whole.
abstract interface class BackupTables {
  Future<Map<String, List<Map<String, Object?>>>> readAll();

  /// Empties every backed-up table and fills it from [tables], all or nothing.
  Future<void> replaceAll(Map<String, List<Map<String, Object?>>> tables);
}

class SqliteBackupTables implements BackupTables {
  SqliteBackupTables(this._database);

  final AppDatabase _database;

  @override
  Future<Map<String, List<Map<String, Object?>>>> readAll() async {
    final db = await _database.open();
    return {
      for (final table in AppBackup.tableNames) table: await db.query(table),
    };
  }

  @override
  Future<void> replaceAll(
    Map<String, List<Map<String, Object?>>> tables,
  ) async {
    await _database.runWrite((db) async {
      await db.transaction((txn) async {
        // Children before parents, for the foreign keys.
        for (final table in ['project_files', ...AppBackup.tableNames]) {
          await txn.delete(table);
        }
        for (final table in [
          ...AppBackup.tableNames.where((t) => t != 'project_files'),
          'project_files',
        ]) {
          final rows = tables[table];
          if (rows == null || rows.isEmpty) continue;
          // Only columns this version has, so a backup from an older or
          // newer version still restores what both know.
          final columns = {
            for (final c in await txn.rawQuery('PRAGMA table_info($table)'))
              c['name'] as String,
          };
          final batch = txn.batch();
          for (final row in rows) {
            batch.insert(table, {
              for (final e in row.entries)
                if (columns.contains(e.key)) e.key: e.value,
            }, conflictAlgorithm: ConflictAlgorithm.replace);
          }
          await batch.commit(noResult: true);
        }
      });
    });
  }
}

final backupServiceProvider = Provider<BackupService>(
  (ref) =>
      BackupService(tables: SqliteBackupTables(ref.watch(appDatabaseProvider))),
);

/// What a restore brought back, for the message afterwards.
class RestoreSummary {
  const RestoreSummary({
    required this.createdAt,
    required this.lessons,
    required this.answers,
  });

  final DateTime createdAt;
  final int lessons;
  final int answers;
}

/// Writes and restores backups. Everything stays on the device unless the
/// learner saves the file somewhere else.
class BackupService {
  BackupService({required this.tables, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final BackupTables tables;
  final DateTime Function() _clock;

  /// The name to save a backup made now under, from the same clock as the
  /// backup's own date.
  String fileName() => backupFileName(_clock());

  Future<String> export() async {
    final prefs = await SharedPreferences.getInstance();
    return AppBackup(
      createdAt: _clock(),
      tables: await tables.readAll(),
      preferences: {
        for (final key in prefs.getKeys())
          if (AppBackup.isBackedUpPreference(key)) key: prefs.get(key),
      },
    ).encode();
  }

  /// Replaces this device's progress with the backup's. The file is checked
  /// in full first, so a bad file changes nothing.
  Future<RestoreSummary> restore(String text) async {
    final backup = AppBackup.decode(text);
    await tables.replaceAll(backup.tables);
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (AppBackup.isBackedUpPreference(key)) await prefs.remove(key);
    }
    for (final MapEntry(:key, :value) in backup.preferences.entries) {
      switch (value) {
        case final String v:
          await prefs.setString(key, v);
        case final bool v:
          await prefs.setBool(key, v);
        case final int v:
          await prefs.setInt(key, v);
        case final double v:
          await prefs.setDouble(key, v);
        case final List<Object?> v:
          await prefs.setStringList(key, v.cast<String>());
      }
    }
    return RestoreSummary(
      createdAt: backup.createdAt,
      lessons: backup.tables['lesson_progress']?.length ?? 0,
      answers: backup.tables['assessment_attempts']?.length ?? 0,
    );
  }
}
