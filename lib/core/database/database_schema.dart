/// Versioned SQLite DDL and migration statements for offline learning data.
class DatabaseSchema {
  const DatabaseSchema._();

  static const int currentVersion = 2;
  static const String databaseFileName = 'js_first_principles_lab.db';

  /// Schema v1 tables and indexes.
  static const List<String> v1Statements = [
    '''
CREATE TABLE lesson_progress (
  lesson_id TEXT PRIMARY KEY,
  content_version INTEGER NOT NULL,
  level INTEGER NOT NULL,
  module_id TEXT NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('not_started', 'in_progress', 'completed')),
  mastery_score REAL NOT NULL DEFAULT 0.0,
  prediction_completed INTEGER NOT NULL DEFAULT 0,
  last_opened_at INTEGER NOT NULL,
  completed_at INTEGER
)''',
    '''
CREATE TABLE assessment_attempts (
  id TEXT PRIMARY KEY,
  assessment_id TEXT NOT NULL,
  lesson_id TEXT,
  concept_tag TEXT NOT NULL,
  attempt_type TEXT NOT NULL,
  passed INTEGER NOT NULL,
  score REAL NOT NULL,
  hints_used INTEGER NOT NULL DEFAULT 0,
  submitted_answer TEXT,
  created_at INTEGER NOT NULL
)''',
    '''
CREATE TABLE projects (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  entry_html TEXT NOT NULL DEFAULT 'index.html',
  entry_js TEXT NOT NULL DEFAULT 'main.js',
  use_es_modules INTEGER NOT NULL DEFAULT 1,
  is_built_in INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
    '''
CREATE TABLE project_files (
  id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  path TEXT NOT NULL,
  file_type TEXT NOT NULL,
  content TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE(project_id, path)
)''',
    '''
CREATE TABLE snippets (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  code TEXT NOT NULL,
  language TEXT NOT NULL,
  tags TEXT NOT NULL DEFAULT '',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
)''',
    '''
CREATE TABLE bookmarks (
  id TEXT PRIMARY KEY,
  item_type TEXT NOT NULL,
  item_id TEXT NOT NULL,
  title TEXT NOT NULL,
  subtitle TEXT NOT NULL DEFAULT '',
  created_at INTEGER NOT NULL,
  UNIQUE(item_type, item_id)
)''',
    '''
CREATE TABLE activity_log (
  id TEXT PRIMARY KEY,
  activity_type TEXT NOT NULL,
  target_id TEXT NOT NULL,
  title TEXT NOT NULL,
  detail TEXT NOT NULL DEFAULT '',
  created_at INTEGER NOT NULL
)''',
    'CREATE INDEX idx_activity_log_created_at ON activity_log(created_at DESC)',
    'CREATE INDEX idx_assessment_lesson ON assessment_attempts(lesson_id, created_at DESC)',
    'CREATE INDEX idx_project_files_project ON project_files(project_id)',
  ];

  /// Migration from v1 -> v2: daily offline challenge tracking & mastery index.
  static const List<String> v1ToV2Statements = [
    '''
CREATE TABLE daily_challenge_state (
  challenge_date TEXT PRIMARY KEY,
  challenge_id TEXT NOT NULL,
  selected_option INTEGER,
  answered_correctly INTEGER,
  completed_at INTEGER
)''',
    'CREATE INDEX idx_lesson_progress_mastery ON lesson_progress(level, mastery_score)',
  ];

  static List<String> statementsForCreate() => [
    ...v1Statements,
    ...v1ToV2Statements,
  ];

  static List<String> statementsForUpgrade(int oldVersion, int newVersion) {
    final statements = <String>[];
    if (oldVersion < 2 && newVersion >= 2) {
      statements.addAll(v1ToV2Statements);
    }
    return statements;
  }
}
