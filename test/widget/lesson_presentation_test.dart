import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/core/widgets/code_block.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';
import 'package:js_first_principles_dom_lab/features/learning/presentation/lesson_screen.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/application/sandbox_watchdog_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../support/shell_test_app.dart';

/// Opens [lesson] with a saved prediction, which unlocks every stage. The
/// screen is very tall so a whole stage is visible without scrolling.
Future<void> openLesson(
  WidgetTester tester,
  Lesson lesson, {
  bool correct = true,
}) async {
  useScreen(tester, const Size(412, 30000));
  final right = lesson.prediction.correctIndex;
  final answer = correct ? right : (right == 0 ? 1 : 0);
  final repo = FakeLearningRepository()
    ..attempts.add(
      AssessmentAttemptRecord(
        id: 'p1',
        assessmentId: '${lesson.id}:prediction',
        lessonId: lesson.id,
        conceptTag: 'prediction',
        attemptType: 'prediction',
        passed: correct,
        score: correct ? 1 : 0,
        hintsUsed: 0,
        submittedAnswer: '$answer',
        createdAt: DateTime(2026, 12, 21),
      ),
    );
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        learningRepositoryProvider.overrideWithValue(repo),
        sandboxGatewayProvider.overrideWithValue(FakeSandboxGateway()),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: LessonScreen(lesson: lesson),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Opens everything on the stage that starts folded or hidden.
Future<void> revealAll(WidgetTester tester) async {
  for (final label in [RegExp(r'^Show model answer$'), RegExp('^Show hint')]) {
    while (find.textContaining(label).evaluate().isNotEmpty) {
      await tester.tap(find.textContaining(label).first);
      await tester.pumpAndSettle();
    }
  }
  final tiles = find.byType(ExpansionTile);
  for (var i = 0; i < tiles.evaluate().length; i++) {
    final header = find.descendant(
      of: tiles.at(i),
      matching: find.byType(ListTile),
    );
    await tester.tap(header.first);
    await tester.pumpAndSettle();
  }
}

/// Every piece of text on screen, except inside code panels and editors.
Iterable<String> visibleProse() sync* {
  for (final element in find.byType(RichText).evaluate()) {
    if (element.findAncestorWidgetOfExactType<CodeBlock>() != null) continue;
    yield (element.widget as RichText).text.toPlainText();
  }
}

final _colourLabel = RegExp(r'\b(AMBER|BLUE|GREEN|PURPLE|RED)\b|^[A-G] • ');
// A mark that is really part of code, such as `Hello, ${name}`, is fine.
final _rawMark = RegExp(r'`[^`$]*`');

void main() {
  setUpAll(loadRoboto);

  testWidgets('no lesson shows colour names or raw code marks', (tester) async {
    expect(availableLessons, isNotEmpty);
    final problems = <String>{};
    for (final lesson in availableLessons) {
      await openLesson(tester, lesson, correct: lesson.orderIndex.isEven);
      for (var stage = 0; stage < 7; stage++) {
        await revealAll(tester);
        for (final text in visibleProse()) {
          if (_colourLabel.hasMatch(text) || _rawMark.hasMatch(text)) {
            problems.add('${lesson.id} stage ${stage + 1}: $text');
          }
        }
        if (stage < 6) {
          await tester.tap(find.text('Continue'));
          await tester.pumpAndSettle();
        }
      }
    }
    expect(problems, isEmpty, reason: problems.take(15).join('\n'));
  });

  testWidgets('misunderstandings share one card with one heading', (
    tester,
  ) async {
    final lesson = lessonById('l1_what_is_js')!;
    await openLesson(tester, lesson);

    expect(find.text('Common misunderstandings'), findsOneWidget);
    expect(
      find.textContaining(RegExp('watch for this', caseSensitive: false)),
      findsNothing,
    );
    final card = find.byKey(const ValueKey('misunderstandings'));
    expect(card, findsOneWidget);
    for (final idea in lesson.commonMisunderstandings) {
      expect(
        find.descendant(
          of: card,
          matching: find.text(idea.replaceAll('`', '')),
        ),
        findsOneWidget,
      );
    }
  });
}
