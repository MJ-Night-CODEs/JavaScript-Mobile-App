import '../../../core/database/learning_repository.dart';
import '../domain/curriculum_models.dart';

/// Computes lesson mastery and completion status from prediction & assessment outcomes.
///
/// Opening a lesson never marks it complete (Section 24).
class MasteryCalculator {
  const MasteryCalculator();

  static const double completionThreshold = 0.75;

  /// Calculates mastery `[0.0, 1.0]` and [LessonCompletionStatus] for [lesson].
  ({double masteryScore, LessonCompletionStatus status}) evaluate({
    required Lesson lesson,
    required bool predictionCompleted,
    required Map<String, bool> passedByExerciseId,
  }) {
    var score = 0.15; // Opened / engaged
    if (predictionCompleted) {
      score += 0.25;
    }

    if (lesson.exercises.isNotEmpty) {
      var passedCount = 0;
      for (final ex in lesson.exercises) {
        if (passedByExerciseId[ex.id] == true) {
          passedCount++;
        }
      }
      score += 0.60 * (passedCount / lesson.exercises.length);
    } else if (predictionCompleted) {
      score = 1.0;
    }

    final clamped = score.clamp(0.0, 1.0);
    final isCompleted =
        predictionCompleted && clamped >= completionThreshold;

    return (
      masteryScore: clamped,
      status: isCompleted
          ? LessonCompletionStatus.completed
          : LessonCompletionStatus.inProgress,
    );
  }

  /// Identifies weak concept tags where recent attempts failed or needed many hints.
  List<String> detectWeakConcepts(List<AssessmentAttemptRecord> attempts) {
    final latestByAssessment = <String, AssessmentAttemptRecord>{};
    for (final a in attempts) {
      latestByAssessment.putIfAbsent(a.assessmentId, () => a);
    }
    final weakTags = <String>{};
    for (final attempt in latestByAssessment.values) {
      if (!attempt.passed || attempt.score < 0.7) {
        weakTags.add(attempt.conceptTag);
      }
    }
    return weakTags.toList();
  }
}
