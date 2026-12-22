import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/app_actions/data/app_actions.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/app_shell_screen.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass/glass_backdrop.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass_sidebar_panel.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass_sidebar_rail.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/shell_test_app.dart';

const _tablet = Size(1280, 800);
const _phoneOnItsSide = Size(850, 390);

void main() {
  setUpAll(loadRoboto);

  late InMemorySettingsRepository settings;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    settings = InMemorySettingsRepository(
      const AppSettings(onboardingCompleted: true),
    );
  });

  Future<void> pumpApp(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
    bool disableAnimations = false,
    bool themeFromSettings = false,
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: settings,
        textScale: textScale,
        disableAnimations: disableAnimations,
        themeFromSettings: themeFromSettings,
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inPanel(Finder matching) =>
      find.descendant(of: find.byType(GlassSidebarPanel), matching: matching);

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
  }

  Future<void> tapInPanel(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(inPanel(target));
    await tester.pumpAndSettle();
    await tester.tap(inPanel(target));
    await tester.pumpAndSettle();
  }

  Future<bool> back(WidgetTester tester) async {
    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    return handled;
  }

  group('phone panel', () {
    testWidgets('Curriculum folds open to its levels and opens one', (
      tester,
    ) async {
      await pumpApp(tester, phoneSize);
      await openMenu(tester);
      expect(inPanel(find.text('Browser APIs')), findsNothing);

      await tapInPanel(tester, find.byTooltip('Show levels'));
      expect(inPanel(find.text('Browser APIs')), findsOneWidget);
      await tapInPanel(tester, find.byTooltip('Hide levels'));
      expect(inPanel(find.text('Browser APIs')), findsNothing);

      await tapInPanel(tester, find.byTooltip('Show levels'));
      await tapInPanel(tester, find.text('Browser APIs'));
      expect(find.byType(GlassSidebarPanel), findsNothing);
      expect(
        find.text(CurriculumLevel.level6BrowserApis.title).hitTestable(),
        findsOneWidget,
      );
      final lesson = modulesForLevel(CurriculumLevel.level6BrowserApis)
          .first
          .lessons
          .first;
      expect(find.text(lesson.title), findsOneWidget);
    });

    testWidgets('Search opens the lesson search ready to type', (tester) async {
      await pumpApp(tester, phoneSize);
      await openMenu(tester);
      await tapInPanel(tester, find.text('Search lessons'));

      final field = tester.widget<EditableText>(
        find.byType(EditableText).hitTestable(),
      );
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('Back goes support page, menu, closed, Dashboard, exit', (
      tester,
    ) async {
      await pumpApp(tester, phoneSize);
      await openMenu(tester);
      await tapInPanel(tester, find.text('Quiz'));
      await openMenu(tester);
      await tapInPanel(tester, find.text('Support the app'));
      expect(inPanel(find.text('Rate the app')), findsOneWidget);
      expect(inPanel(find.text('Dashboard')), findsNothing);

      expect(await back(tester), isTrue);
      expect(inPanel(find.text('Rate the app')), findsNothing);
      expect(inPanel(find.text('Dashboard')), findsOneWidget);

      expect(await back(tester), isTrue);
      expect(find.byType(GlassSidebarPanel), findsNothing);
      expect(find.text('Mixed challenge'), findsOneWidget);

      expect(await back(tester), isTrue);
      expect(find.text('Mixed challenge'), findsNothing);
      expect(await back(tester), isFalse);
    });

    testWidgets('the menu opens on its first page every time', (tester) async {
      await pumpApp(tester, phoneSize);
      await openMenu(tester);
      await tapInPanel(tester, find.text('Support the app'));
      await tapInPanel(tester, find.byTooltip('Back to menu'));
      await tapInPanel(tester, find.text('Support the app'));
      await tester.tap(find.byTooltip('Close menu'));
      await tester.pumpAndSettle();
      await openMenu(tester);
      expect(inPanel(find.text('Dashboard')), findsOneWidget);
      expect(inPanel(find.text('Rate the app')), findsNothing);
    });

    testWidgets('Night mode switches between Dark and Light', (tester) async {
      await pumpApp(tester, phoneSize);
      await openMenu(tester);
      expect(inPanel(find.byType(Switch)), findsOneWidget);
      await tapInPanel(tester, find.text('Night mode'));
      expect((await settings.load()).themeMode, ThemeMode.dark);
    });

    testWidgets('Night mode blurs the page again once, not every frame', (
      tester,
    ) async {
      await pumpApp(tester, phoneSize, themeFromSettings: true);
      await openMenu(tester);
      final row = inPanel(find.text('Night mode'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      GlassBackdrop.debugCaptures = 0;
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(GlassBackdrop.debugCaptures, inInclusiveRange(1, 2));
    });

    testWidgets('a quick second tap on Night mode is not lost', (tester) async {
      await pumpApp(tester, phoneSize, themeFromSettings: true);
      await openMenu(tester);
      final row = inPanel(find.text('Night mode'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      // Mid-way through the fade the colours are still light, but the
      // switch shows what was chosen.
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.widget<Switch>(inPanel(find.byType(Switch))).value, isTrue);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect((await settings.load()).themeMode, ThemeMode.light);
    });

    testWidgets('largest text on a small phone still fits and works', (
      tester,
    ) async {
      await pumpApp(tester, const Size(320, 568), textScale: 2);
      await openMenu(tester);
      // One word, so one line: it must not break in the middle.
      final label = inPanel(find.text('Curriculum'));
      final word = TextPainter(
        text: TextSpan(
          text: 'Curriculum',
          style: tester
              .renderObject<RenderParagraph>(
                find.descendant(of: label, matching: find.byType(RichText)),
              )
              .text
              .style,
        ),
        textScaler: const TextScaler.linear(2),
        textDirection: TextDirection.ltr,
      )..layout();
      expect(tester.getSize(label).height, lessThan(word.height * 1.5));
      await tapInPanel(tester, find.byTooltip('Show levels'));
      await tapInPanel(tester, find.text('Support the app'));
      await tapInPanel(tester, find.text('Share with friends'));
      final actions = ProviderScope.containerOf(
        tester.element(find.byType(AppShellScreen)),
      ).read(appActionsProvider) as RecordingAppActions;
      expect(actions.calls, ['share']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('removed animations jump straight to the end', (tester) async {
      await pumpApp(tester, phoneSize, disableAnimations: true);
      await openMenu(tester);
      await tester.tap(inPanel(find.byTooltip('Show levels')));
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue, reason: 'ink splash only');
      final open = tester.getSize(inPanel(find.byType(SidebarFold))).height;
      await tester.pumpAndSettle();
      expect(tester.getSize(inPanel(find.byType(SidebarFold))).height, open);
      await tester.ensureVisible(inPanel(find.text('Support the app')));
      await tester.tap(inPanel(find.text('Support the app')));
      await tester.pump();
      expect(inPanel(find.text('Dashboard')), findsNothing);
      expect(
        tester.getTopLeft(inPanel(find.byTooltip('Back to menu'))).dx,
        lessThan(40),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('meets touch target and label guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, phoneSize);
      await openMenu(tester);
      await tapInPanel(tester, find.byTooltip('Show levels'));
      // Tapping scrolled the menu to bring the button to the top, leaving
      // the search field half hidden; a person opens the menu at its top.
      await tester.drag(
        inPanel(find.byType(Scrollable)).first,
        const Offset(0, 600),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });

  testWidgets('the glass shows a blurred copy of the page, not a live blur', (
    tester,
  ) async {
    await pumpApp(tester, phoneSize);
    await openMenu(tester);
    // A live blur redraws on every frame: 21 ms on a Pixel 3a, against 16.
    expect(find.byType(BackdropFilter), findsNothing);

    // The logo row sits over the navy header, the middle over the light page.
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(GlassSidebarPanel),
            matching: find.byType(RepaintBoundary),
          )
          .last,
    );
    final pixels = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = (await image.toByteData())!;
      Color at(int x, int y) {
        final i = (y * image.width + x) * 4;
        return Color.fromARGB(
          255,
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        );
      }

      return (at(200, 14), at(200, 470));
    });
    final (overBar, overPage) = pixels!;
    // The navy header shows through the glass, darker than the page.
    expect(
      overBar.computeLuminance(),
      lessThan(overPage.computeLuminance() - 0.05),
    );
  });

  group('wide icon bar', () {
    Finder rail(String tooltip) => find.descendant(
      of: find.byType(GlassSidebarRail),
      matching: find.byTooltip(tooltip),
    );

    testWidgets('replaces the menu button and sits beside the page', (
      tester,
    ) async {
      await pumpApp(tester, _tablet);
      expect(find.byTooltip('Open navigation menu'), findsNothing);
      expect(find.byType(GlassSidebarPanel), findsNothing);

      await tester.tap(rail('Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Mixed challenge'), findsOneWidget);
      expect(
        tester.getRect(find.byType(GlassSidebarRail)).right,
        lessThanOrEqualTo(tester.getRect(find.byType(IndexedStack).first).left),
      );
    });

    testWidgets('expands, and collapses by outside tap, Back and a choice', (
      tester,
    ) async {
      await pumpApp(tester, _tablet);
      Future<void> expand() async {
        await tester.tap(find.byTooltip('Expand menu'));
        await tester.pumpAndSettle();
        expect(inPanel(find.text('Dashboard')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(BackButton),
          ),
          findsNothing,
          reason: 'the menu has its own close button',
        );
      }

      await expand();
      await tester.tapAt(const Offset(900, 500));
      await tester.pumpAndSettle();
      expect(find.byType(GlassSidebarPanel), findsNothing);

      await expand();
      await tapInPanel(tester, find.text('Support the app'));
      expect(await back(tester), isTrue);
      expect(inPanel(find.text('Dashboard')), findsOneWidget);
      expect(await back(tester), isTrue);
      expect(find.byType(GlassSidebarPanel), findsNothing);

      await expand();
      await tester.tap(find.byTooltip('Collapse menu'));
      await tester.pumpAndSettle();
      expect(find.byType(GlassSidebarPanel), findsNothing);

      await expand();
      await tapInPanel(tester, find.text('Programs'));
      expect(find.byType(GlassSidebarPanel), findsNothing);
      expect(find.text('Hello, World!'), findsOneWidget);
      expect(await back(tester), isTrue);
      expect(await back(tester), isFalse);
    });

    testWidgets('the icon bar keeps its place when the menu opens and shuts', (
      tester,
    ) async {
      await pumpApp(tester, _phoneOnItsSide);
      Finder bar() => find
          .descendant(
            of: find.byType(GlassSidebarRail),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(bar(), const Offset(0, -200));
      await tester.pumpAndSettle();
      final state = tester.state<ScrollableState>(bar());
      final place = state.position.pixels;
      expect(place, greaterThan(0));

      await tester.tap(find.byTooltip('Expand menu'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      // Opening starts the blur; the bar under it is the same, not rebuilt.
      expect(tester.state<ScrollableState>(bar()), same(state));

      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Collapse menu'));
      await tester.pumpAndSettle();
      expect(tester.state<ScrollableState>(bar()).position.pixels, place);
    });

    testWidgets('every item is reachable on a phone held sideways', (
      tester,
    ) async {
      await pumpApp(tester, _phoneOnItsSide);
      // Little height: the icons get the room the streak would take.
      expect(
        find.descendant(
          of: find.byType(GlassSidebarRail),
          matching: find.byIcon(Icons.local_fire_department),
        ),
        findsNothing,
      );
      for (final label in [
        'Search lessons',
        'Dashboard',
        'Curriculum',
        'JS Compiler',
        'Quiz',
        'Q&A',
        'Programs',
        'Support the app',
        'Settings',
        'About & Privacy',
        'Turn on night mode',
      ]) {
        await tester.ensureVisible(rail(label));
        await tester.pumpAndSettle();
        expect(rail(label).hitTestable(), findsOneWidget, reason: label);
      }
      await tester.tap(find.byTooltip('Expand menu'));
      await tester.pumpAndSettle();
      await tapInPanel(tester, find.text('Replay Onboarding'));
      expect(find.text('Step 1 of 4'), findsOneWidget);
    });

    testWidgets('the bar stretches into the panel instead of jumping', (
      tester,
    ) async {
      await pumpApp(tester, _tablet);
      double width() => tester.getSize(find.byType(GlassSidebarRail)).width;
      final collapsed = width();
      await tester.tap(find.byTooltip('Expand menu'));
      await tester.pump();
      expect(width(), collapsed);
      await tester.pump(const Duration(milliseconds: 120));
      final halfway = width();
      await tester.pumpAndSettle();
      expect(halfway, greaterThan(collapsed));
      expect(halfway, lessThan(width()));
    });

    testWidgets('Support opens straight to its page', (tester) async {
      await pumpApp(tester, _tablet);
      await tester.tap(rail('Support the app'));
      await tester.pumpAndSettle();
      expect(inPanel(find.text('Send feedback')), findsOneWidget);
    });

    testWidgets('turning the phone keeps the page and never strands the menu', (
      tester,
    ) async {
      await pumpApp(tester, phoneSize);
      await openMenu(tester);
      await tapInPanel(tester, find.text('Q&A'));
      await tester.enterText(find.byType(TextField).hitTestable(), 'closure');
      await openMenu(tester);

      tester.view.physicalSize = _phoneOnItsSide;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(await back(tester), isTrue);
      expect(find.byType(GlassSidebarPanel), findsNothing);
      expect(find.text('closure'), findsOneWidget);
      expect(find.byType(GlassSidebarRail), findsOneWidget);

      await tester.tap(find.byTooltip('Expand menu'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = phoneSize;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(GlassSidebarPanel), findsNothing);
      expect(find.text('closure'), findsOneWidget);
      // Still on Q&A: one Back returns to the Dashboard, the next one exits.
      expect(await back(tester), isTrue);
      expect(await back(tester), isFalse);
    });
  });
}
