import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';
import 'package:js_first_principles_dom_lab/features/review/domain/review_schedule.dart';

final _day0 = DateTime(2026, 3, 2, 9);
DateTime _on(int day, [int hour = 9]) =>
    DateTime(_day0.year, _day0.month, _day0.day + day, hour);

/// A multiple-choice exercise and a prediction that exist in the catalog.
final _choice = () {
  for (final lesson in availableLessons) {
    for (final e in lesson.exercises) {
      if (e.correctOptionIndex != null && e.options.isNotEmpty) {
        return (lesson, e);
      }
    }
  }
  throw StateError('no multiple-choice exercise');
}();
String get _choiceId => '${_choice.$1.id}:${_choice.$2.id}';
String get _predictionId => '${availableLessons.first.id}:prediction';

AssessmentAttemptRecord _attempt(
  String assessmentId,
  DateTime at, {
  bool passed = true,
  double? score,
}) => AssessmentAttemptRecord(
  id: '$assessmentId@${at.microsecondsSinceEpoch}',
  assessmentId: assessmentId,
  lessonId: assessmentId.split(':').first,
  conceptTag: 'tag',
  attemptType: 'multipleChoice',
  passed: passed,
  score: score ?? (passed ? 1 : 0),
  hintsUsed: 0,
  createdAt: at,
);

void main() {
  group('review questions', () {
    test('a multiple-choice exercise becomes a review question', () {
      final q = reviewQuestionFor(_choiceId)!;
      expect(q.prompt, _choice.$2.instructions);
      expect(q.options, _choice.$2.options);
      expect(q.correctIndex, _choice.$2.correctOptionIndex);
      expect(q.lessonTitle, _choice.$1.title);
    });

    test("a lesson's prediction becomes a review question", () {
      final lesson = availableLessons.first;
      final q = reviewQuestionFor(_predictionId)!;
      expect(q.prompt, lesson.prediction.question);
      expect(q.code, lesson.prediction.code);
      expect(q.correctIndex, lesson.prediction.correctIndex);
      expect(q.explanation, lesson.prediction.whyItOccurs);
    });

    test('code exercises and unknown ids are not review cards', () {
      final code = availableLessons
          .expand((l) => [for (final e in l.exercises) (l, e)])
          .firstWhere((p) => p.$2.type == AssessmentType.codeCompletion);
      expect(reviewQuestionFor('${code.$1.id}:${code.$2.id}'), isNull);
      expect(reviewQuestionFor('gone:exercise'), isNull);
      expect(reviewQuestionFor('no-colon'), isNull);
    });

    test('every option question in the curriculum can be reviewed', () {
      var count = 0;
      for (final lesson in availableLessons) {
        expect(reviewQuestionFor('${lesson.id}:prediction'), isNotNull);
        count++;
        for (final e in lesson.exercises) {
          if (e.correctOptionIndex != null && e.options.isNotEmpty) {
            expect(reviewQuestionFor('${lesson.id}:${e.id}'), isNotNull);
            count++;
          }
        }
      }
      expect(count, greaterThan(50));
    });
  });

  group('schedule', () {
    test('questions answered right first time never need review', () {
      expect(reviewSchedule([_attempt(_choiceId, _day0)]), isEmpty);
    });

    test('a miss comes back the next day, not the same day', () {
      final item = reviewSchedule([_attempt(_choiceId, _day0, passed: false)])
          .single;
      expect(item.box, 0);
      expect(item.isDue(_on(0, 23)), isFalse);
      expect(item.isDue(_on(1, 0)), isTrue);
    });

    test('a pass with a low score counts as a miss', () {
      expect(
        reviewSchedule([_attempt(_choiceId, _day0, score: 0.5)]),
        hasLength(1),
      );
    });

    test('getting it right the same day does not space it out', () {
      final item = reviewSchedule([
        _attempt(_choiceId, _day0, passed: false),
        _attempt(_choiceId, _on(0, 10)),
      ]).single;
      expect(item.box, 0);
      expect(item.dueOn, DateTime(2026, 3, 3));
    });

    test('each later right answer spaces it out: 3, 7, 21 days, then done', () {
      final history = [_attempt(_choiceId, _day0, passed: false)];
      ReviewItem item() => reviewSchedule(history).single;
      history.add(_attempt(_choiceId, _on(1)));
      expect((item().box, item().dueOn), (1, DateTime(2026, 3, 6)));
      history.add(_attempt(_choiceId, _on(4)));
      expect((item().box, item().dueOn), (2, DateTime(2026, 3, 13)));
      history.add(_attempt(_choiceId, _on(11)));
      expect((item().box, item().dueOn), (3, DateTime(2026, 4, 3)));
      history.add(_attempt(_choiceId, _on(32)));
      expect(reviewSchedule(history), isEmpty);
    });

    test('a later miss starts the spacing again', () {
      final item = reviewSchedule([
        _attempt(_choiceId, _day0, passed: false),
        _attempt(_choiceId, _on(1)),
        _attempt(_choiceId, _on(4)),
        _attempt(_choiceId, _on(11), passed: false),
      ]).single;
      expect((item.box, item.dueOn), (0, DateTime(2026, 3, 14)));
    });

    test('attempts may arrive newest first', () {
      final item = reviewSchedule([
        _attempt(_choiceId, _on(1)),
        _attempt(_choiceId, _day0, passed: false),
      ]).single;
      expect(item.box, 1);
    });

    test('due reviews are those due by now, earliest first', () {
      final schedule = reviewSchedule([
        _attempt(_choiceId, _day0, passed: false),
        _attempt(_predictionId, _on(-3), passed: false),
      ]);
      final due = dueReviews(schedule, _on(2));
      expect(due.map((i) => i.question.assessmentId), [
        _predictionId,
        _choiceId,
      ]);
      expect(dueReviews(schedule, _on(0)), hasLength(1));
    });

    test('weak spots are the lessons whose last answer was wrong', () {
      final schedule = reviewSchedule([
        _attempt(_choiceId, _day0, passed: false),
        _attempt(_predictionId, _day0, passed: false),
        _attempt(_predictionId, _on(1)),
      ]);
      expect(weakLessonTitles(schedule), [_choice.$1.title]);
    });
  });
}
