import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Learner activity that keeps people coming back: the daily streak and quiz
/// results. Stored on the device only.
@immutable
class EngagementSnapshot {
  const EngagementSnapshot({
    this.streakCount = 0,
    this.bestStreak = 0,
    this.lastActiveDay,
    this.quizBest = const {},
    this.quizzesCompleted = 0,
    this.questionsAnswered = 0,
    this.questionsCorrect = 0,
    this.lastReviewPromptMs,
  });

  /// Consecutive days with activity, ending on [lastActiveDay].
  final int streakCount;
  final int bestStreak;

  /// Local calendar day, `yyyy-mm-dd`.
  final String? lastActiveDay;

  /// Best score per quiz topic, in percent.
  final Map<String, int> quizBest;
  final int quizzesCompleted;
  final int questionsAnswered;
  final int questionsCorrect;
  final int? lastReviewPromptMs;

  /// The streak as it stands on [today]: it is broken once a whole day has
  /// passed without activity.
  int currentStreak(DateTime today) {
    final last = lastActiveDay;
    if (last == null) return 0;
    final key = dayKey(today);
    final yesterday = _previousDayKey(today);
    return last == key || last == yesterday ? streakCount : 0;
  }

  bool activeOn(DateTime day) => lastActiveDay == dayKey(day);

  /// Records activity on [today], extending or restarting the streak.
  EngagementSnapshot withActivity(DateTime today) {
    final key = dayKey(today);
    if (lastActiveDay == key) return this;
    final yesterday = _previousDayKey(today);
    final next = lastActiveDay == yesterday ? streakCount + 1 : 1;
    return copyWith(
      streakCount: next,
      bestStreak: next > bestStreak ? next : bestStreak,
      lastActiveDay: key,
    );
  }

  /// Calendar arithmetic, not "minus 24 hours", which lands on the same day
  /// late on a 25-hour daylight-saving day.
  static String _previousDayKey(DateTime today) {
    final local = today.toLocal();
    return dayKey(DateTime(local.year, local.month, local.day - 1));
  }

  static String dayKey(DateTime time) {
    final local = time.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  EngagementSnapshot copyWith({
    int? streakCount,
    int? bestStreak,
    String? lastActiveDay,
    Map<String, int>? quizBest,
    int? quizzesCompleted,
    int? questionsAnswered,
    int? questionsCorrect,
    int? lastReviewPromptMs,
  }) {
    return EngagementSnapshot(
      streakCount: streakCount ?? this.streakCount,
      bestStreak: bestStreak ?? this.bestStreak,
      lastActiveDay: lastActiveDay ?? this.lastActiveDay,
      quizBest: quizBest ?? this.quizBest,
      quizzesCompleted: quizzesCompleted ?? this.quizzesCompleted,
      questionsAnswered: questionsAnswered ?? this.questionsAnswered,
      questionsCorrect: questionsCorrect ?? this.questionsCorrect,
      lastReviewPromptMs: lastReviewPromptMs ?? this.lastReviewPromptMs,
    );
  }

  String encode() => jsonEncode({
    'streakCount': streakCount,
    'bestStreak': bestStreak,
    'lastActiveDay': lastActiveDay,
    'quizBest': quizBest,
    'quizzesCompleted': quizzesCompleted,
    'questionsAnswered': questionsAnswered,
    'questionsCorrect': questionsCorrect,
    'lastReviewPromptMs': lastReviewPromptMs,
  });

  static EngagementSnapshot decode(String? raw) {
    if (raw == null || raw.isEmpty) return const EngagementSnapshot();
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return const EngagementSnapshot();
      int intOf(String key) => (json[key] as num?)?.toInt() ?? 0;
      final best = json['quizBest'];
      return EngagementSnapshot(
        streakCount: intOf('streakCount'),
        bestStreak: intOf('bestStreak'),
        lastActiveDay: json['lastActiveDay'] as String?,
        quizBest: best is Map<String, Object?>
            ? {
                for (final e in best.entries)
                  if (e.value is num) e.key: (e.value! as num).toInt(),
              }
            : const {},
        quizzesCompleted: intOf('quizzesCompleted'),
        questionsAnswered: intOf('questionsAnswered'),
        questionsCorrect: intOf('questionsCorrect'),
        lastReviewPromptMs: (json['lastReviewPromptMs'] as num?)?.toInt(),
      );
    } catch (_) {
      return const EngagementSnapshot();
    }
  }
}
