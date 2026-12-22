import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/core/widgets/lab_ui.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/presentation/lesson_screen.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass_sidebar_panel.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/lab_chrome.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:js_first_principles_dom_lab/features/stats/presentation/stats_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/shell_test_app.dart';

LessonProgressRecord _record(
  int index,
  LessonCompletionStatus status,
  double mastery,
) {
  final lesson = availableLessons[index];
  return LessonProgressRecord(
    lessonId: lesson.id,
    contentVersion: 1,
    level: lesson.level.number,
    moduleId: lesson.moduleId,
    status: status,
    masteryScore: mastery,
    predictionCompleted: true,
    lastOpenedAt: DateTime(2026, 12, 20),
  );
}

/// One lesson in progress at 40% (the latest opened) and one completed at
/// 100%: average mastery 70%.
FakeLearningRepository _repoWithProgress() =>
    FakeLearningRepository()
      ..lessons.addAll([
        _record(1, LessonCompletionStatus.inProgress, 0.4),
        _record(0, LessonCompletionStatus.completed, 1),
      ]);

Future<void> _pump(
  WidgetTester tester, {
  FakeLearningRepository? repo,
  InMemorySettingsRepository? settings,
  Size size = phoneSize,
  bool disableAnimations = false,
  bool themeFromSettings = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  useScreen(tester, size);
  await tester.pumpWidget(
    buildTestApp(
      settingsRepo:
          settings ??
          InMemorySettingsRepository(
            const AppSettings(onboardingCompleted: true),
          ),
      learningRepo: repo,
      disableAnimations: disableAnimations,
      themeFromSettings: themeFromSettings,
    ),
  );
  await tester.pumpAndSettle();
}

Finder _countUp(String text) => find.byWidgetPredicate(
  (w) => w is CountUpText && '${w.value}${w.suffix}' == text,
);

void main() {
  setUpAll(loadRoboto);
  _semanticsTests();
  reviewFixTests();
  idleTests();
  hideOnScrollTests();
  wideTests();

  testWidgets('the Dashboard shows the learner\'s own figures', (tester) async {
    await _pump(tester, repo: _repoWithProgress());

    // Continue Learning names the lesson opened last, with its mastery.
    expect(find.text(availableLessons[1].title), findsOneWidget);
    expect(find.text('Mastery • 40%'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Avg Mastery'), 200);
    expect(_countUp('1'), findsNWidgets(2)); // completed, in progress
    expect(_countUp('70%'), findsOneWidget);
  });

  testWidgets('Continue Lesson opens that lesson', (tester) async {
    await _pump(tester, repo: _repoWithProgress());
    await tester.tap(find.text('Continue Lesson'));
    await tester.pumpAndSettle();
    final screen = tester.widget<LessonScreen>(find.byType(LessonScreen));
    expect(screen.lesson.id, availableLessons[1].id);
  });

  testWidgets('the bottom bar marks the page it shows', (tester) async {
    await _pump(tester, repo: _repoWithProgress());
    final bar = find.byType(LabBottomNav);
    expect(bar, findsOneWidget);

    bool selected(String label) =>
        tester
            .getSemantics(find.descendant(of: bar, matching: find.text(label)))
            .flagsCollection
            .isSelected ==
        Tristate.isTrue;

    expect(selected('Home'), isTrue);
    await tester.tap(find.descendant(of: bar, matching: find.text('Stats')));
    await tester.pumpAndSettle();
    expect(selected('Stats'), isTrue);
    expect(selected('Home'), isFalse);
    expect(find.byType(StatsScreen), findsOneWidget);
    expect(
      find.text('1 of ${availableLessons.length} lessons completed'),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: bar, matching: find.text('Lessons')));
    await tester.pumpAndSettle();
    expect(selected('Lessons'), isTrue);
    expect(find.text('Your JavaScript learning path'), findsOneWidget);
  });

  testWidgets('Stats lists every level with its own counts', (tester) async {
    await _pump(tester, repo: _repoWithProgress());
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    final level1 = availableLessons
        .where((l) => l.level == availableLessons[0].level)
        .length;
    await tester.scrollUntilVisible(
      find.textContaining('1 of $level1 completed'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(StatsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // Level 1: one completed (100%) and one at 40%, so mastery 70%.
    expect(find.text('1 of $level1 completed • mastery 70%'), findsOneWidget);
  });

  testWidgets('the header toggle switches between light and dark', (
    tester,
  ) async {
    final settings = InMemorySettingsRepository(
      const AppSettings(onboardingCompleted: true, themeMode: ThemeMode.light),
    );
    await _pump(tester, settings: settings, themeFromSettings: true);
    expect(
      Theme.of(tester.element(find.byType(LabBottomNav))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byTooltip('Dark theme'));
    await tester.pumpAndSettle();
    expect((await settings.load()).themeMode, ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(LabBottomNav))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byTooltip('Light theme'));
    await tester.pumpAndSettle();
    expect((await settings.load()).themeMode, ThemeMode.light);
  });

  testWidgets('with reduced motion the figures are final at once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    useScreen(tester, const Size(412, 2400));
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
        learningRepo: _repoWithProgress(),
        disableAnimations: true,
      ),
    );
    // Let the stored progress load, without letting animations run.
    await tester.pump();
    await tester.pump();
    expect(find.text('70%'), findsOneWidget);
    // After a frame for any route settling, nothing is left animating.
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('wide screens use the side bar, not the bottom bar', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1100, 800));
    expect(find.byType(LabBottomNav), findsNothing);
    expect(find.byType(HeaderMenuButton), findsNothing);
  });
}

void _semanticsTests() {
  testWidgets('screen readers can press the main gradient buttons', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, repo: _repoWithProgress());
    for (final label in ['Continue Lesson', 'Level 1: Foundations']) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(
          label: label,
          isButton: true,
          hasTapAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
        reason: label,
      );
    }
    for (final label in ['Home', 'Lessons', 'Stats', 'Settings']) {
      final node = tester.getSemantics(
        find.descendant(
          of: find.byType(LabBottomNav),
          matching: find.text(label),
        ),
      );
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: label,
      );
    }
    for (final tooltip in ['Light theme', 'Dark theme']) {
      final node = tester.getSemantics(find.byTooltip(tooltip));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: tooltip,
      );
    }
    await tester.scrollUntilVisible(find.text('Avg Mastery'), 200);
    final card = tester.getSemantics(find.text('Avg Mastery'));
    expect(card.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });
}

