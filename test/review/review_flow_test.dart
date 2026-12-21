import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:js_first_principles_dom_lab/core/widgets/prose_text.dart';

import '../support/shell_test_app.dart';

/// Lesson text is drawn by [ProseText], which shows code words as code.
Finder prose(String text) =>
    find.byWidgetPredicate((w) => w is ProseText && w.text == text);

Finder proseContaining(String part) =>
    find.byWidgetPredicate((w) => w is ProseText && w.text.contains(part));

void main() {
  setUpAll(loadRoboto);

  final lesson = availableLessons.first;
  final assessmentId = '${lesson.id}:prediction';
  final correct = lesson.prediction.options[lesson.prediction.correctIndex];
  final wrongIndex = lesson.prediction.correctIndex == 0 ? 1 : 0;

  Future<FakeLearningRepository> pumpWithMiss(
    WidgetTester tester, {
    int daysAgo = 1,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final repo = FakeLearningRepository();
    final when = DateTime.now().subtract(Duration(days: daysAgo));
    repo.attempts.add(
      AssessmentAttemptRecord(
        id: 'miss',
        assessmentId: assessmentId,
        lessonId: lesson.id,
        conceptTag: 'prediction',
        attemptType: 'prediction',
        passed: false,
        score: 0,
        hintsUsed: 0,
        createdAt: when,
      ),
    );
    useScreen(tester, const Size(412, 3000));
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
        learningRepo: repo,
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  final card = find.byKey(const ValueKey('review-card'));

  testWidgets('a missed prediction is due again and can be answered', (
    tester,
  ) async {
    final repo = await pumpWithMiss(tester);
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('1 question to review')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining(lesson.title)),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: card, matching: find.text('Start review')),
    );
    await tester.pumpAndSettle();
    expect(prose(lesson.prediction.question), findsOneWidget);
    expect(find.text('1 of 1'), findsOneWidget);

    await tester.tap(prose(correct));
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);

    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 right'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final review = repo.attempts.firstWhere((a) => a.attemptType == 'review');
    expect(review.assessmentId, assessmentId);
    expect(review.passed, isTrue);
    // Right on a later day: it comes back in 3 days, so nothing is due now.
    expect(
      find.descendant(of: card, matching: find.textContaining('Next review')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Start review')),
      findsNothing,
    );
  });

  testWidgets('a wrong review answer explains and stays weak', (tester) async {
    final repo = await pumpWithMiss(tester);
    await tester.tap(
      find.descendant(of: card, matching: find.text('Start review')),
    );
    await tester.pumpAndSettle();
    await tester.tap(prose(lesson.prediction.options[wrongIndex]));
    await tester.pump();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite'), findsOneWidget);
    expect(prose('Answer: $correct'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 right'), findsOneWidget);
    expect(
      repo.attempts.where((a) => a.attemptType == 'review').single.passed,
      isFalse,
    );
  });

  testWidgets('a miss from today is not due yet', (tester) async {
    await pumpWithMiss(tester, daysAgo: 0);
    expect(
      find.descendant(of: card, matching: find.text('Start review')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('Next review tomorrow'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('no card before anything has been missed', (tester) async {
    SharedPreferences.setMockInitialValues({});
    useScreen(tester, const Size(412, 3000));
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(card, findsNothing);
  });
}
