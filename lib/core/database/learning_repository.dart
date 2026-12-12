import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

enum LessonCompletionStatus {
  notStarted,
  inProgress,
  completed;

  String get wireValue => switch (this) {
    LessonCompletionStatus.notStarted => 'not_started',
    LessonCompletionStatus.inProgress => 'in_progress',
    LessonCompletionStatus.completed => 'completed',
  };

  static LessonCompletionStatus fromWire(String? raw) => switch (raw) {
    'in_progress' => LessonCompletionStatus.inProgress,
    'completed' => LessonCompletionStatus.completed,
    _ => LessonCompletionStatus.notStarted,
  };
}

@immutable
class LessonProgressRecord {
  const LessonProgressRecord({
    required this.lessonId,
    required this.contentVersion,
    required this.level,
    required this.moduleId,
    required this.status,
    required this.masteryScore,
    required this.predictionCompleted,
    required this.lastOpenedAt,
    this.completedAt,
  });

  factory LessonProgressRecord.fromRow(Map<String, Object?> row) {
    return LessonProgressRecord(
      lessonId: row['lesson_id'] as String,
      contentVersion: (row['content_version'] as int?) ?? 1,
      level: (row['level'] as int?) ?? 1,
      moduleId: (row['module_id'] as String?) ?? '',
      status: LessonCompletionStatus.fromWire(row['status'] as String?),
      masteryScore: ((row['mastery_score'] as num?) ?? 0).toDouble(),
      predictionCompleted: ((row['prediction_completed'] as int?) ?? 0) == 1,
      lastOpenedAt: DateTime.fromMillisecondsSinceEpoch(
        (row['last_opened_at'] as int?) ?? 0,
      ),
      completedAt: row['completed_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row['completed_at'] as int),
    );
  }

  final String lessonId;
  final int contentVersion;
  final int level;
  final String moduleId;
  final LessonCompletionStatus status;
  final double masteryScore;
  final bool predictionCompleted;
  final DateTime lastOpenedAt;
  final DateTime? completedAt;

  Map<String, Object?> toRow() => {
    'lesson_id': lessonId,
    'content_version': contentVersion,
    'level': level,
    'module_id': moduleId,
    'status': status.wireValue,
    'mastery_score': masteryScore,
    'prediction_completed': predictionCompleted ? 1 : 0,
    'last_opened_at': lastOpenedAt.millisecondsSinceEpoch,
    'completed_at': completedAt?.millisecondsSinceEpoch,
  };
}

@immutable
class ActivityLogRecord {
  const ActivityLogRecord({
    required this.id,
    required this.activityType,
    required this.targetId,
    required this.title,
    required this.detail,
    required this.createdAt,
  });

  factory ActivityLogRecord.fromRow(Map<String, Object?> row) {
    return ActivityLogRecord(
      id: row['id'] as String,
      activityType: row['activity_type'] as String,
      targetId: row['target_id'] as String,
      title: row['title'] as String,
      detail: (row['detail'] as String?) ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (row['created_at'] as int?) ?? 0,
      ),
    );
  }

  final String id;
  final String activityType;
  final String targetId;
  final String title;
  final String detail;
  final DateTime createdAt;

  Map<String, Object?> toRow() => {
    'id': id,
    'activity_type': activityType,
    'target_id': targetId,
    'title': title,
    'detail': detail,
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}

@immutable
class DailyChallengeProgressRecord {
  const DailyChallengeProgressRecord({
    required this.challengeDate,
    required this.challengeId,
    this.selectedOption,
    this.answeredCorrectly,
    this.completedAt,
  });

  factory DailyChallengeProgressRecord.fromRow(Map<String, Object?> row) {
    return DailyChallengeProgressRecord(
      challengeDate: row['challenge_date'] as String,
      challengeId: row['challenge_id'] as String,
      selectedOption: row['selected_option'] as int?,
      answeredCorrectly: row['answered_correctly'] == null
          ? null
          : (row['answered_correctly'] as int) == 1,
      completedAt: row['completed_at'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row['completed_at'] as int),
    );
  }

  final String challengeDate;
  final String challengeId;
  final int? selectedOption;
  final bool? answeredCorrectly;
  final DateTime? completedAt;

  Map<String, Object?> toRow() => {
    'challenge_date': challengeDate,
    'challenge_id': challengeId,
    'selected_option': selectedOption,
    'answered_correctly': answeredCorrectly == null
        ? null
        : (answeredCorrectly! ? 1 : 0),
    'completed_at': completedAt?.millisecondsSinceEpoch,
  };
}

@immutable
class AssessmentAttemptRecord {
  const AssessmentAttemptRecord({
    required this.id,
    required this.assessmentId,
    required this.lessonId,
    required this.conceptTag,
    required this.attemptType,
    required this.passed,
    required this.score,
    required this.hintsUsed,
    required this.createdAt,
    this.submittedAnswer,
  });

