import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/app_actions/data/app_actions.dart';
import 'package:js_first_principles_dom_lab/features/engagement/application/engagement_controller.dart';
import 'package:js_first_principles_dom_lab/features/feedback/presentation/feedback_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<RecordingAppActions> pump(WidgetTester tester) async {
    final actions = RecordingAppActions();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appActionsProvider.overrideWithValue(actions),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 22, 14, 5)),
        ],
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
    // Category and date first, then the message, then the details.
    expect(
      sent.body,
      startsWith(
        'Category: Suggest an idea\n'
        'Sent: 2026-12-22 14:05 (UTC',
      ),
    );
    expect(sent.body, contains(')\n\nAdd a regex lesson\n\n---\n'));
    expect(sent.body, contains('1.0.0 (build 1)'));
    expect(
      find.textContaining('Press Send there to deliver it'),
      findsOneWidget,
    );
    expect(find.textContaining('Thank you!'), findsOneWidget);
    // Kept: the app cannot tell whether the learner picked an email app or
    // closed Android's "Open with" menu, so nothing they wrote is lost.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '  Add a regex lesson  ',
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
    final body = actions.feedback.single.body;
    expect(body, startsWith('Category: Report a bug\nSent: 2026-12-22 14:05'));
    expect(body, endsWith('\n\nThe quiz froze'));
    expect(body, isNot(contains('App: JS First Principles')));
    expect(find.textContaining('Not sent: no email app'), findsOneWidget);
    expect(find.textContaining('Thank you'), findsNothing);
    // Kept, so the learner can try again.
    expect(find.text('The quiz froze'), findsOneWidget);

    // Copy gives the whole email, addressed, for another way to send it.
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(copied, startsWith('To: onight252@gmail.com\nSubject: '));
    expect(copied, endsWith(body));
    expect(find.textContaining('Copied. Paste it'), findsOneWidget);
  });

  test('the email is addressed to the Gmail inbox, fully encoded', () {
    final uri = feedbackMailto(
      subject: 'JS Lab feedback: Fix a lesson or answer',
      body: 'Category: Fix a lesson or answer\nQ&A #3? 50% off = "é"',
    );
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'onight252@gmail.com');
    final raw = uri.toString();
    // Spaces as %20 (not +), and & ? = # inside the text escaped, so the
    // email app reads the subject and body exactly.
    expect(raw, isNot(contains('+')));
    expect(raw, contains('subject=JS%20Lab%20feedback'));
    final parts = Uri.splitQueryString(uri.query);
    expect(parts.keys, ['subject', 'body']);
    expect(parts['subject'], 'JS Lab feedback: Fix a lesson or answer');
    expect(
      parts['body'],
      'Category: Fix a lesson or answer\nQ&A #3? 50% off = "é"',
    );
  });
}
