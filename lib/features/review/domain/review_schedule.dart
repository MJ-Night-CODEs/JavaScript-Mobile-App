import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../../learning/data/curriculum_catalog.dart';

/// A question that was missed once, asked again on its own card.
@immutable
class ReviewQuestion {
  const ReviewQuestion({
    required this.assessmentId,
    required this.lessonId,
    required this.lessonTitle,
    required this.conceptTag,
    required this.prompt,
    required this.code,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.wrongOptionFeedback,
  });

  /// `lessonId:exerciseId`, or `lessonId:prediction`, as lessons save it.
  final String assessmentId;
  final String lessonId;
  final String lessonTitle;
  final String conceptTag;
  final String prompt;
  final String code;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final Map<int, String> wrongOptionFeedback;
}

/// The question behind a saved answer, if it can be asked on a card: lesson
/// predictions and multiple-choice exercises. Code exercises need the
/// lesson's editor, so they are not.
ReviewQuestion? reviewQuestionFor(String assessmentId) {
  final split = assessmentId.indexOf(':');
  if (split <= 0) return null;
  final lesson = lessonById(assessmentId.substring(0, split));
  if (lesson == null) return null;
  final part = assessmentId.substring(split + 1);
  if (part == 'prediction') {
    final p = lesson.prediction;
    return ReviewQuestion(
      assessmentId: assessmentId,
      lessonId: lesson.id,
      lessonTitle: lesson.title,
      conceptTag: 'prediction',
      prompt: p.question,
      code: p.code,
      options: p.options,
      correctIndex: p.correctIndex,
      explanation: p.whyItOccurs,
      wrongOptionFeedback: p.wrongOptionFeedback,
    );
  }
  for (final e in lesson.exercises) {
    if (e.id != part) continue;
    final correct = e.correctOptionIndex;
    if (correct == null || e.options.isEmpty) return null;
    return ReviewQuestion(
      assessmentId: assessmentId,
      lessonId: lesson.id,
      lessonTitle: lesson.title,
      conceptTag: e.conceptTag,
      prompt: e.instructions,
      code: e.codeSnippet,
      options: e.options,
      correctIndex: correct,
      explanation: e.explanation,
      wrongOptionFeedback: e.wrongOptionFeedback,
    );
  }
  return null;
}

/// Days until a missed question comes back, by how many times in a row
/// (on different days) it has been answered right since. After the last,
/// it is learnt and leaves review.
const reviewIntervals = [1, 3, 7, 21];

/// A missed question and when it is next due.
@immutable
class ReviewItem {
  const ReviewItem({
    required this.question,
    required this.box,
    required this.dueOn,
  });

  final ReviewQuestion question;

  /// Right answers in a row since the last miss, one per day; 0 means the
  /// last answer was wrong.
  final int box;

  /// The day it is due, at midnight.
  final DateTime dueOn;

  bool isDue(DateTime now) => !now.isBefore(dueOn);
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

/// Works out the review schedule from saved answers alone, so it needs no
/// storage of its own and survives a backup and restore.
List<ReviewItem> reviewSchedule(Iterable<AssessmentAttemptRecord> attempts) {
  final byQuestion = <String, List<AssessmentAttemptRecord>>{};
  for (final a in attempts) {
    byQuestion.putIfAbsent(a.assessmentId, () => []).add(a);
  }
  final items = <ReviewItem>[];
  for (final MapEntry(key: id, value: history) in byQuestion.entries) {
    history.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    var missed = false;
    var box = 0;
    DateTime? last;
    for (final a in history) {
      final day = _day(a.createdAt);
      if (!a.passed || a.score < 0.7) {
        missed = true;
        box = 0;
        last = day;
      } else if (missed && (last == null || day.isAfter(last))) {
        box++;
        last = day;
      }
    }
    if (!missed || last == null || box >= reviewIntervals.length) continue;
    final question = reviewQuestionFor(id);
    if (question == null) continue;
    items.add(
      ReviewItem(
        question: question,
        box: box,
        dueOn: DateTime(last.year, last.month, last.day + reviewIntervals[box]),
      ),
    );
  }
  return items;
}

/// Reviews due by [now], earliest first.
List<ReviewItem> dueReviews(List<ReviewItem> schedule, DateTime now) =>
    schedule.where((i) => i.isDue(now)).toList()
      ..sort((a, b) => a.dueOn.compareTo(b.dueOn));

/// The day the next review falls due, or null when nothing waits.
DateTime? nextReviewDay(List<ReviewItem> schedule) => schedule.isEmpty
    ? null
    : schedule.map((i) => i.dueOn).reduce((a, b) => a.isBefore(b) ? a : b);

/// Lessons whose last answer to some question was wrong, in course order.
List<String> weakLessonTitles(List<ReviewItem> schedule) {
  final weak = {
    for (final i in schedule)
      if (i.box == 0) i.question.lessonId,
  };
  return [
    for (final lesson in availableLessons)
      if (weak.contains(lesson.id)) lesson.title,
  ];
}
