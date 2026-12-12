import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/database_schema.dart';

void main() {
  final hasSqliteCli = Process.runSync('which', ['sqlite3']).exitCode == 0;

  group('DatabaseSchema DDL & v1->v2 migration', () {
    test('v1 -> v2 upgrade matches fresh create tables and enforces foreign keys', () async {
      if (!hasSqliteCli) {
        markTestSkipped('sqlite3 CLI not available on host.');
        return;
      }

      final tempDir = await Directory.systemTemp.createTemp('jslab_db_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final migratedDb = '${tempDir.path}/migrated.db';
      final freshDb = '${tempDir.path}/fresh.db';

      ProcessResult runSqlRaw(String dbPath, String sql) {
        final sqlFile = File('${tempDir.path}/query.sql')
          ..writeAsStringSync(sql);
        return Process.runSync('sqlite3', [dbPath, '.read ${sqlFile.path}']);
      }

      String runSql(String dbPath, String sql) {
        final res = runSqlRaw(dbPath, sql);
        if (res.exitCode != 0) {
          fail('sqlite3 failed: ${res.stderr}\nSQL:\n$sql');
        }
        return (res.stdout as String).trim();
      }

      // 1. Create v1 database and insert sample data before migration.
      final v1Sql = [
        'PRAGMA foreign_keys = ON;',
        ...DatabaseSchema.v1Statements.map((s) => '$s;'),
        "INSERT INTO projects (id, name, created_at, updated_at) VALUES ('p1', 'Counter', 100, 100);",
        "INSERT INTO project_files (id, project_id, path, file_type, content, updated_at) VALUES ('f1', 'p1', 'main.js', 'javascript', 'console.log(1);', 100);",
      ].join('\n');
      runSql(migratedDb, v1Sql);

      // 2. Run v1 -> v2 migration.
      final upgradeSql = [
        'PRAGMA foreign_keys = ON;',
        ...DatabaseSchema.statementsForUpgrade(1, 2).map((s) => '$s;'),
        "INSERT INTO daily_challenge_state (challenge_date, challenge_id, selected_option, answered_correctly, completed_at) VALUES ('2026-12-12', 'dc_1', 1, 1, 200);",
      ].join('\n');
      runSql(migratedDb, upgradeSql);

      // 3. Create fresh v2 database directly.
      final freshSql = [
        'PRAGMA foreign_keys = ON;',
        ...DatabaseSchema.statementsForCreate().map((s) => '$s;'),
      ].join('\n');
      runSql(freshDb, freshSql);

      final migratedTables = runSql(
        migratedDb,
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name;",
      );
      final freshTables = runSql(
        freshDb,
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name;",
      );
      expect(migratedTables, freshTables);
      expect(migratedTables, contains('daily_challenge_state'));
      expect(migratedTables, contains('lesson_progress'));

      // 4. Verify ON DELETE CASCADE removes project_files when project deleted.
      runSql(
        migratedDb,
        "PRAGMA foreign_keys = ON; DELETE FROM projects WHERE id='p1';",
      );
      final remainingFiles = runSql(
        migratedDb,
        'SELECT COUNT(*) FROM project_files;',
      );
      expect(remainingFiles, '0');

      // 5. Verify CHECK constraint rejects invalid lesson status.
      final badInsert = runSqlRaw(
        migratedDb,
        "INSERT INTO lesson_progress (lesson_id, content_version, level, module_id, status, last_opened_at) VALUES ('l1', 1, 1, 'm1', 'invalid_status', 100);",
      );
      expect(badInsert.exitCode, isNot(0));
    });
  });
}