  factory AssessmentAttemptRecord.fromRow(Map<String, Object?> row) {
    return AssessmentAttemptRecord(
      id: row['id'] as String,
      assessmentId: row['assessment_id'] as String,
      lessonId: row['lesson_id'] as String?,
      conceptTag: row['concept_tag'] as String,
      attemptType: row['attempt_type'] as String,
      passed: ((row['passed'] as int?) ?? 0) == 1,
      score: ((row['score'] as num?) ?? 0).toDouble(),
      hintsUsed: (row['hints_used'] as int?) ?? 0,
      submittedAnswer: row['submitted_answer'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (row['created_at'] as int?) ?? 0,
      ),
    );
  }

  final String id;
  final String assessmentId;
  final String? lessonId;
  final String conceptTag;
  final String attemptType;
  final bool passed;
  final double score;
  final int hintsUsed;
  final String? submittedAnswer;
  final DateTime createdAt;

  Map<String, Object?> toRow() => {
    'id': id,
    'assessment_id': assessmentId,
    'lesson_id': lessonId,
    'concept_tag': conceptTag,
    'attempt_type': attemptType,
    'passed': passed ? 1 : 0,
    'score': score,
    'hints_used': hintsUsed,
    'submitted_answer': submittedAnswer,
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}

/// Repository abstraction for structured offline learning persistence.
abstract interface class LearningRepository {
  Future<List<LessonProgressRecord>> fetchAllLessonProgress();
  Future<void> upsertLessonProgress(LessonProgressRecord record);
  Future<List<AssessmentAttemptRecord>> fetchAssessmentAttempts({
    String? lessonId,
  });
  Future<void> saveAssessmentAttempt(AssessmentAttemptRecord record);
  Future<List<ActivityLogRecord>> fetchRecentActivities({int limit = 15});
  Future<void> logActivity(ActivityLogRecord record);
  Future<DailyChallengeProgressRecord?> fetchDailyChallengeState(
    String challengeDate,
  );
  Future<void> saveDailyChallengeState(DailyChallengeProgressRecord record);
  Future<DatabaseStorageStats> getStorageStats();
  Future<void> clearTemporaryActivity();
  Future<void> resetAllData();
}

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return SqliteLearningRepository(ref.watch(appDatabaseProvider));
});

class SqliteLearningRepository implements LearningRepository {
  SqliteLearningRepository(this._database);

  final AppDatabase _database;

  @override
  Future<List<LessonProgressRecord>> fetchAllLessonProgress() async {
    final db = await _database.open();
    final rows = await db.query(
      'lesson_progress',
      orderBy: 'last_opened_at DESC',
    );
    return rows.map(LessonProgressRecord.fromRow).toList();
  }

  @override
  Future<void> upsertLessonProgress(LessonProgressRecord record) async {
    if (record.lessonId.trim().isEmpty) {
      throw ArgumentError.value(record.lessonId, 'lessonId', 'Cannot be empty');
    }
    await _database.runWrite((db) async {
      await db.insert(
        'lesson_progress',
        record.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<List<AssessmentAttemptRecord>> fetchAssessmentAttempts({
    String? lessonId,
  }) async {
    final db = await _database.open();
    final rows = await db.query(
      'assessment_attempts',
      where: lessonId == null ? null : 'lesson_id = ?',
      whereArgs: lessonId == null ? null : [lessonId],
      orderBy: 'created_at DESC',
    );
    return rows.map(AssessmentAttemptRecord.fromRow).toList();
  }

  @override
  Future<void> saveAssessmentAttempt(AssessmentAttemptRecord record) async {
    await _database.runWrite((db) async {
      await db.insert(
        'assessment_attempts',
        record.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<List<ActivityLogRecord>> fetchRecentActivities({
    int limit = 15,
  }) async {
    final db = await _database.open();
    final rows = await db.query(
      'activity_log',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(ActivityLogRecord.fromRow).toList();
  }

  @override
  Future<void> logActivity(ActivityLogRecord record) async {
    if (record.title.trim().isEmpty) {
      throw ArgumentError.value(record.title, 'title', 'Cannot be empty');
    }
    await _database.runWrite((db) async {
      await db.insert(
        'activity_log',
        record.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<DailyChallengeProgressRecord?> fetchDailyChallengeState(
    String challengeDate,
  ) async {
    final db = await _database.open();
    final rows = await db.query(
      'daily_challenge_state',
      where: 'challenge_date = ?',
      whereArgs: [challengeDate],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DailyChallengeProgressRecord.fromRow(rows.first);
  }

  @override
  Future<void> saveDailyChallengeState(
    DailyChallengeProgressRecord record,
  ) async {
    await _database.runWrite((db) async {
      await db.insert(
        'daily_challenge_state',
        record.toRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<DatabaseStorageStats> getStorageStats() => _database.getStorageStats();

  @override
  Future<void> clearTemporaryActivity() => _database.clearTemporaryActivity();

  @override
  Future<void> resetAllData() => _database.resetAllData();
}
