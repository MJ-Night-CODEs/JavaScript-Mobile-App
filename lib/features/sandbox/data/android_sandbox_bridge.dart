import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/sandbox_capabilities.dart';

/// Native events emitted by [SandboxWebViewPlatformView] on Android.
sealed class SandboxNativeEvent {
  const SandboxNativeEvent();
}

class SandboxPageStartedEvent extends SandboxNativeEvent {
  const SandboxPageStartedEvent(this.url);
  final String url;
}

class SandboxPageFinishedEvent extends SandboxNativeEvent {
  const SandboxPageFinishedEvent(this.url);
  final String url;
}

class SandboxBridgeMessageEvent extends SandboxNativeEvent {
  const SandboxBridgeMessageEvent(this.rawJson);
  final String rawJson;
}

class SandboxBridgeRejectedEvent extends SandboxNativeEvent {
  const SandboxBridgeRejectedEvent(this.reason);
  final String reason;
}

class SandboxNativeConsoleEvent extends SandboxNativeEvent {
  const SandboxNativeConsoleEvent({
    required this.level,
    required this.message,
    this.sourceId,
    this.lineNumber,
  });

  final String level;
  final String message;
  final String? sourceId;
  final int? lineNumber;
}

class SandboxNetworkBlockedEvent extends SandboxNativeEvent {
  const SandboxNetworkBlockedEvent({required this.url, required this.reason});

  final String url;
  final String reason;
}

class SandboxRendererUnresponsiveEvent extends SandboxNativeEvent {
  const SandboxRendererUnresponsiveEvent();
}

class SandboxRendererResponsiveEvent extends SandboxNativeEvent {
  const SandboxRendererResponsiveEvent();
}

class SandboxRendererGoneEvent extends SandboxNativeEvent {
  const SandboxRendererGoneEvent({
    required this.didCrash,
    required this.rendererPriorityAtExit,
  });

  final bool didCrash;
  final int rendererPriorityAtExit;
}

class SandboxPageErrorEvent extends SandboxNativeEvent {
  const SandboxPageErrorEvent({
    required this.url,
    required this.description,
    required this.errorCode,
  });

  final String url;
  final String description;
  final int errorCode;
}

/// Abstract gateway to the underlying WebView platform instance for testability.
abstract interface class SandboxWebViewGateway {
  Future<SandboxCapabilities> getCapabilities();
  Stream<SandboxNativeEvent> attachView(int viewId);
  Future<void> loadSandboxUrl({
    required int viewId,
    required String url,
    required String allowedOriginPrefix,
    required bool allowExternalNetwork,
  });
  Future<String?> evaluateScript({required int viewId, required String script});
  Future<void> stopLoading(int viewId);
  Future<void> resetToBlank(int viewId);
  Future<bool> terminateRenderer(int viewId);
  Future<void> clearSandboxData(int viewId);
  void detachView(int viewId);
}

/// Production Android MethodChannel + EventChannel gateway to `SandboxWebViewPlatformView`.
class AndroidSandboxWebViewGateway implements SandboxWebViewGateway {
  static const _capabilityChannel = MethodChannel(
    'com.jslab.firstprinciples/sandbox_capabilities',
  );

  final Map<int, MethodChannel> _methodChannels = {};
  final Map<int, StreamController<SandboxNativeEvent>> _controllers = {};
  final Map<int, StreamSubscription<dynamic>> _subscriptions = {};

