import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/backup/data/backup_service.dart';
import 'package:js_first_principles_dom_lab/features/backup/domain/app_backup.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryTables implements BackupTables {
  _MemoryTables(this.tables);

  Map<String, List<Map<String, Object?>>> tables;

  @override
  Future<Map<String, List<Map<String, Object?>>>> readAll() async => {
    for (final e in tables.entries) e.key: [...e.value],
  };

  @override
  Future<void> replaceAll(Map<String, List<Map<String, Object?>>> t) async {
    tables = {
      for (final e in t.entries) e.key: [...e.value],
    };
  }
}

final _when = DateTime(2026, 12, 21, 10, 30);

void main() {
  late _MemoryTables tables;
  late BackupService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'settings.themeMode': 'dark',
      'settings.codeFontSize': 16.0,
      'settings.lineNumbers': true,
      'engagement.v1': '{"streak":3}',
      'compiler.workspace.v1': '{"files":{}}',
      'pro.removeAds': true,
      'unrelated.key': 'x',
    });
    tables = _MemoryTables({
      'lesson_progress': [
        {'lesson_id': 'l1', 'mastery_score': 0.5, 'status': 'in_progress'},
      ],
      'assessment_attempts': [
        {'id': 'a1', 'passed': 0, 'score': 0.0, 'submitted_answer': null},
      ],
    });
    service = BackupService(tables: tables, clock: () => _when);
  });

  test(
    'a backup holds tables and learning preferences, not purchases',
    () async {
      final backup = AppBackup.decode(await service.export());
      expect(backup.createdAt, _when);
      expect(backup.tables['lesson_progress']!.single['lesson_id'], 'l1');
      expect(backup.preferences, {
        'settings.themeMode': 'dark',
        'settings.codeFontSize': 16.0,
        'settings.lineNumbers': true,
        'engagement.v1': '{"streak":3}',
        'compiler.workspace.v1': '{"files":{}}',
      });
    },
  );

  test('restoring brings everything back and leaves purchases alone', () async {
    final saved = await service.export();
    tables.tables = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setBool('pro.removeAds', false);
    await prefs.setString('settings.themeMode', 'light');
    await prefs.setString('settings.wordWrap', 'leftover');

    final summary = await service.restore(saved);

    expect(tables.tables['lesson_progress']!.single['mastery_score'], 0.5);
    expect(
      tables.tables['assessment_attempts']!.single['submitted_answer'],
      isNull,
    );
    expect(prefs.getString('settings.themeMode'), 'dark');
    expect(prefs.getDouble('settings.codeFontSize'), 16.0);
    expect(prefs.getBool('settings.lineNumbers'), isTrue);
    expect(prefs.getString('engagement.v1'), '{"streak":3}');
    // Settings not in the backup go back to their defaults.
    expect(prefs.containsKey('settings.wordWrap'), isFalse);
    // Purchases come from Google Play, not from a file.
    expect(prefs.getBool('pro.removeAds'), isFalse);
    expect(summary.createdAt, _when);
    expect(summary.lessons, 1);
    expect(summary.answers, 1);
  });

  group('a file that is not a backup is refused, and nothing changes', () {
    for (final (name, text) in [
      ('not JSON', 'hello'),
      ('another app', jsonEncode({'app': 'other', 'format': 1})),
      (
        'a newer format',
        jsonEncode({
          'app': AppBackup.appId,
          'format': AppBackup.currentFormat + 1,
          'createdAt': _when.toIso8601String(),
          'tables': {},
          'preferences': {},
        }),
      ),
      (
        'a broken table',
        jsonEncode({
          'app': AppBackup.appId,
          'format': 1,
          'createdAt': _when.toIso8601String(),
          'tables': {'lesson_progress': 'oops'},
          'preferences': {},
        }),
      ),
      (
        'an unknown table',
        jsonEncode({
          'app': AppBackup.appId,
          'format': 1,
          'createdAt': _when.toIso8601String(),
          'tables': {'users; DROP TABLE x': []},
          'preferences': {},
        }),
      ),
    ]) {
      test(name, () async {
        final before = await tables.readAll();
        await expectLater(
          service.restore(text),
          throwsA(isA<BackupFormatException>()),
        );
        expect(await tables.readAll(), before);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('settings.themeMode'), 'dark');
      });
    }
  });

  test(
    'preferences outside the backed-up groups are ignored on restore',
    () async {
      final text = jsonEncode({
        'app': AppBackup.appId,
        'format': 1,
        'createdAt': _when.toIso8601String(),
        'tables': <String, Object?>{},
        'preferences': {'pro.removeAds': true, 'settings.themeMode': 'light'},
      });
      await service.restore(text);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('pro.removeAds'), isTrue); // unchanged from setUp
      expect(prefs.getString('settings.themeMode'), 'light');
    },
  );

  test('the file name carries the date', () {
    expect(backupFileName(_when), 'js-lab-backup-2026-12-21.json');
  });
}
