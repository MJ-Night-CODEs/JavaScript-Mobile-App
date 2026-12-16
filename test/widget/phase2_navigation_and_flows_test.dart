import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/app_database.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/features/app_actions/data/app_actions.dart';
import 'package:js_first_principles_dom_lab/features/home/domain/daily_challenge.dart';
import 'package:js_first_principles_dom_lab/features/home/presentation/home_dashboard_screen.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/presentation/curriculum_screen.dart';
import 'package:js_first_principles_dom_lab/features/learning/presentation/lesson_screen.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/app_shell_screen.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/application/sandbox_watchdog_controller.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/android_sandbox_bridge.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/sandbox_capabilities.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/presentation/prototype_lab_screen.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:js_first_principles_dom_lab/features/settings/presentation/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLearningRepository implements LearningRepository {
  final List<LessonProgressRecord> lessons = [];
  final List<AssessmentAttemptRecord> attempts = [];
  final List<ActivityLogRecord> activities = [];
  final Map<String, DailyChallengeProgressRecord> dailyChallenges = {};

  @override
  Future<void> clearTemporaryActivity() async => activities.clear();

  @override
  Future<List<AssessmentAttemptRecord>> fetchAssessmentAttempts({
    String? lessonId,
  }) async => lessonId == null
      ? List.unmodifiable(attempts)
      : attempts.where((a) => a.lessonId == lessonId).toList();

  @override
  Future<void> saveAssessmentAttempt(AssessmentAttemptRecord record) async {
    attempts.insert(0, record);
  }

  @override
  Future<List<LessonProgressRecord>> fetchAllLessonProgress() async =>
      List.unmodifiable(lessons);

  @override
  Future<DailyChallengeProgressRecord?> fetchDailyChallengeState(
    String challengeDate,
  ) async => dailyChallenges[challengeDate];

  @override
  Future<List<ActivityLogRecord>> fetchRecentActivities({
    int limit = 15,
  }) async => activities.take(limit).toList();

  @override
  Future<DatabaseStorageStats> getStorageStats() async => DatabaseStorageStats(
    lessonProgressCount: lessons.length,
    assessmentAttemptCount: 0,
    projectCount: 0,
    snippetCount: 0,
    bookmarkCount: 0,
    activityCount: activities.length,
    dailyChallengeCount: dailyChallenges.length,
  );

  @override
  Future<void> logActivity(ActivityLogRecord record) async {
    activities.insert(0, record);
  }

  @override
  Future<void> resetAllData() async {
    lessons.clear();
    activities.clear();
    dailyChallenges.clear();
  }

  @override
  Future<void> saveDailyChallengeState(
    DailyChallengeProgressRecord record,
  ) async {
    dailyChallenges[record.challengeDate] = record;
  }

  @override
  Future<void> upsertLessonProgress(LessonProgressRecord record) async {
    lessons.removeWhere((e) => e.lessonId == record.lessonId);
    lessons.insert(0, record);
  }
}

class _FakeSandboxGateway implements SandboxWebViewGateway {
  @override
  Stream<SandboxNativeEvent> attachView(int viewId) => const Stream.empty();
  @override
  Future<void> clearSandboxData(int viewId) async {}
  @override
  void detachView(int viewId) {}
  @override
  Future<String?> evaluateScript({
    required int viewId,
    required String script,
  }) async => null;
  @override
  Future<SandboxCapabilities> getCapabilities() async =>
      const SandboxCapabilities.simulated();
  @override
  Future<void> loadSandboxUrl({
    required int viewId,
    required String url,
    required String allowedOriginPrefix,
    required bool allowExternalNetwork,
  }) async {}
  @override
  Future<void> resetToBlank(int viewId) async {}
  @override
  Future<void> stopLoading(int viewId) async {}
  @override
  Future<bool> terminateRenderer(int viewId) async => true;
}