  @override
  Future<SandboxCapabilities> getCapabilities() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const SandboxCapabilities.simulated();
    }
    final raw = await _capabilityChannel.invokeMapMethod<Object?, Object?>(
      'getCapabilities',
    );
    if (raw == null) {
      return const SandboxCapabilities.simulated(webViewAvailable: false);
    }
    return SandboxCapabilities.fromMap(raw);
  }

  @override
  Stream<SandboxNativeEvent> attachView(int viewId) {
    detachView(viewId);
    _methodChannels[viewId] = MethodChannel(
      'com.jslab.firstprinciples/sandbox_webview_$viewId',
    );
    final eventChannel = EventChannel(
      'com.jslab.firstprinciples/sandbox_webview_events_$viewId',
    );

    final controller = StreamController<SandboxNativeEvent>.broadcast();
    _controllers[viewId] = controller;
    _subscriptions[viewId] = eventChannel.receiveBroadcastStream().listen(
      (dynamic raw) {
        final parsed = _parseEvent(raw);
        if (parsed != null && !controller.isClosed) {
          controller.add(parsed);
        }
      },
      onError: (Object error) {
        if (!controller.isClosed) {
          controller.add(
            SandboxPageErrorEvent(
              url: '',
              description: error.toString(),
              errorCode: -1,
            ),
          );
        }
      },
    );
    return controller.stream;
  }

  @override
  Future<void> loadSandboxUrl({
    required int viewId,
    required String url,
    required String allowedOriginPrefix,
    required bool allowExternalNetwork,
  }) async {
    final channel = _methodChannels[viewId];
    if (channel == null) {
      throw StateError('Sandbox WebView $viewId is no longer attached.');
    }
    await channel.invokeMethod<void>('loadSandboxUrl', {
      'url': url,
      'allowedOriginPrefix': allowedOriginPrefix,
      'allowExternalNetwork': allowExternalNetwork,
    });
  }

  @override
  Future<String?> evaluateScript({
    required int viewId,
    required String script,
  }) async {
    final channel = _methodChannels[viewId];
    if (channel == null) return null;
    return channel.invokeMethod<String>('evaluateScript', {'script': script});
  }

  @override
  Future<void> stopLoading(int viewId) async {
    await _methodChannels[viewId]?.invokeMethod<void>('stopLoading');
  }

  @override
  Future<void> resetToBlank(int viewId) async {
    await _methodChannels[viewId]?.invokeMethod<void>('resetToBlank');
  }

  @override
  Future<bool> terminateRenderer(int viewId) async {
    final res = await _methodChannels[viewId]?.invokeMethod<bool>(
      'terminateRenderer',
    );
    return res ?? false;
  }

  @override
  Future<void> clearSandboxData(int viewId) async {
    await _methodChannels[viewId]?.invokeMethod<void>('clearSandboxData');
  }

  @override
  void detachView(int viewId) {
    _subscriptions.remove(viewId)?.cancel();
    _controllers.remove(viewId)?.close();
    _methodChannels.remove(viewId);
  }

  SandboxNativeEvent? _parseEvent(dynamic raw) {
    if (raw is! Map) return null;
    final type = raw['type'] as String?;
    return switch (type) {
      'pageStarted' => SandboxPageStartedEvent((raw['url'] as String?) ?? ''),
      'pageFinished' => SandboxPageFinishedEvent((raw['url'] as String?) ?? ''),
      'bridgeMessage' => SandboxBridgeMessageEvent(
        (raw['rawJson'] as String?) ?? '',
      ),
      'bridgeRejected' => SandboxBridgeRejectedEvent(
        (raw['reason'] as String?) ?? 'Rejected',
      ),
      'consoleMessage' => SandboxNativeConsoleEvent(
        level: (raw['level'] as String?) ?? 'LOG',
        message: (raw['message'] as String?) ?? '',
        sourceId: raw['sourceId'] as String?,
        lineNumber: raw['lineNumber'] as int?,
      ),
      'networkBlocked' => SandboxNetworkBlockedEvent(
        url: (raw['url'] as String?) ?? '',
        reason: (raw['reason'] as String?) ?? 'Blocked by offline sandbox',
      ),
      'rendererUnresponsive' => const SandboxRendererUnresponsiveEvent(),
      'rendererResponsive' => const SandboxRendererResponsiveEvent(),
      'rendererGone' => SandboxRendererGoneEvent(
        didCrash: (raw['didCrash'] as bool?) ?? false,
        rendererPriorityAtExit: (raw['rendererPriorityAtExit'] as int?) ?? -1,
      ),
      'pageError' => SandboxPageErrorEvent(
        url: (raw['url'] as String?) ?? '',
        description: (raw['description'] as String?) ?? 'Load error',
        errorCode: (raw['errorCode'] as int?) ?? -1,
      ),
      _ => null,
    };
  }
}
