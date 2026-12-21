import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Why a file could not be restored, in words for the learner.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Everything a learner would miss on a new phone, as one JSON file.
@immutable
class AppBackup {
  const AppBackup({
    required this.createdAt,
    required this.tables,
    required this.preferences,
  });

  /// Marks a file as this app's backup.
  static const appId = 'js-first-principles-dom-lab';
  static const currentFormat = 1;

  /// The database tables a backup may hold. Restoring writes only these.
  static const tableNames = {
    'lesson_progress',
    'assessment_attempts',
    'projects',
    'project_files',
    'snippets',
    'bookmarks',
    'activity_log',
    'daily_challenge_state',
  };

  /// Preference groups that belong to the learner. Purchases are left out:
  /// Google Play restores those, and a file must not unlock them.
  static const preferencePrefixes = [
    'settings.',
    'engagement.',
    'compiler.',
    'guided.',
  ];

  static bool isBackedUpPreference(String key) =>
      preferencePrefixes.any(key.startsWith);

  final DateTime createdAt;
  final Map<String, List<Map<String, Object?>>> tables;
  final Map<String, Object?> preferences;

  String encode() => const JsonEncoder.withIndent(' ').convert({
    'app': appId,
    'format': currentFormat,
    'createdAt': createdAt.toIso8601String(),
    'tables': tables,
    'preferences': preferences,
  });

  /// Reads a backup, refusing anything that is not one this app can restore.
  factory AppBackup.decode(String text) {
    const notOurs = BackupFormatException(
      'This file is not a JS First Principles backup.',
    );
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw notOurs;
    }
    if (json is! Map<String, Object?> || json['app'] != appId) throw notOurs;
    final format = json['format'];
    if (format is! int || format < 1) throw notOurs;
    if (format > currentFormat) {
      throw const BackupFormatException(
        'This backup comes from a newer version of the app. Update the app, '
        'then restore it.',
      );
    }
    const damaged = BackupFormatException(
      'This backup file is damaged and cannot be restored.',
    );
    final created = DateTime.tryParse('${json['createdAt']}');
    final rawTables = json['tables'];
    final rawPrefs = json['preferences'];
    if (created == null ||
        rawTables is! Map<String, Object?> ||
        rawPrefs is! Map<String, Object?>) {
      throw damaged;
    }
    final tables = <String, List<Map<String, Object?>>>{};
    for (final MapEntry(:key, :value) in rawTables.entries) {
      if (!tableNames.contains(key) || value is! List) throw damaged;
      final rows = <Map<String, Object?>>[];
      for (final row in value) {
        if (row is! Map<String, Object?>) throw damaged;
        if (row.values.any((v) => v is Map || v is List)) throw damaged;
        rows.add(row);
      }
      tables[key] = rows;
    }
    final preferences = <String, Object?>{};
    for (final MapEntry(:key, :value) in rawPrefs.entries) {
      final ok =
          value is String ||
          value is bool ||
          value is num ||
          (value is List && value.every((v) => v is String));
      if (!ok) throw damaged;
      if (isBackedUpPreference(key)) preferences[key] = value;
    }
    return AppBackup(
      createdAt: created,
      tables: tables,
      preferences: preferences,
    );
  }
}

/// For example `js-lab-backup-2026-12-21.json`.
String backupFileName(DateTime when) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'js-lab-backup-${when.year}-${two(when.month)}-${two(when.day)}.json';
}
