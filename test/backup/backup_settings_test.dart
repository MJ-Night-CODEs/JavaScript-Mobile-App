import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/backup/data/backup_files.dart';
import 'package:js_first_principles_dom_lab/features/backup/data/backup_service.dart';
import 'package:js_first_principles_dom_lab/features/backup/domain/app_backup.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass_sidebar_panel.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/shell_test_app.dart';

class _FakeFiles implements BackupFiles {
  String? savedName;
  String? savedText;
  String? toOpen;
  bool cancel = false;

  @override
  Future<bool> save(String name, String text) async {
    if (cancel) return false;
    savedName = name;
    savedText = text;
    return true;
  }

  @override
  Future<String?> open() async => cancel ? null : toOpen;
}

class _Tables implements BackupTables {
  Map<String, List<Map<String, Object?>>> tables = {
    'lesson_progress': [
      {'lesson_id': 'l1'},
    ],
  };

  @override
  Future<Map<String, List<Map<String, Object?>>>> readAll() async => tables;

  @override
  Future<void> replaceAll(Map<String, List<Map<String, Object?>>> t) async =>
      tables = t;
}

void main() {
  setUpAll(loadRoboto);

  late _FakeFiles files;
  late _Tables tables;

  Future<void> openSettings(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'engagement.v1': '{}'});
    files = _FakeFiles();
    tables = _Tables();
    useScreen(tester, const Size(412, 6000));
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
        extraOverrides: [
          backupFilesProvider.overrideWithValue(files),
          backupServiceProvider.overrideWithValue(
            BackupService(tables: tables, clock: () => DateTime(2026, 12, 21)),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final item = find.descendant(
      of: find.byType(GlassSidebarPanel),
      matching: find.text('Settings'),
    );
    await tester.ensureVisible(item);
    await tester.pumpAndSettle();
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  testWidgets('Back up progress saves a dated backup file', (tester) async {
    await openSettings(tester);
    await tester.tap(find.text('Back up progress'));
    await tester.pumpAndSettle();
    expect(files.savedName, 'js-lab-backup-2026-12-21.json');
    final backup = AppBackup.decode(files.savedText!);
    expect(backup.tables['lesson_progress']!.single['lesson_id'], 'l1');
    expect(find.textContaining('Backup saved'), findsOneWidget);
  });

  testWidgets('cancelling the save says nothing', (tester) async {
    await openSettings(tester);
    files.cancel = true;
    await tester.tap(find.text('Back up progress'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('Restore asks first, then replaces progress', (tester) async {
    await openSettings(tester);
    files.toOpen = AppBackup(
      createdAt: DateTime(2026, 11, 3),
      tables: {
        'lesson_progress': [
          {'lesson_id': 'a'},
          {'lesson_id': 'b'},
        ],
      },
      preferences: const {},
    ).encode();
    await tester.tap(find.text('Restore from backup'));
    await tester.pumpAndSettle();
    expect(find.text('Restore from a backup?'), findsOneWidget);
    await tester.tap(find.text('Choose file'));
    await tester.pumpAndSettle();
    expect(tables.tables['lesson_progress'], hasLength(2));
    expect(
      find.text('Progress restored from your backup of 3 November 2026.'),
      findsOneWidget,
    );
  });

  testWidgets('a file that is not a backup is refused with a reason', (
    tester,
  ) async {
    await openSettings(tester);
    files.toOpen = 'not a backup';
    await tester.tap(find.text('Restore from backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose file'));
    await tester.pumpAndSettle();
    expect(
      find.text('This file is not a JS First Principles backup.'),
      findsOneWidget,
    );
    expect(tables.tables['lesson_progress']!.single['lesson_id'], 'l1');
  });
}