void main() {
  Widget buildTestApp({
    required InMemorySettingsRepository settingsRepo,
    required _FakeLearningRepository learningRepo,
  }) {
    return ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settingsRepo),
        learningRepositoryProvider.overrideWithValue(learningRepo),
        sandboxGatewayProvider.overrideWithValue(_FakeSandboxGateway()),
      ],
      child: const MaterialApp(home: AppShellScreen()),
    );
  }

  testWidgets('Onboarding completes via Skip and opens Home Dashboard', (
    tester,
  ) async {
    final settingsRepo = InMemorySettingsRepository(
      const AppSettings(onboardingCompleted: false),
    );
    final learningRepo = _FakeLearningRepository();

    await tester.pumpWidget(
      buildTestApp(settingsRepo: settingsRepo, learningRepo: learningRepo),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learn JavaScript From First Principles'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect((await settingsRepo.load()).onboardingCompleted, isTrue);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Your Starting Path'), findsOneWidget);
    expect(find.textContaining('Daily Challenge'), findsOneWidget);
  });

  testWidgets(
    'Home Daily Challenge submits prediction and updates recent activity',
    (tester) async {
      final settingsRepo = InMemorySettingsRepository(
        const AppSettings(onboardingCompleted: true),
      );
      final learningRepo = _FakeLearningRepository();

      await tester.pumpWidget(
        buildTestApp(settingsRepo: settingsRepo, learningRepo: learningRepo),
      );
      await tester.pumpAndSettle();

      // Scroll the Daily Challenge card and submit button fully into view.
      final homeScrollable = find
          .descendant(
            of: find.byType(HomeDashboardScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final submitBtn = find.text('Check Prediction');
      await tester.scrollUntilVisible(
        submitBtn,
        250,
        scrollable: homeScrollable,
      );
      await tester.drag(homeScrollable, const Offset(0, -150));
      await tester.pumpAndSettle();

      final firstOptionText = DailyChallengeBank.forDate(DateTime.now())
          .options
          .first;
      final optionFinder = find
          .descendant(
            of: find.byType(RadioGroup<int>),
            matching: find.text(firstOptionText),
          )
          .first;
      await tester.tap(optionFinder);
      await tester.pumpAndSettle();

      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(learningRepo.dailyChallenges.length, 1);
      expect(learningRepo.activities.length, 1);
      expect(find.textContaining('Daily Challenge:'), findsWidgets);
    },
  );

  testWidgets('Level 1 lesson gates its result until after a prediction', (
    tester,
  ) async {
    final settingsRepo = InMemorySettingsRepository(
      const AppSettings(onboardingCompleted: true),
    );
    final learningRepo = _FakeLearningRepository();

    await tester.pumpWidget(
      buildTestApp(settingsRepo: settingsRepo, learningRepo: learningRepo),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Curriculum').last);
    await tester.pumpAndSettle();

    expect(find.text('Your JavaScript learning path'), findsOneWidget);
    await tester.tap(find.text('What JavaScript Is & Where It Runs'));
    await tester.pumpAndSettle();

    expect(find.text('A • INTRODUCTION'), findsOneWidget);
    expect(find.text('BLUE • CONCEPT ANALOGY'), findsOneWidget);
    expect(learningRepo.lessons.single.lessonId, 'l1_what_is_js');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 1 OF 4'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 OF 4'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    final workedExample = find.text(
      'GREEN • Core JavaScript works in either host',
    );
    await tester.ensureVisible(workedExample);
    await tester.pumpAndSettle();
    await tester.tap(workedExample);
    await tester.pumpAndSettle();
    expect(find.text('Expected output'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    for (var i = 0; i < 1; i++) {
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }
    expect(find.text('D • PREDICT BEFORE RUNNING'), findsOneWidget);
    expect(learningRepo.lessons.single.predictionCompleted, isFalse);

    final correctPrediction = find.text('"undefined" false');
    await tester.ensureVisible(correctPrediction);
    await tester.pumpAndSettle();
    await tester.tap(correctPrediction);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check prediction'));
    await tester.pumpAndSettle();

    expect(learningRepo.lessons.single.predictionCompleted, isTrue);
    final savedPrediction = learningRepo.attempts.singleWhere(
      (attempt) => attempt.assessmentId == 'l1_what_is_js:prediction',
    );
    expect(savedPrediction.submittedAnswer, '1');
    expect(savedPrediction.passed, isTrue);
    expect(
      learningRepo.lessons.single.status,
      LessonCompletionStatus.inProgress,
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('E • EXPERIMENT AND BREAK THINGS'), findsOneWidget);
  });

  testWidgets('Drawer offers practice screens and app store actions', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
        learningRepo: _FakeLearningRepository(),
      ),
    );
    await tester.pumpAndSettle();
    final actions = ProviderScope.containerOf(
      tester.element(find.byType(AppShellScreen)),
    ).read(appActionsProvider) as RecordingAppActions;

    Future<void> openDrawerAndTap(String label) async {
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      final item = find.descendant(
        of: find.byType(Drawer),
        matching: find.text(label),
      );
      await tester.scrollUntilVisible(
        item,
        120,
        scrollable: find
            .descendant(
              of: find.byType(Drawer),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    for (final label in ['LEARN', 'PRACTICE', 'Quiz']) {
      expect(
        find.descendant(of: find.byType(Drawer), matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(find.text('0 days'), findsOneWidget);
    await tester.tap(find.text('Quiz').last);
    await tester.pumpAndSettle();
    expect(find.text('Mixed challenge'), findsOneWidget);

    await openDrawerAndTap('Programs');
    expect(find.text('Hello, World!'), findsOneWidget);
    await tester.tap(find.text('Hello, World!'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run in JS Compiler'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('JS Compiler'), findsWidgets);
    expect(find.text('Opened "Hello, World!"'), findsOneWidget);
    await openDrawerAndTap('Programs');
    expect(find.text('Opened "Hello, World!"'), findsNothing);

    await openDrawerAndTap('Q&A');
    expect(find.textContaining('Search 36 questions'), findsOneWidget);

    await openDrawerAndTap('Send feedback');
    expect(find.text('Help make the app better'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openDrawerAndTap('Rate the app');
    await openDrawerAndTap('Share with friends');
    await openDrawerAndTap('More apps');
    await openDrawerAndTap('Check for updates');
    expect(actions.calls, [
      'storeListing',
      'share',
      'moreApps',
      'checkForUpdate',
    ]);
    expect(find.textContaining('You have the latest version'), findsOneWidget);

    await openDrawerAndTap('Remove ads');
    expect(find.text('JS Lab Pro'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    // Let the compiler's run timers finish.
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets(
    'Navigation Drawer switches destinations and Settings persists theme changes',
    (tester) async {
      final settingsRepo = InMemorySettingsRepository(
        const AppSettings(onboardingCompleted: true),
      );
      final learningRepo = _FakeLearningRepository();

      await tester.pumpWidget(
        buildTestApp(settingsRepo: settingsRepo, learningRepo: learningRepo),
      );
      await tester.pumpAndSettle();

      // Open drawer and navigate to Settings.
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      expect(find.text('Offline JS & DOM Lab'), findsOneWidget);
      final settingsDestination = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Settings'),
      );
      final drawerScrollable = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        settingsDestination,
        120,
        scrollable: drawerScrollable.first,
      );
      await tester.ensureVisible(settingsDestination);
      await tester.pumpAndSettle();
      await tester.tap(settingsDestination);
      await tester.pumpAndSettle();

      expect(find.text('Appearance'), findsOneWidget);

      // Switch theme to Dark inside Settings.
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect((await settingsRepo.load()).themeMode, ThemeMode.dark);

      // Scroll to Storage & Data section in Settings.
      final settingsScrollable = find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Storage & Data'),
        300,
        scrollable: settingsScrollable,
      );
      expect(find.text('Storage & Data'), findsOneWidget);

      // Open drawer and switch to About & Privacy.
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      final aboutDestination = find.descendant(
        of: find.byType(Drawer),
        matching: find.text('About & Privacy'),
      );
      final reopenedDrawerScrollable = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        aboutDestination,
        120,
        scrollable: reopenedDrawerScrollable.first,
      );
      await tester.ensureVisible(aboutDestination);
      await tester.pumpAndSettle();
      await tester.tap(aboutDestination);
      await tester.pumpAndSettle();

      expect(find.text('Privacy Policy (Summary)'), findsOneWidget);
      expect(find.text('Muhirwa Jules'), findsOneWidget);
      // Licence notices stay reachable as a footer link, not a feature card.
      expect(find.text('Open-Source Licenses'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Third-party notices'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Third-party notices'), findsOneWidget);
    },
  );

  Future<void> openCurriculum(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Curriculum').last);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Sandbox WebView host is not built at launch, only when a lesson needs it',
    (tester) async {
      final settingsRepo = InMemorySettingsRepository(
        const AppSettings(onboardingCompleted: true),
      );
      await tester.pumpWidget(
        buildTestApp(
          settingsRepo: settingsRepo,
          learningRepo: _FakeLearningRepository(),
        ),
      );
      await tester.pumpAndSettle();

      final sandbox = find.byType(PrototypeLabScreen, skipOffstage: false);
      expect(find.text('Dashboard'), findsWidgets);
      expect(sandbox, findsNothing);

      await openCurriculum(tester);
      expect(sandbox, findsNothing);

      await tester.tap(find.text('What JavaScript Is & Where It Runs'));
      await tester.pumpAndSettle();
      expect(find.text('A • INTRODUCTION'), findsOneWidget);
      expect(sandbox, findsOneWidget);
    },
  );

  testWidgets('Curriculum search finds lessons across collapsed levels', (
    tester,
  ) async {
    final settingsRepo = InMemorySettingsRepository(
      const AppSettings(onboardingCompleted: true),
    );
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: settingsRepo,
        learningRepo: _FakeLearningRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await openCurriculum(tester);

    // Level 6 starts collapsed, so its lesson is not in the list yet.
    expect(find.text('Remember Data with Storage and Cookies'), findsNothing);

    await tester.enterText(find.byType(TextField), 'cookie');
    await tester.pumpAndSettle();
    expect(find.text('Remember Data with Storage and Cookies'), findsOneWidget);
    expect(find.textContaining('matching lesson'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pumpAndSettle();
    expect(find.textContaining('No lessons match'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    final list = find
        .descendant(
          of: find.byType(CurriculumScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final level6 = find.text('Level 6: Browser APIs');
    await tester.scrollUntilVisible(level6, 300, scrollable: list);
    await tester.tap(level6);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Watch the Page with Observers'),
      300,
      scrollable: list,
    );
    expect(find.text('Watch the Page with Observers'), findsOneWidget);
  });

  testWidgets('Then vs now card flips eras and reveals reasons one by one', (
    tester,
  ) async {
    final lesson = lessonById('l6_storage_cookies')!;
    final learningRepo = _FakeLearningRepository()
      // A saved prediction unlocks the stages after Predict, as on a device.
      ..attempts.add(
        AssessmentAttemptRecord(
          id: 'p1',
          assessmentId: '${lesson.id}:prediction',
          lessonId: lesson.id,
          conceptTag: 'prediction',
          attemptType: 'prediction',
          passed: true,
          score: 1,
          hintsUsed: 0,
          submittedAnswer: '${lesson.prediction.correctIndex}',
          createdAt: DateTime(2026, 12, 16),
        ),
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learningRepositoryProvider.overrideWithValue(learningRepo),
          sandboxGatewayProvider.overrideWithValue(_FakeSandboxGateway()),
        ],
        child: MaterialApp(home: LessonScreen(lesson: lesson)),
      ),
    );
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
    }
    expect(find.text('F • EXPLANATION'), findsOneWidget);

    // Each stage is one large list item, so scroll by ensuring visibility.
    final card = find.text('THEN VS NOW');
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    expect(card, findsOneWidget);
    expect(find.textContaining('escape(value)'), findsOneWidget);

    await tester.ensureVisible(find.text('Today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.textContaining('escape(value)'), findsNothing);
    expect(find.textContaining('localStorage.setItem(KEY'), findsOneWidget);

    final reveal = find.text('Show the first change');
    await tester.ensureVisible(reveal);
    await tester.pumpAndSettle();
    await tester.tap(reveal);
    await tester.pumpAndSettle();
    final reasons = lesson.legacyComparison!.whatChanged;
    expect(find.text(reasons.first), findsOneWidget);
    expect(find.text(reasons[1]), findsNothing);
    expect(
      find.text('Why it changed (1 of ${reasons.length})'),
      findsOneWidget,
    );
  });
}
