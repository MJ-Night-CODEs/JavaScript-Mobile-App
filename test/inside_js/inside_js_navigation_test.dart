import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/inside_js/data/machine_traces.dart';
import 'package:js_first_principles_dom_lab/features/inside_js/presentation/trace_page.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass_sidebar_panel.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/shell_test_app.dart';
import '../widget/lesson_presentation_test.dart' show openLesson;

void main() {
  setUpAll(loadRoboto);

  testWidgets('Inside JS lists every walkthrough and opens one', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    useScreen(tester, const Size(412, 4000));
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(GlassSidebarPanel),
        matching: find.text('Inside JS'),
      ),
    );
    await tester.pumpAndSettle();
    for (final trace in machineTraces) {
      expect(find.text(trace.title), findsOneWidget, reason: trace.id);
    }
    await tester.tap(find.text('A closure keeps its scope'));
    await tester.pumpAndSettle();
    expect(find.byType(TracePage), findsOneWidget);
    expect(find.textContaining('Step 1 of'), findsOneWidget);
  });

  testWidgets("a lesson's mental model links to its walkthrough", (
    tester,
  ) async {
    final lesson = lessonById('l2_functions_callbacks_closures')!;
    await openLesson(tester, lesson);
    // A phone-height screen: the page-turn animation snapshots the screen,
    // and the helper's very tall one is too large to draw.
    useScreen(tester, phoneSize);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2. Mental model'));
    await tester.pumpAndSettle();
    final watch = find.text('Watch it run');
    await tester.ensureVisible(watch);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Step through it'));
    await tester.pumpAndSettle();
    expect(find.byType(TracePage), findsOneWidget);
    expect(find.text('A closure keeps its scope'), findsOneWidget);
  });

  testWidgets('lessons without a walkthrough show no link', (tester) async {
    final lesson = availableLessons.firstWhere(
      (l) => traceForLesson(l.id) == null,
    );
    await openLesson(tester, lesson);
    await tester.tap(find.text('2. Mental model'));
    await tester.pumpAndSettle();
    expect(find.text('Watch it run'), findsNothing);
  });
}
