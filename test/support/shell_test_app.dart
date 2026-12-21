import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/app_database.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/app_shell_screen.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/application/sandbox_watchdog_controller.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/android_sandbox_bridge.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/sandbox_capabilities.dart';
import 'package:js_first_principles_dom_lab/features/settings/application/settings_controller.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Phone size used by default for shell tests (the test default, 800x600, is
/// wide enough to show the tablet icon bar).
const phoneSize = Size(412, 892);

/// Loads Android's real font. The default test font draws every letter as a
/// wide square, which makes correct layouts overflow at phone width.
Future<void> loadRoboto() async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
    final bytes = File('$fonts/Roboto-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Sizes the test screen in logical pixels and restores it afterwards.
void useScreen(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// The app shell with in-memory storage and no native code.
Widget buildTestApp({
  required InMemorySettingsRepository settingsRepo,
  FakeLearningRepository? learningRepo,
  ThemeMode themeMode = ThemeMode.light,
  double textScale = 1,
  bool disableAnimations = false,
  bool themeFromSettings = false,
  List<Override> extraOverrides = const [],
}) {
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settingsRepo),
      learningRepositoryProvider.overrideWithValue(
        learningRepo ?? FakeLearningRepository(),
      ),
      sandboxGatewayProvider.overrideWithValue(FakeSandboxGateway()),
      ...extraOverrides,
    ],
    // With themeFromSettings, the theme follows the saved setting and fades
    // over 450ms, as in the real app.
    child: Consumer(
      builder: (context, ref, _) => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeFromSettings
            ? ref.watch(
                settingsControllerProvider.select((s) => s.settings.themeMode),
              )
            : themeMode,
        themeAnimationDuration: const Duration(milliseconds: 450),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: child!,
        ),
        home: const AppShellScreen(),
      ),
    ),
  );
}

class FakeLearningRepository implements LearningRepository {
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

class FakeSandboxGateway implements SandboxWebViewGateway {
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