void reviewFixTests() {
  test('main filled buttons wear the action gradient, except in high '
      'contrast and where a button has its own colour', () {
    final normal = AppTheme.light().filledButtonTheme.style!;
    expect(normal.backgroundBuilder, isNotNull);
    final contrast = AppTheme.light(highContrast: true)
        .filledButtonTheme
        .style!;
    expect(contrast.backgroundBuilder, isNull);
    final quiet = AppTheme.quietButton(AppTheme.light().colorScheme);
    expect(quiet.backgroundBuilder, AppTheme.plainBackground);
  });

  testWidgets('a choice tile turns emerald when picked', (tester) async {
    int? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => RadioGroup<int>(
              groupValue: picked,
              onChanged: (v) => setState(() => picked = v),
              child: const Column(
                children: [
                  ChoiceTile<int>(value: 0, title: Text('one')),
                  ChoiceTile<int>(value: 1, title: Text('two')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    BoxDecoration box(String label) =>
        tester
                .widget<AnimatedContainer>(
                  find.ancestor(
                    of: find.text(label),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration!
            as BoxDecoration;
    final primary = AppTheme.light().colorScheme.primary;
    expect((box('two').border! as Border).top.color, isNot(primary));
    await tester.tap(find.text('two'));
    await tester.pumpAndSettle();
    expect(picked, 1);
    expect((box('two').border! as Border).top.color, primary);
    expect((box('one').border! as Border).top.color, isNot(primary));
  });

  testWidgets('the hero\'s two buttons share a row on a phone', (tester) async {
    await _pump(tester, repo: _repoWithProgress());
    final level = tester.getCenter(find.text('Level 1: Foundations'));
    final offline = tester.getCenter(find.text('Offline Ready'));
    expect((level.dy - offline.dy).abs(), lessThan(4));
  });

  testWidgets('the menu and the bottom bar use the same names', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final panel = find.byType(GlassSidebarPanel);
    for (final name in ['Home', 'Lessons', 'Stats']) {
      expect(
        find.descendant(of: panel, matching: find.text(name)),
        findsOneWidget,
        reason: name,
      );
    }
  });
}

void idleTests() {
  testWidgets('once the page has settled nothing keeps animating', (
    tester,
  ) async {
    await _pump(tester, repo: _repoWithProgress());
    // Long enough for the entrances, count-ups and the art's last loop.
    await tester.pump(const Duration(seconds: 20));
    expect(tester.binding.transientCallbackCount, 0);
    for (final page in ['Stats', 'Lessons']) {
      await tester.tap(
        find.descendant(
          of: find.byType(LabBottomNav),
          matching: find.text(page),
        ),
      );
      // A frame to start the page's animations, then time for them all.
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 5));
      }
      expect(tester.binding.transientCallbackCount, 0, reason: page);
    }
  });
}

void hideOnScrollTests() {
  double barHeight(WidgetTester tester) =>
      tester.getSize(find.byType(LabBottomNav).hitTestable()).height;

  testWidgets('the bottom bar slides away on scroll down, back on scroll up', (
    tester,
  ) async {
    await _pump(tester, repo: _repoWithProgress());
    expect(find.byType(LabBottomNav).hitTestable(), findsOneWidget);
    expect(barHeight(tester), greaterThan(40));

    final page = find.text('Continue Learning');
    await tester.drag(page, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(LabBottomNav).hitTestable(), findsNothing);

    await tester.drag(find.text('Your Progress'), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(find.byType(LabBottomNav).hitTestable(), findsOneWidget);
  });

  testWidgets('with a screen reader on the bar never hides', (tester) async {
    SharedPreferences.setMockInitialValues({});
    useScreen(tester, phoneSize);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(accessibleNavigation: true),
        child: buildTestApp(
          settingsRepo: InMemorySettingsRepository(
            const AppSettings(onboardingCompleted: true),
          ),
          learningRepo: _repoWithProgress(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.text('Continue Learning'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.byType(LabBottomNav).hitTestable(), findsOneWidget);
  });
}

void wideTests() {
  testWidgets('on a wide screen pages keep a readable width', (tester) async {
    await _pump(tester, size: const Size(1600, 900));
    await tester.tap(find.byTooltip('Lessons'));
    await tester.pumpAndSettle();
    final header = tester.getSize(
      find
          .ancestor(
            of: find.text('Your JavaScript learning path'),
            matching: find.byType(LabCard),
          )
          .first,
    );
    expect(header.width, lessThanOrEqualTo(960));
  });
}
