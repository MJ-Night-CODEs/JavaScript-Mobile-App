import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/application/sandbox_watchdog_controller.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/android_sandbox_bridge.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/sandbox_capabilities.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/virtual_file.dart';

class FakeSandboxWebViewGateway implements SandboxWebViewGateway {
  FakeSandboxWebViewGateway({
    this.capabilities = const SandboxCapabilities.simulated(),
    this.terminateResult = true,
  });

  final SandboxCapabilities capabilities;
  final bool terminateResult;
  final Map<int, StreamController<SandboxNativeEvent>> streams = {};
  final List<String> loadedUrls = [];
  int terminateCalls = 0;
  int stopCalls = 0;
  int detachCalls = 0;
  bool respondToPing = true;

  @override
  Future<SandboxCapabilities> getCapabilities() async => capabilities;

  @override
  Stream<SandboxNativeEvent> attachView(int viewId) {
    streams[viewId] = StreamController<SandboxNativeEvent>.broadcast();
    return streams[viewId]!.stream;
  }

  @override
  Future<void> loadSandboxUrl({
    required int viewId,
    required String url,
    required String allowedOriginPrefix,
    required bool allowExternalNetwork,
  }) async {
    loadedUrls.add(url);
    streams[viewId]?.add(SandboxPageStartedEvent(url));
  }

  @override
  Future<String?> evaluateScript({
    required int viewId,
    required String script,
  }) async {
    if (!respondToPing && script.contains('__jsLabPing')) {
      throw TimeoutException('JS thread frozen');
    }
    return '1';
  }

  @override
  Future<void> stopLoading(int viewId) async {
    stopCalls++;
  }

  @override
  Future<void> resetToBlank(int viewId) async {}

  @override
  Future<bool> terminateRenderer(int viewId) async {
    terminateCalls++;
    return terminateResult;
  }

  @override
  Future<void> clearSandboxData(int viewId) async {}

  @override
  void detachView(int viewId) {
    detachCalls++;
    streams.remove(viewId)?.close();
  }

  void emitBridgeMessage(int viewId, Map<String, Object?> payload) {
    streams[viewId]?.add(SandboxBridgeMessageEvent(jsonEncode(payload)));
  }

  void emitRendererGone(int viewId, {bool didCrash = false}) {
    streams[viewId]?.add(
      SandboxRendererGoneEvent(didCrash: didCrash, rendererPriorityAtExit: 0),
    );
  }
}

void main() {
  test('runtime errors name the error type once', () {
    expect(
      SandboxWatchdogController.describeRuntimeError(
        'ReferenceError',
        'Uncaught ReferenceError: x is not defined',
      ),
      'ReferenceError: x is not defined',
    );
    expect(
      SandboxWatchdogController.describeRuntimeError('TypeError', 'boom'),
      'TypeError: boom',
    );
    expect(
      SandboxWatchdogController.describeRuntimeError(null, null),
      'Error: Unknown error',
    );
  });

  VirtualProject sampleProject() => VirtualProject(
    id: 'test_proj',
    name: 'Sample',
    files: const [
      VirtualFile(
        path: 'index.html',
        content: '<div id="app"></div>',
        type: VirtualFileType.html,
      ),
      VirtualFile(
        path: 'main.js',
        content: 'console.log("hi");',
        type: VirtualFileType.javascript,
      ),
    ],
  );

  group('SandboxWatchdogController', () {
    test(
      'detects older API fallback vs modern OS renderer termination',
      () async {
        final oldGateway = FakeSandboxWebViewGateway(
          capabilities: const SandboxCapabilities.simulated(
            sdkInt: 24,
            release: '7.0',
            supportsOnRenderProcessGone: false,
            supportsMultiProcess: false,
            supportsRendererTerminate: false,
          ),
        );
        final container = ProviderContainer(
          overrides: [sandboxGatewayProvider.overrideWithValue(oldGateway)],
        );
        addTearDown(container.dispose);

        await container.read(sandboxWatchdogProvider.notifier).initialize();
        final state = container.read(sandboxWatchdogProvider);
        expect(state.capabilities?.requiresLoopGuardFallback, isTrue);
        expect(state.effectiveLoopGuardEnabled, isTrue);
      },
    );

    test('Stop / Recover terminates hung renderer and increments sandboxGeneration', () async {
      final gateway = FakeSandboxWebViewGateway(terminateResult: true);
      final container = ProviderContainer(
        overrides: [sandboxGatewayProvider.overrideWithValue(gateway)],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(sandboxWatchdogProvider.notifier);
      await ctrl.initialize();
      ctrl.onPlatformViewCreated(1);

      gateway.respondToPing = false;
      await ctrl.runProject(sampleProject());
      expect(
        container.read(sandboxWatchdogProvider).status,
        SandboxRunStatus.running,
      );

      await ctrl.stopExecution();

      final recovered = container.read(sandboxWatchdogProvider);
      expect(gateway.stopCalls, 1);
      expect(gateway.terminateCalls, 1);
      expect(gateway.detachCalls, 1);
      expect(recovered.sandboxGeneration, 1);
      expect(recovered.recoveryCount, 1);
      expect(recovered.activeViewId, isNull);

      // Simulate new WebView mounting with viewId = 2 and running cleanly.
      gateway.respondToPing = true;
      ctrl.onPlatformViewCreated(2);
      await ctrl.runProject(sampleProject());
      gateway.emitBridgeMessage(2, {
        'type': 'console',
        'runId': container.read(sandboxWatchdogProvider).activeRunId,
        'level': 'log',
        'text': 'Recovered run succeeded',
      });
      await Future<void>.delayed(Duration.zero);

      final afterSecondRun = container.read(sandboxWatchdogProvider);
      expect(
        afterSecondRun.logs.any((l) => l.message == 'Recovered run succeeded'),
        isTrue,
      );
    });

    test('recovers cleanly when Android emits onRenderProcessGone', () async {
      final gateway = FakeSandboxWebViewGateway();
      final container = ProviderContainer(
        overrides: [sandboxGatewayProvider.overrideWithValue(gateway)],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(sandboxWatchdogProvider.notifier);
      await ctrl.initialize();
      ctrl.onPlatformViewCreated(10);
      await ctrl.runProject(sampleProject());

      gateway.emitRendererGone(10, didCrash: true);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(sandboxWatchdogProvider);
      expect(state.sandboxGeneration, 1);
      expect(state.recoveryCount, 1);
      expect(
        state.logs.any((l) => l.message.contains('without losing your code')),
        isTrue,
      );
    });
  });
}
