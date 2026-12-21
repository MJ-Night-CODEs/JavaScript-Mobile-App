import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/features/learning/application/curriculum_request.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';
import 'package:js_first_principles_dom_lab/features/learning/presentation/curriculum_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../support/shell_test_app.dart';

void main() {
  setUpAll(loadRoboto);

  late ProviderContainer container;

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(body: CurriculumScreen(onOpenLesson: (_) async {})),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    container = ProviderContainer(
      overrides: [
        learningRepositoryProvider.overrideWithValue(FakeLearningRepository()),
      ],
    );
    addTearDown(container.dispose);
  });

  String firstLesson(CurriculumLevel level) =>
      modulesForLevel(level).first.lessons.first.title;

  testWidgets('a request made before the screen exists opens that level', (
    tester,
  ) async {
    useScreen(tester, phoneSize);
    container
        .read(curriculumRequestProvider.notifier)
        .openLevel(CurriculumLevel.level5Events);
    await pumpScreen(tester);

    expect(
      find.text(CurriculumLevel.level5Events.title).hitTestable(),
      findsOneWidget,
    );
    expect(
      find.text(firstLesson(CurriculumLevel.level5Events)),
      findsOneWidget,
    );
    expect(
      find.text(firstLesson(CurriculumLevel.level1Foundations)),
      findsNothing,
    );
    expect(container.read(curriculumRequestProvider), isNull);
  });

  testWidgets('opening a level clears a typed search and scrolls to it', (
    tester,
  ) async {
    // Short, like a phone on its side, so the level starts off screen.
    useScreen(tester, const Size(780, 300));
    await pumpScreen(tester);
    await tester.enterText(find.byType(TextField), 'function');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    container
        .read(curriculumRequestProvider.notifier)
        .openLevel(CurriculumLevel.level6BrowserApis);
    await tester.pumpAndSettle();

    expect(
      find.text(CurriculumLevel.level6BrowserApis.title).hitTestable(),
      findsOneWidget,
    );
    expect(find.textContaining('matching lesson'), findsNothing);
  });

  testWidgets('a search request focuses the search field', (tester) async {
    useScreen(tester, phoneSize);
    await pumpScreen(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();

    container.read(curriculumRequestProvider.notifier).openSearch();
    await tester.pumpAndSettle();

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.focusNode.hasFocus, isTrue);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
  });
}
