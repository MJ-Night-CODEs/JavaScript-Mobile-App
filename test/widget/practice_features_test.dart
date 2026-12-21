import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/features/engagement/application/engagement_controller.dart';
import 'package:js_first_principles_dom_lab/features/engagement/data/engagement_store.dart';
import 'package:js_first_principles_dom_lab/features/programs/data/program_library.dart';
import 'package:js_first_principles_dom_lab/features/programs/presentation/program_detail_screen.dart';
import 'package:js_first_principles_dom_lab/features/programs/presentation/programs_screen.dart';
import 'package:js_first_principles_dom_lab/features/qa/presentation/qa_screen.dart';
import 'package:js_first_principles_dom_lab/features/quiz/data/quiz_bank.dart';
import 'package:js_first_principles_dom_lab/features/quiz/domain/quiz_models.dart';
import 'package:js_first_principles_dom_lab/features/quiz/presentation/quiz_home_screen.dart';
import 'package:js_first_principles_dom_lab/features/quiz/presentation/quiz_session_screen.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/application/compiler_launch.dart';
import 'package:material_ui/material_ui.dart';

ProviderContainer _container() {
  final container = ProviderContainer(
    overrides: [
      engagementStoreProvider.overrideWithValue(MemoryEngagementStore()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget _app(ProviderContainer container, Widget home) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: home is Scaffold ? home : Scaffold(body: home)),
    );

void main() {
  const questions = [
    QuizQuestion(
      id: 'q1',
      prompt: 'Which keyword declares a constant?',
      options: ['var', 'let', 'const'],
      answer: 2,
      explanation: 'const cannot be reassigned.',
    ),
    QuizQuestion(
      id: 'q2',
      prompt: 'What does this print?',
      code: 'console.log(typeof null);',
      options: ['null', 'object', 'undefined'],
      answer: 1,
      explanation: 'A historical quirk.',
      kind: QuizKind.output,
    ),
  ];

  testWidgets('a quiz gives feedback, scores, reviews mistakes and records '
      'the result', (tester) async {
    final container = _container();
    await tester.pumpWidget(
      _app(
        container,
        QuizSessionScreen(
          topicId: 'test',
          title: 'Test quiz',
          questions: questions,
          random: Random(1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);

    // Answer each question: the first one wrong, the second one right.
    for (var i = 0; i < 2; i++) {
      final q = questions.firstWhere(
        (q) => find.text(q.prompt).evaluate().isNotEmpty,
      );
      final wrong = q.options.firstWhere((o) => o != q.correctOption);
      await tester.tap(find.text(i == 0 ? wrong : q.correctOption));
      await tester.pumpAndSettle();
      expect(find.text(i == 0 ? 'Not quite' : 'Correct'), findsOneWidget);
      expect(find.text(q.explanation), findsOneWidget);
      final next = find.text(i == 0 ? 'Next question' : 'See results');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }

    expect(find.text('50%'), findsOneWidget);
    expect(find.text('1 of 2 correct'), findsOneWidget);
    expect(find.text('Review your mistakes'), findsOneWidget);
    final stats = container.read(engagementProvider);
    expect(stats.quizBest['test'], 50);
    expect(stats.quizzesCompleted, 1);
    expect(stats.questionsCorrect, 1);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets('quiz home lists every topic and the mixed challenge', (
    tester,
  ) async {
    final container = _container();
    await tester.pumpWidget(_app(container, const QuizHomeScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Mixed challenge'), findsOneWidget);
    expect(find.text(quizTopics.first.title), findsOneWidget);
    await tester.tap(find.text(quizTopics.first.title));
    await tester.pumpAndSettle();
    expect(find.byType(QuizSessionScreen), findsOneWidget);
    expect(
      find.text('1 / ${quizTopics.first.questions.length}'),
      findsOneWidget,
    );
  });

  testWidgets('programs can be searched, opened and sent to the compiler', (
    tester,
  ) async {
    final container = _container();
    await tester.pumpWidget(_app(container, const ProgramsScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'palindrome');
    await tester.pumpAndSettle();
    expect(find.text('Palindrome checker'), findsOneWidget);
    expect(find.text('FizzBuzz'), findsNothing);
    await tester.tap(find.text('Palindrome checker'));
    await tester.pumpAndSettle();

    expect(find.byType(ProgramDetailScreen), findsOneWidget);
    expect(find.text('You will practise'), findsOneWidget);
    await tester.tap(find.text('Run in JS Compiler'));
    await tester.pump();
    final request = container.read(compilerLaunchProvider);
    expect(request?.workspace.displayTitle, 'Palindrome checker');
    expect(request?.run, isTrue);
    expect(request?.workspace.files['main.js'], programById('palindrome')!.js);
    expect(container.read(engagementProvider).lastActiveDay, isNotNull);
  });

  testWidgets('Q&A filters by search and category and runs examples', (
    tester,
  ) async {
    final container = _container();
    await tester.pumpWidget(_app(container, const QaScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'closure');
    await tester.pumpAndSettle();
    await tester.tap(find.text('What is a closure?'));
    await tester.pumpAndSettle();
    final run = find.text('Run in JS Compiler');
    await tester.ensureVisible(run);
    await tester.pumpAndSettle();
    await tester.tap(run);
    await tester.pump();
    final request = container.read(compilerLaunchProvider);
    expect(request?.workspace.files['main.js'], contains('makeCounter'));

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Basics'));
    await tester.pumpAndSettle();
    final cards = find.byType(ExpansionTile);
    expect(cards, findsWidgets);
    // Every card on screen is a Basics question.
    expect(
      find.descendant(of: cards, matching: find.text('Basics')),
      findsNWidgets(cards.evaluate().length),
    );
    expect(find.text('What is a closure?'), findsNothing);
  });

  testWidgets('the Q&A run button is quieter than the main button', (
    tester,
  ) async {
    final container = _container();
    final theme = AppTheme.light();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: theme,
          home: const Scaffold(body: QaScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'closure');
    await tester.pumpAndSettle();
    await tester.tap(find.text('What is a closure?'));
    await tester.pumpAndSettle();
    final fill = tester
        .widget<Material>(
          find
              .ancestor(
                of: find.text('Run in JS Compiler'),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    // The tangerine accent marks only the main next step on a page.
    expect(fill, theme.colorScheme.secondaryContainer);
  });
}
