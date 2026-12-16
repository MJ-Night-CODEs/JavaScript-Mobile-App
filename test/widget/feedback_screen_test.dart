import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/app_actions/data/app_actions.dart';
import 'package:js_first_principles_dom_lab/features/feedback/presentation/feedback_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<RecordingAppActions> pump(WidgetTester tester) async {
    final actions = RecordingAppActions();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appActionsProvider.overrideWithValue(actions)],
        child: const MaterialApp(home: FeedbackScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return actions;
  }

  Future<void> revealSend(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Send'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  FilledButton sendButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.ancestor(
      of: find.text('Send'),
      matching: find.byWidgetPredicate((w) => w is FilledButton),
    ),
  );

  testWidgets('sends the chosen kind, the message and version details', (
    tester,
  ) async {
    final actions = await pump(tester);
    await tester.tap(find.text('Suggest an idea'));
    await revealSend(tester);
    expect(sendButton(tester).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '  Add a regex lesson  ');
    await tester.pumpAndSettle();
    expect(sendButton(tester).onPressed, isNotNull);
    expect(find.textContaining('App: JS First Principles'), findsOneWidget);

    await revealSend(tester);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(actions.calls, ['feedback']);
    final sent = actions.feedback.single;
    expect(sent.subject, contains('Suggest an idea'));
    expect(sent.body, startsWith('Add a regex lesson\n\n---\n'));
    expect(sent.body, contains('1.0.0 (build 1)'));
    expect(find.textContaining('Thank you!'), findsOneWidget);
    // The form is cleared so the same message is not sent twice.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('version details can be left out, and failures are explained', (
    tester,
  ) async {
    final actions = await pump(tester);
    actions.feedbackChannel = FeedbackChannel.failed;
    await tester.enterText(find.byType(TextField), 'The quiz froze');
    await tester.tap(find.text('Include app and Android version'));
    await tester.pumpAndSettle();
    expect(find.textContaining('App: JS First Principles'), findsNothing);

    await revealSend(tester);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(actions.feedback.single.body, 'The quiz froze');
    expect(find.textContaining('No email or messaging app'), findsOneWidget);
    // Kept, so the learner can try again.
    expect(find.text('The quiz froze'), findsOneWidget);
  });

  testWidgets('closing the share sheet keeps the message', (tester) async {
    final actions = await pump(tester);
    actions.feedbackChannel = FeedbackChannel.cancelled;
    await tester.enterText(find.byType(TextField), 'Half-written idea');
    await revealSend(tester);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Not sent. Your message is kept.'), findsOneWidget);
    expect(find.textContaining('Thank you'), findsNothing);
    expect(find.text('Half-written idea'), findsOneWidget);
  });
}
