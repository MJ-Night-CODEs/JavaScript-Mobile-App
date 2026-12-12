import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/application/sandbox_watchdog_controller.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/android_sandbox_bridge.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/sandbox_capabilities.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/presentation/prototype_lab_screen.dart';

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
  testWidgets(
    'PrototypeLabScreen renders controls, presets, and sandbox status',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sandboxGatewayProvider.overrideWithValue(_TestGateway())],
          child: const MaterialApp(home: PrototypeLabScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Phase 1: Sandbox & Module Prototype'), findsOneWidget);
      expect(find.text('Run'), findsOneWidget);
      expect(find.text('Stop / Recover'), findsOneWidget);
      expect(find.text('ES Modules + DOM'), findsOneWidget);
      expect(find.text('while (true) {}'), findsOneWidget);
      expect(find.text('Network Firewall'), findsOneWidget);
      expect(find.textContaining('WebView 130.0.0.0'), findsAtLeastNWidgets(1));
    },
  );
}
