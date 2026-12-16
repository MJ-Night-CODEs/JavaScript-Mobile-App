import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/engagement/application/engagement_controller.dart';
import 'package:js_first_principles_dom_lab/features/engagement/data/engagement_store.dart';
import 'package:js_first_principles_dom_lab/features/engagement/domain/engagement_snapshot.dart';

void main() {
  group('EngagementSnapshot streak', () {
    final monday = DateTime(2026, 3, 2, 9);
    final tuesday = DateTime(2026, 3, 3, 21);
    final thursday = DateTime(2026, 3, 5, 8);

    test('starts, extends, holds for a day and resets after a gap', () {
      var s = const EngagementSnapshot();
      expect(s.currentStreak(monday), 0);
      s = s.withActivity(monday);
      expect(s.currentStreak(monday), 1);
      expect(identical(s.withActivity(monday), s), isTrue);
      s = s.withActivity(tuesday);
      expect(s.currentStreak(tuesday), 2);
      expect(s.bestStreak, 2);
      // Wednesday without activity: the streak is still alive.
      expect(s.currentStreak(DateTime(2026, 3, 4, 23)), 2);
      // Thursday: a day was missed.
      expect(s.currentStreak(thursday), 0);
      s = s.withActivity(thursday);
      expect(s.currentStreak(thursday), 1);
      expect(s.bestStreak, 2);
    });

    test('counts across month and year boundaries', () {
      var s = const EngagementSnapshot().withActivity(DateTime(2026, 12, 31));
      s = s.withActivity(DateTime(2027, 1, 1));
      expect(s.streakCount, 2);
      s = const EngagementSnapshot().withActivity(DateTime(2028, 2, 28));
      s = s.withActivity(DateTime(2028, 2, 29));
      s = s.withActivity(DateTime(2028, 3, 1));
      expect(s.streakCount, 3);
    });

    test('survives encode and decode, and tolerates bad data', () {
      final s = const EngagementSnapshot()
          .withActivity(monday)
          .copyWith(quizBest: {'values': 80}, quizzesCompleted: 3);
      final back = EngagementSnapshot.decode(s.encode());
      expect(back.quizBest, {'values': 80});
      expect(back.quizzesCompleted, 3);
      expect(back.lastActiveDay, '2026-03-02');
      expect(EngagementSnapshot.decode('not json').quizzesCompleted, 0);
    });
  });

  group('EngagementController', () {
    late DateTime now;
    late MemoryEngagementStore store;
    late ProviderContainer container;

    setUp(() {
      now = DateTime(2026, 5, 10, 12);
      store = MemoryEngagementStore();
      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          engagementStoreProvider.overrideWithValue(store),
        ],
      );
    });
    tearDown(() => container.dispose());

    EngagementController controller() =>
        container.read(engagementProvider.notifier);

    test('records quiz scores, bests and totals, and saves them', () async {
      final first = controller().recordQuiz(
        topicId: 'async',
        correct: 7,
        total: 10,
      );
      expect(first, (percent: 70, previousBest: null, newBest: true));
      final worse = controller().recordQuiz(
        topicId: 'async',
        correct: 5,
        total: 10,
      );
      expect(worse.newBest, isFalse);
      expect(worse.previousBest, 70);
      final better = controller().recordQuiz(
        topicId: 'async',
        correct: 9,
        total: 10,
      );
      expect(better.newBest, isTrue);

      final state = container.read(engagementProvider);
      expect(state.quizBest['async'], 90);
      expect(state.quizzesCompleted, 3);
      expect(state.questionsAnswered, 30);
      expect(state.questionsCorrect, 21);
      expect(state.currentStreak(now), 1);
      await Future<void>.delayed(Duration.zero);
      expect(store.saved.quizBest['async'], 90);
    });

    test('asks for a review only after good results, then waits 60 days', () {
      for (var i = 0; i < 2; i++) {
        controller().recordQuiz(topicId: 't', correct: 10, total: 10);
      }
      // Two quizzes are not enough yet.
      expect(controller().shouldAskForReview(percent: 100), isFalse);
      controller().recordQuiz(topicId: 't', correct: 10, total: 10);
      expect(controller().shouldAskForReview(percent: 70), isFalse);
      expect(controller().shouldAskForReview(percent: 90), isTrue);
      controller().markReviewAsked();
      now = now.add(const Duration(days: 59));
      expect(controller().shouldAskForReview(percent: 90), isFalse);
      now = now.add(const Duration(days: 2));
      expect(controller().shouldAskForReview(percent: 90), isTrue);
    });

    test('initialize loads saved progress', () async {
      store.saved = const EngagementSnapshot(quizzesCompleted: 4);
      await controller().initialize();
      expect(container.read(engagementProvider).quizzesCompleted, 4);
    });
  });
}
