import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/engagement_store.dart';
import '../domain/engagement_snapshot.dart';

/// The current time; overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final engagementProvider =
    NotifierProvider<EngagementController, EngagementSnapshot>(
      EngagementController.new,
    );

/// Result of finishing a quiz, for the results screen.
typedef QuizRecord = ({int percent, int? previousBest, bool newBest});

class EngagementController extends Notifier<EngagementSnapshot> {
  bool _loaded = false;

  @override
  EngagementSnapshot build() => const EngagementSnapshot();

  DateTime get _now => ref.read(clockProvider)();

  Future<void> initialize() async {
    if (_loaded) return;
    _loaded = true;
    final saved = await ref.read(engagementStoreProvider).load();
    // Keep anything recorded while loading.
    state = state.quizzesCompleted == 0 && state.lastActiveDay == null
        ? saved
        : state;
  }

  /// Reads the saved streak and quiz scores again, after a restore.
  Future<void> reload() async {
    _loaded = true;
    state = await ref.read(engagementStoreProvider).load();
  }

  void _update(EngagementSnapshot next) {
    state = next;
    unawaited(ref.read(engagementStoreProvider).save(next));
  }

  /// Counts today towards the streak (opening a lesson, finishing a quiz,
  /// answering the daily challenge or opening a program).
  void recordActivity() => _update(state.withActivity(_now));

  QuizRecord recordQuiz({
    required String topicId,
    required int correct,
    required int total,
  }) {
    final percent = total == 0 ? 0 : (correct * 100 / total).round();
    final previous = state.quizBest[topicId];
    final newBest = previous == null || percent > previous;
    _update(
      state
          .withActivity(_now)
          .copyWith(
            quizBest: newBest
                ? {...state.quizBest, topicId: percent}
                : state.quizBest,
            quizzesCompleted: state.quizzesCompleted + 1,
            questionsAnswered: state.questionsAnswered + total,
            questionsCorrect: state.questionsCorrect + correct,
          ),
    );
    return (percent: percent, previousBest: previous, newBest: newBest);
  }

  /// Whether to ask for a Play review now: only after a good result, once the
  /// learner has used the quiz a few times, and at most every 60 days.
  bool shouldAskForReview({required int percent}) {
    if (percent < 80 || state.quizzesCompleted < 3) return false;
    final last = state.lastReviewPromptMs;
    if (last == null) return true;
    final since = _now.difference(DateTime.fromMillisecondsSinceEpoch(last));
    return since.inDays >= 60;
  }

  void markReviewAsked() =>
      _update(state.copyWith(lastReviewPromptMs: _now.millisecondsSinceEpoch));
}
