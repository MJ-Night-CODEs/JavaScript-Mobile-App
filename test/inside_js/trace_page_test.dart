import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/core/widgets/prose_text.dart';
import 'package:js_first_principles_dom_lab/features/inside_js/data/machine_traces.dart';
import 'package:js_first_principles_dom_lab/features/inside_js/domain/machine_trace.dart';
import 'package:js_first_principles_dom_lab/features/inside_js/presentation/trace_page.dart';
import 'package:material_ui/material_ui.dart';

import '../support/shell_test_app.dart';

MachineTrace _trace(String id) => machineTraces.firstWhere((t) => t.id == id);

Finder _note(String part) =>
    find.byWidgetPredicate((w) => w is ProseText && w.text.contains(part));

void main() {
  setUpAll(loadRoboto);

  Future<void> open(
    WidgetTester tester,
    MachineTrace trace, {
    Size size = const Size(412, 2400),
    double textScale = 1,
    ThemeData? theme,
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: TracePage(key: UniqueKey(), trace: trace),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('steps forward and back through a closure', (tester) async {
    final trace = _trace('closures');
    await open(tester, trace);
    expect(find.text('Step 1 of ${trace.steps.length}'), findsOneWidget);
    expect(find.text('Call stack'), findsOneWidget);
    expect(find.text('Memory'), findsOneWidget);
    expect(find.text('Console'), findsOneWidget);
    // This walkthrough never queues work or touches the page.
    expect(find.text('Waiting work'), findsNothing);
    expect(find.text('Page'), findsNothing);
    expect(find.text('Back'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Back'))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of ${trace.steps.length}'), findsOneWidget);
    expect(_note('pushes its frame'), findsOneWidget);
    expect(find.text("makeCounter's scope"), findsOneWidget);
    // The new frame and the scope it made are marked as changed.
    expect(find.bySemanticsLabel(RegExp('changed')), findsWidgets);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of ${trace.steps.length}'), findsOneWidget);
  });

  testWidgets('the last step shows the output and can start again', (
    tester,
  ) async {
    final trace = _trace('closures');
    await open(tester, trace);
    for (var i = 1; i < trace.steps.length; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Start again'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('2'), findsWidgets);
    await tester.tap(find.text('Start again'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of ${trace.steps.length}'), findsOneWidget);
  });

  testWidgets('a reference shows what it points at', (tester) async {
    final trace = _trace('values_references');
    await open(tester, trace);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    // p and q both point at the one object.
    expect(find.text('→ Object'), findsNWidgets(2));
  });

  testWidgets('the event loop shows its queues', (tester) async {
    final trace = _trace('event_loop');
    await open(tester, trace);
    expect(find.text('Waiting work'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('timer callback'), findsOneWidget);
  });

  testWidgets('page walkthroughs show the tree and nodes off the page', (
    tester,
  ) async {
    final trace = _trace('dom_tree');
    await open(tester, trace);
    expect(find.text('Page'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Not in the page yet'), findsOneWidget);
  });

  for (final trace in machineTraces) {
    testWidgets('${trace.id} fits a small phone at 2x text, light and dark', (
      tester,
    ) async {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        await open(
          tester,
          trace,
          size: const Size(360, 5000),
          textScale: 2,
          theme: theme,
        );
        for (var i = 1; i < trace.steps.length; i++) {
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}
