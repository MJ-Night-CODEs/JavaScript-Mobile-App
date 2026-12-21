import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/learning_repository.dart';
import '../domain/daily_challenge.dart';

@immutable
class HomeDashboardState {
  const HomeDashboardState({
    this.isLoading = true,
    this.errorMessage,
    this.dbHealth = DatabaseHealthState.uninitialized,
    this.dbHealthDetail,
    this.lessonProgress = const [],
    this.recentActivities = const [],
    this.storageStats = const DatabaseStorageStats.empty(),
    required this.todayChallenge,
    required this.todayDateKey,
    this.todayChallengeState,
    this.attempts = const [],
  });

  final bool isLoading;
  final String? errorMessage;
  final DatabaseHealthState dbHealth;
  final String? dbHealthDetail;
  final List<LessonProgressRecord> lessonProgress;
  final List<ActivityLogRecord> recentActivities;
  final DatabaseStorageStats storageStats;
  final DailyChallenge todayChallenge;
  final String todayDateKey;
  final DailyChallengeProgressRecord? todayChallengeState;

  /// Every saved answer, newest first: the review schedule comes from these.
  final List<AssessmentAttemptRecord> attempts;

  int get completedLessonsCount => lessonProgress
      .where((l) => l.status == LessonCompletionStatus.completed)
      .length;

  int get inProgressLessonsCount => lessonProgress
      .where((l) => l.status == LessonCompletionStatus.inProgress)
      .length;

  String get currentLevelLabel {
    if (lessonProgress.isEmpty) return 'Level 1: Foundations (Starting Path)';
    final maxLevel = lessonProgress
        .map((e) => e.level)
        .fold<int>(1, (a, b) => a > b ? a : b);
    return switch (maxLevel) {
      1 => 'Level 1: Foundations',
      2 => 'Level 2: Internal Mechanics',
      3 => 'Level 3: Asynchronous JS',
      4 => 'Level 4: HTML, CSS & DOM',
      5 => 'Level 5: DOM Events',
      6 => 'Level 6: Browser APIs',
      7 => 'Level 7: Modules',
      8 => 'Level 8: Libraries & Frameworks',
      _ => 'Level 9: Advanced JavaScript',
    };
  }

  LessonProgressRecord? get lastOpenedLesson =>
      lessonProgress.isEmpty ? null : lessonProgress.first;

  double get averageMastery {
    if (lessonProgress.isEmpty) return 0.0;
    final sum = lessonProgress.fold<double>(
      0,
      (acc, r) => acc + r.masteryScore,
    );
    return (sum / lessonProgress.length).clamp(0.0, 1.0);
  }

  HomeDashboardState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    DatabaseHealthState? dbHealth,
    String? dbHealthDetail,
    List<LessonProgressRecord>? lessonProgress,
    List<ActivityLogRecord>? recentActivities,
    DatabaseStorageStats? storageStats,
    DailyChallenge? todayChallenge,
    String? todayDateKey,
    DailyChallengeProgressRecord? todayChallengeState,
    List<AssessmentAttemptRecord>? attempts,
  }) {
    return HomeDashboardState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      dbHealth: dbHealth ?? this.dbHealth,
      dbHealthDetail: dbHealthDetail ?? this.dbHealthDetail,
      lessonProgress: lessonProgress ?? this.lessonProgress,
      recentActivities: recentActivities ?? this.recentActivities,
      storageStats: storageStats ?? this.storageStats,
      todayChallenge: todayChallenge ?? this.todayChallenge,
      todayDateKey: todayDateKey ?? this.todayDateKey,
      todayChallengeState: todayChallengeState ?? this.todayChallengeState,
      attempts: attempts ?? this.attempts,
    );
  }
}

final homeDashboardProvider =
    NotifierProvider<HomeDashboardController, HomeDashboardState>(
      HomeDashboardController.new,
    );

/// Loads offline dashboard summary, SQLite progress, recent activity, and
/// daily predict-before-run challenge state.
class HomeDashboardController extends Notifier<HomeDashboardState> {
  @override
  HomeDashboardState build() {
    final now = DateTime.now();
    return HomeDashboardState(
      todayChallenge: DailyChallengeBank.forDate(now),
      todayDateKey: DailyChallengeBank.dateKey(now),
    );
  }

  Future<void> refresh() async {
    final now = DateTime.now();
    final dateKey = DailyChallengeBank.dateKey(now);
    final challenge = DailyChallengeBank.forDate(now);
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      todayChallenge: challenge,
      todayDateKey: dateKey,
    );

    try {
      final repo = ref.read(learningRepositoryProvider);
      final db = ref.read(appDatabaseProvider);
      // Issue the independent reads together instead of waiting on each one.
      final progressFuture = repo.fetchAllLessonProgress();
      final activitiesFuture = repo.fetchRecentActivities(limit: 10);
      final statsFuture = repo.getStorageStats();
      final challengeFuture = repo.fetchDailyChallengeState(dateKey);
      final attemptsFuture = repo.fetchAssessmentAttempts();
      final progress = await progressFuture;
      final activities = await activitiesFuture;
      final stats = await statsFuture;
      final challengeState = await challengeFuture;
      final attempts = await attemptsFuture;

      state = HomeDashboardState(
        isLoading: false,
        dbHealth: db.healthState,
        dbHealthDetail: db.lastError,
        lessonProgress: progress,
        recentActivities: activities,
        storageStats: stats,
        todayChallenge: challenge,
        todayDateKey: dateKey,
        todayChallengeState: challengeState,
        attempts: attempts,
      );
    } on StorageFullException catch (e) {
      state = state.copyWith(
        isLoading: false,
        dbHealth: DatabaseHealthState.storageFull,
        errorMessage: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load local dashboard data: $e',
      );
    }
  }

  Future<void> submitDailyChallenge(int selectedIndex) async {
    final challenge = state.todayChallenge;
    final dateKey = state.todayDateKey;
    final correct = selectedIndex == challenge.correctIndex;
    final record = DailyChallengeProgressRecord(
      challengeDate: dateKey,
      challengeId: challenge.id,
      selectedOption: selectedIndex,
      answeredCorrectly: correct,
      completedAt: DateTime.now(),
    );

    try {
      final repo = ref.read(learningRepositoryProvider);
      await repo.saveDailyChallengeState(record);
      await repo.logActivity(
        ActivityLogRecord(
          id: 'dc_${dateKey}_${DateTime.now().millisecondsSinceEpoch}',
          activityType: 'daily_challenge',
          targetId: challenge.id,
          title: 'Daily Challenge: ${challenge.topic}',
          detail: correct
              ? 'Predicted correctly on first principles.'
              : 'Reviewed explanation after prediction.',
          createdAt: DateTime.now(),
        ),
      );
      await refresh();
    } on StorageFullException catch (e) {
      state = state.copyWith(
        dbHealth: DatabaseHealthState.storageFull,
        errorMessage: e.message,
      );
    }
  }
}
