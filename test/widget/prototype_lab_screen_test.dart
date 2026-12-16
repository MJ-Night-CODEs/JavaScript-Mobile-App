import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/application/sandbox_watchdog_controller.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/android_sandbox_bridge.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/sandbox_capabilities.dart';
import 'package:js_first_principles_dom_lab/features/programs/data/program_library.dart';
import 'package:js_first_principles_dom_lab/features/programs/domain/program_workspace.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/application/compiler_launch.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/data/playground_store.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/domain/playground_templates.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/domain/playground_workspace.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/presentation/prototype_lab_screen.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';

class _TestGateway implements SandboxWebViewGateway {
  @override
  Stream<SandboxNativeEvent> attachView(int viewId) => const Stream.empty();

  @override
  Future<void> clearSandboxData(int viewId) async {}

  @override
  void detachView(int viewId) {}

  @override
  Future<String?> evaluateScript({
    required int viewId,
    required String script,
  }) async => null;

  @override
  Future<SandboxCapabilities> getCapabilities() async =>
      const SandboxCapabilities.simulated();

  @override
  Future<void> loadSandboxUrl({
    required int viewId,
    required String url,
    required String allowedOriginPrefix,
    required bool allowExternalNetwork,
  }) async {}

  @override
  Future<void> resetToBlank(int viewId) async {}

  @override
  Future<void> stopLoading(int viewId) async {}

  @override
  Future<bool> terminateRenderer(int viewId) async => true;
}

void main() {
  Future<MemoryPlaygroundStore> pumpCompiler(
    WidgetTester tester, {
    PlaygroundWorkspace? saved,
  }) async {
    final store = MemoryPlaygroundStore()..saved = saved;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sandboxGatewayProvider.overrideWithValue(_TestGateway()),
          playgroundStoreProvider.overrideWithValue(store),
          settingsRepositoryProvider.overrideWithValue(
            InMemorySettingsRepository(),
          ),
        ],
        child: const MaterialApp(home: PrototypeLabScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('JS Compiler shows the editor, file tabs and output tabs', (
    tester,
  ) async {
    await pumpCompiler(tester);

    expect(find.text('JS Compiler'), findsOneWidget);
    expect(find.text('Hello, JavaScript'), findsOneWidget);
    expect(find.text('Run'), findsOneWidget);
    expect(find.text('Code'), findsOneWidget);
    expect(find.text('Console'), findsOneWidget);
    expect(find.text('Preview'), findsOneWidget);
    for (final file in ['main.js', 'index.html', 'styles.css']) {
      expect(find.text(file), findsOneWidget);
    }
    expect(find.text('{ }'), findsOneWidget);
  });

  testWidgets('saved code is restored instead of the default example', (
    tester,
  ) async {
    final saved = PlaygroundWorkspace.fromTemplate(
      playgroundTemplateById('dom_counter'),
    );
    await pumpCompiler(tester, saved: saved);
    expect(find.text('DOM counter (ES modules)'), findsOneWidget);
    expect(find.text('state.js'), findsOneWidget);
    expect(find.text('dom.js'), findsOneWidget);
  });

  testWidgets('examples can be opened from the project picker', (tester) async {
    final store = await pumpCompiler(tester);
    await tester.tap(find.text('Hello, JavaScript'));
    await tester.pumpAndSettle();
    expect(find.text('Start from an example'), findsOneWidget);
    await tester.tap(find.text('Event loop order'));
    await tester.pumpAndSettle();
    expect(find.text('Event loop order'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(store.saved?.templateId, 'event_loop');
  });

  testWidgets('console explains that commands need a run first', (
    tester,
  ) async {
    await pumpCompiler(tester);
    await tester.tap(find.text('Console'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'document.title');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('document.title'), findsOneWidget);
    expect(find.textContaining('Run your code first'), findsOneWidget);
  });

  testWidgets('a program sent from the library opens, saves, and can be '
      'undone', (tester) async {
    final store = await pumpCompiler(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PrototypeLabScreen)),
    );
    container
        .read(compilerLaunchProvider.notifier)
        .open(workspaceForProgram(programById('fizzbuzz')!), run: false);
    await tester.pumpAndSettle();

    expect(find.text('FizzBuzz'), findsOneWidget);
    expect(find.text('Opened "FizzBuzz"'), findsOneWidget);
    expect(container.read(compilerLaunchProvider), isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(store.saved?.displayTitle, 'FizzBuzz');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, JavaScript'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(store.saved?.templateId, isNot('program_fizzbuzz'));
  });

  testWidgets('a program opened before the compiler exists is picked up', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        sandboxGatewayProvider.overrideWithValue(_TestGateway()),
        playgroundStoreProvider.overrideWithValue(MemoryPlaygroundStore()),
        settingsRepositoryProvider.overrideWithValue(
          InMemorySettingsRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    container
        .read(compilerLaunchProvider.notifier)
        .open(workspaceForProgram(programById('todo_list')!), run: false);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PrototypeLabScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('To-do list'), findsOneWidget);
    expect(container.read(compilerLaunchProvider), isNull);
    // The Undo message must go away on its own (snackbars with an action
    // persist by default and used to follow the learner across screens).
    expect(find.text('Opened "To-do list"'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Opened "To-do list"'), findsNothing);
  });
}
