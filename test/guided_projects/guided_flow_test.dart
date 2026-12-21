import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/application/guided_checks.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/application/guided_progress.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/data/guided_project_library.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/domain/guided_project.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/domain/guided_workspace.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/presentation/guided_project_screen.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/presentation/guided_projects_screen.dart';
import 'package:js_first_principles_dom_lab/features/learning/application/exercise_evaluator.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass_sidebar_panel.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/data/playground_store.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/domain/playground_workspace.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/shell_test_app.dart';

/// Answers checks without a WebView: everything passes unless [failWith]
/// is set, and remembers what it was asked to check.
class _FakeChecks implements GuidedCheckRunner {
  List<BehavioralTestCaseResult>? failWith;
  final checked = <PlaygroundWorkspace>[];

  @override
  Future<List<BehavioralTestCaseResult>> check(
    GuidedProject project,
    ProjectStep step,
    PlaygroundWorkspace workspace,
  ) async {
    checked.add(workspace);
    return failWith ??
        [
          for (final c in step.checks)
            BehavioralTestCaseResult(
              description: c.description,
              passed: true,
              detail: 'Passed',
            ),
        ];
  }
}

void main() {
  setUpAll(loadRoboto);

  late _FakeChecks checks;
  late MemoryGuidedProgressStore progress;
  late MemoryPlaygroundStore compilerStore;

  Future<void> pumpApp(WidgetTester tester, {double textScale = 1}) async {
    SharedPreferences.setMockInitialValues({});
    checks = _FakeChecks();
    progress = MemoryGuidedProgressStore();
    compilerStore = MemoryPlaygroundStore();
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
        textScale: textScale,
        extraOverrides: [
          guidedCheckRunnerProvider.overrideWithValue(checks),
          guidedProgressStoreProvider.overrideWithValue(progress),
          playgroundStoreProvider.overrideWithValue(compilerStore),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  // The compiler's run and the "Opened" message use timers.
  Future<void> letCompilerTimersFinish(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 7));

  Future<void> openProjects(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final row = find.descendant(
      of: find.byType(GlassSidebarPanel),
      matching: find.text('Projects'),
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }

  testWidgets('build a step: open it, check it, and move on', (tester) async {
    useScreen(tester, const Size(412, 2400));
    await pumpApp(tester);
    await openProjects(tester);
    expect(find.byType(GuidedProjectsScreen), findsOneWidget);
    for (final project in guidedProjects) {
      expect(find.text(project.title), findsOneWidget);
    }
    expect(find.text('Not started · 5 steps'), findsNWidgets(3));

    await tester.tap(find.text('Race to 20'));
    await tester.pumpAndSettle();
    expect(find.byType(GuidedProjectScreen), findsOneWidget);
    // Only the next step gets the main (filled) button.
    expect(find.widgetWithText(FilledButton, 'Start step 1'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Start step 2'), findsOneWidget);

    await tester.tap(find.text('Start step 1'));
    await tester.pumpAndSettle();
    final bar = find.byKey(const ValueKey('guided-step-bar'));
    expect(bar, findsOneWidget);
    expect(find.text('Race to 20 · Step 1 of 5'), findsWidgets);
    expect(find.text('Roll a die'), findsOneWidget);

    await tester.tap(find.text('Check my work'));
    await tester.pumpAndSettle();
    final race = guidedProjectById('race_to_20')!;
    expect(checks.checked.single.files['main.js'], race.starterJs);
    expect(checks.checked.single.files['index.html'], race.html);
    expect(find.text('Step 1 done'), findsOneWidget);
    expect(progress.saved['race_to_20'], {0});

    await tester.tap(find.text('Next: Take turns'));
    await tester.pumpAndSettle();
    expect(find.text('Race to 20 · Step 2 of 5'), findsWidgets);
    expect(find.text('Take turns'), findsOneWidget);

    await openProjects(tester);
    expect(find.text('1 of 5 steps done'), findsOneWidget);
    await letCompilerTimersFinish(tester);
  });

  testWidgets('a failed check says what did not pass, with help', (
    tester,
  ) async {
    useScreen(tester, const Size(412, 2400));
    await pumpApp(tester);
    final project = guidedProjectById('flashcards')!;
    compilerStore.saved = workspaceForStep(project, 1);
    await openProjects(tester);
    await tester.tap(find.text('Flashcards'));
    await tester.pumpAndSettle();
    // The learner's own code for this project is offered first.
    expect(find.byKey(const ValueKey('your-work')), findsOneWidget);
    expect(
      find.text('Step 2 is open in the JS Compiler with your changes.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Continue in the JS Compiler'));
    await tester.pumpAndSettle();
    expect(find.text('Flip the card'), findsOneWidget);

    checks.failWith = const [
      BehavioralTestCaseResult(
        description: 'Show answer reveals the answer',
        passed: false,
        detail: 'Assertion returned false',
      ),
      BehavioralTestCaseResult(
        description: 'Code Execution',
        passed: false,
        detail: "ReferenceError: flip is not defined",
      ),
    ];
    await tester.tap(find.text('Check my work'));
    await tester.pumpAndSettle();
    expect(find.text('Not yet: 0 of 2 checks passed'), findsOneWidget);
    expect(find.text('ReferenceError: flip is not defined'), findsOneWidget);
    expect(find.text('Assertion returned false'), findsNothing);
    expect(progress.saved['flashcards'], isNull);

    await tester.tap(find.text('Instructions and hints'));
    await tester.pumpAndSettle();
    expect(find.text('What to do'), findsOneWidget);
    expect(find.text(project.steps[1].hints.first), findsNothing);
    await tester.tap(find.text('Show a hint'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('operator turns true into false'),
      findsOneWidget,
    );
    await letCompilerTimersFinish(tester);
  });

  testWidgets('Reset in the compiler goes back to the start of the step', (
    tester,
  ) async {
    useScreen(tester, const Size(412, 2400));
    await pumpApp(tester);
    final project = guidedProjectById('little_bookshop')!;
    compilerStore.saved = workspaceForStep(
      project,
      2,
    ).withContent('main.js', '// my own attempt');
    await openProjects(tester);
    await tester.tap(find.text('The Little Bookshop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue in the JS Compiler'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset example'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check my work'));
    await tester.pumpAndSettle();
    expect(checks.checked.last.files['main.js'], project.jsBefore(2));
    expect(checks.checked.last.templateId, 'guided:little_bookshop:2');
    await letCompilerTimersFinish(tester);
  });

  testWidgets('project screens fit a small phone at twice the text size', (
    tester,
  ) async {
    useScreen(tester, const Size(360, 3000));
    await pumpApp(tester, textScale: 2);
    await openProjects(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('The Little Bookshop'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Start step 1'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('guided-step-bar')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await letCompilerTimersFinish(tester);
  });
}
