import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/android_sandbox_bridge.dart';
import '../data/loopback_sandbox_server.dart';
import '../data/vendor_library_loader.dart';
import '../domain/sandbox_capabilities.dart';
import '../domain/sandbox_message.dart';
import '../domain/virtual_file.dart';

enum SandboxRunStatus {
  idle,
  starting,
  running,
  completed,
  stopped,
  recovering,
  error,
}

enum SandboxLogSeverity {
  info,
  log,
  warn,
  error,
  system,

  /// A command the learner typed into the console input.
  input,
}

@immutable
class SandboxLogEntry {
  const SandboxLogEntry({
    required this.severity,
    required this.message,
    required this.timestamp,
    this.source,
    this.line,
    this.stack,
  });

  final SandboxLogSeverity severity;
  final String message;
  final DateTime timestamp;
  final String? source;
  final int? line;
  final String? stack;
}

@immutable
class SandboxState {
  const SandboxState({
    this.status = SandboxRunStatus.idle,
    this.sandboxGeneration = 0,
    this.activeViewId,
    this.activeRunId,
    this.capabilities,
    this.logs = const [],
    this.statusMessage = 'Sandbox ready.',
    this.recoveryCount = 0,
    this.esModulesDetected,
    this.loopGuardOverride,
    this.timeoutMs = 3000,
    this.maxConsoleMessages = 200,
    this.allowExternalNetwork = false,
    this.lastProject,
    this.runStartedAt,
    this.lastRunMs,
  });

  final SandboxRunStatus status;
  final int sandboxGeneration;
  final int? activeViewId;
  final String? activeRunId;
  final SandboxCapabilities? capabilities;
  final List<SandboxLogEntry> logs;
  final String statusMessage;
  final int recoveryCount;
  final bool? esModulesDetected;
  final bool? loopGuardOverride;
  final int timeoutMs;
  final int maxConsoleMessages;
  final bool allowExternalNetwork;

  /// The most recent project sent to the sandbox, from the compiler or a lesson.
  final VirtualProject? lastProject;

  /// When the current or most recent run started.
  final DateTime? runStartedAt;

  /// Milliseconds from run start until the page finished loading, or until
  /// the run was stopped.
  final int? lastRunMs;

  bool get effectiveLoopGuardEnabled {
    if (loopGuardOverride != null) return loopGuardOverride!;
    return capabilities?.requiresLoopGuardFallback ?? true;
  }

  SandboxState copyWith({
    SandboxRunStatus? status,
    int? sandboxGeneration,
    int? activeViewId,
    bool clearActiveViewId = false,
    String? activeRunId,
    bool clearActiveRunId = false,
    SandboxCapabilities? capabilities,
    List<SandboxLogEntry>? logs,
    String? statusMessage,
    int? recoveryCount,
    bool? esModulesDetected,
    bool? loopGuardOverride,
    bool clearLoopGuardOverride = false,
    int? timeoutMs,
    int? maxConsoleMessages,
    bool? allowExternalNetwork,
    VirtualProject? lastProject,
    DateTime? runStartedAt,
    int? lastRunMs,
    bool clearLastRunMs = false,
  }) {
    return SandboxState(
      status: status ?? this.status,
      sandboxGeneration: sandboxGeneration ?? this.sandboxGeneration,
      activeViewId: clearActiveViewId
          ? null
          : (activeViewId ?? this.activeViewId),
      activeRunId: clearActiveRunId ? null : (activeRunId ?? this.activeRunId),
      capabilities: capabilities ?? this.capabilities,
      logs: logs ?? this.logs,
      statusMessage: statusMessage ?? this.statusMessage,
      recoveryCount: recoveryCount ?? this.recoveryCount,
      esModulesDetected: esModulesDetected ?? this.esModulesDetected,
      loopGuardOverride: clearLoopGuardOverride
          ? null
          : (loopGuardOverride ?? this.loopGuardOverride),
      timeoutMs: timeoutMs ?? this.timeoutMs,
      maxConsoleMessages: maxConsoleMessages ?? this.maxConsoleMessages,
      allowExternalNetwork: allowExternalNetwork ?? this.allowExternalNetwork,
      lastProject: lastProject ?? this.lastProject,
      runStartedAt: runStartedAt ?? this.runStartedAt,
      lastRunMs: clearLastRunMs ? null : (lastRunMs ?? this.lastRunMs),
    );
  }
}

final sandboxGatewayProvider = Provider<SandboxWebViewGateway>((ref) {
  return AndroidSandboxWebViewGateway();
});

final loopbackServerProvider = Provider<LoopbackSandboxServer>((ref) {
  final libraries = VendorLibraryLoader();
  final server = LoopbackSandboxServer(vendorFile: libraries.load);
  ref.onDispose(() {
    unawaited(server.stop());
  });
  return server;
});

final sandboxWatchdogProvider =
    NotifierProvider<SandboxWatchdogController, SandboxState>(
      SandboxWatchdogController.new,
    );

/// Coordinates sandbox execution, external watchdog heartbeat monitoring,
/// infinite-loop termination, and disposable WebView recreation.
class SandboxWatchdogController extends Notifier<SandboxState> {
  final SandboxMessageValidator _validator = const SandboxMessageValidator();

  StreamSubscription<SandboxNativeEvent>? _eventSub;
  Timer? _watchdogTimer;
  Completer<void>? _viewReadyCompleter;
  SandboxWebViewGateway? _cachedGateway;
  int? _cachedActiveViewId;
  int _runSequence = 0;
  int _heartbeatSequence = 0;
  DateTime? _runStartedAt;
  DateTime? _lastHeartbeatAckAt;
  bool _pendingRecoveryRun = false;
  String? _activeProjectName;

  @override
  SandboxState build() {
    _cachedGateway = ref.read(sandboxGatewayProvider);
    ref.onDispose(_cleanupResources);
    return const SandboxState();
  }

  SandboxWebViewGateway get _gateway => ref.read(sandboxGatewayProvider);
  LoopbackSandboxServer get _server => ref.read(loopbackServerProvider);

  Future<void> initialize() async {
    final caps = await _gateway.getCapabilities();
    await _server.start();
    state = state.copyWith(
      capabilities: caps,
      statusMessage: caps.webViewAvailable
          ? 'WebView ${caps.webViewVersionName} (API ${caps.sdkInt}) ready.'
          : 'Android WebView not available on this device.',
    );
  }

  void onPlatformViewCreated(int viewId) {
    _eventSub?.cancel();
    _cachedActiveViewId = viewId;
    _eventSub = _gateway.attachView(viewId).listen(_handleNativeEvent);
    state = state.copyWith(activeViewId: viewId);
    if (_viewReadyCompleter != null && !_viewReadyCompleter!.isCompleted) {
      _viewReadyCompleter!.complete();
    }
    if (_pendingRecoveryRun) {
      _pendingRecoveryRun = false;
      state = state.copyWith(
        status: SandboxRunStatus.stopped,
        statusMessage:
            'Fresh sandbox WebView recreated (#${state.recoveryCount}). Ready for next run.',
      );
    }
  }

  /// Waits for the lazily mounted sandbox WebView to attach.
  ///
  /// The WebView is created on first need instead of at app launch, so a run
  /// requested right after mounting may arrive a moment before the native view
  /// reports itself. Returns whether a view is attached when the wait ends.
  Future<bool> waitUntilAttached({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    if (state.activeViewId != null) return true;
    // Counted steps rather than wall-clock time, so fake test clocks can
    // drive it too.
    const step = Duration(milliseconds: 100);
    for (var i = 0; i < timeout.inMilliseconds ~/ step.inMilliseconds; i++) {
      await Future<void>.delayed(step);
      if (!ref.mounted) return false;
      if (state.activeViewId != null) return true;
    }
    return state.activeViewId != null;
  }

  void setLoopGuardOverride(bool? enabled) {
    state = enabled == null
        ? state.copyWith(clearLoopGuardOverride: true)
        : state.copyWith(loopGuardOverride: enabled);
  }

  void setTimeoutMs(int timeoutMs) {
    final clamped = timeoutMs.clamp(1000, 15000);
    state = state.copyWith(timeoutMs: clamped);
  }

  void setMaxConsoleMessages(int limit) {
    final clamped = limit.clamp(50, 500);
    state = state.copyWith(maxConsoleMessages: clamped);
  }

  /// Adds an explanatory note from the app (not from the page) to the console.
  void appendNote(String message) =>
      _appendLog(SandboxLogSeverity.system, message);

  void clearLogs() {
    state = state.copyWith(logs: const []);
  }

  /// Executes [project] inside the isolated sandbox with external watchdog protection.
  Future<bool> runProject(
    VirtualProject project, {
    bool clearConsoleBeforeRun = true,
  }) async {
    if (state.capabilities == null) {
      await initialize();
    }
    if (!(_server.isRunning)) {
      await _server.start();
    }

    final viewId = state.activeViewId;
    if (viewId == null) {
      _appendLog(
        SandboxLogSeverity.error,
        'Sandbox WebView is not attached yet. Wait for initialization and try again.',
      );
      state = state.copyWith(
        status: SandboxRunStatus.error,
        statusMessage: 'WebView not attached.',
      );
      return false;
    }

    _cancelWatchdog();
    final runId = 'run_${++_runSequence}';
    _activeProjectName = project.name;
    _runStartedAt = DateTime.now();
    _lastHeartbeatAckAt = DateTime.now();

    state = state.copyWith(
      status: SandboxRunStatus.starting,
      activeRunId: runId,
      lastProject: project,
      runStartedAt: _runStartedAt,
      clearLastRunMs: true,
      logs: clearConsoleBeforeRun ? const [] : state.logs,
      statusMessage:
          'Running "${project.name}" (loop guard: ${state.effectiveLoopGuardEnabled ? "ON" : "OFF"})...',
    );

    final mounted = _server.mountRun(
      MountedSandboxRun(
        runId: runId,
        project: project,
        loopGuardEnabled: state.effectiveLoopGuardEnabled,
        loopTimeoutMs: state.timeoutMs,
        allowExternalNetwork: state.allowExternalNetwork,
        maxConsoleMessages: state.maxConsoleMessages,
      ),
    );

    _startWatchdog(runId: runId, viewId: viewId);

    try {
      await _gateway.loadSandboxUrl(
        viewId: viewId,
        url: mounted.launchUrl,
        allowedOriginPrefix: mounted.allowedOriginPrefix,
        allowExternalNetwork: state.allowExternalNetwork,
      );
    } catch (error) {
      _cancelWatchdog();
      _server.unmountRun(runId);
      state = state.copyWith(
        status: SandboxRunStatus.error,
        clearActiveRunId: true,
        statusMessage: 'Could not load "${project.name}": $error',
      );
      rethrow;
    }
    return true;
  }

  /// Immediately stops a running or frozen execution and recreates the disposable sandbox.
  Future<void> stopExecution({
    String reason = 'Execution stopped by learner.',
  }) async {
    _cancelWatchdog();
    final runId = state.activeRunId;
    final viewId = state.activeViewId;

    if (runId != null) {
      _server.unmountRun(runId);
    }
    _recordRunDuration();

    if (viewId == null) {
      _appendLog(SandboxLogSeverity.system, reason);
      state = state.copyWith(
        status: SandboxRunStatus.stopped,
        clearActiveRunId: true,
        statusMessage: reason,
      );
      return;
    }

    state = state.copyWith(
      status: SandboxRunStatus.recovering,
      clearActiveRunId: true,
      statusMessage: 'Stopping sandbox & disposing renderer...',
    );

    // Try cooperative JS abort + stopLoading first.
    try {
      await _gateway.stopLoading(viewId);
      await _gateway
          .evaluateScript(
            viewId: viewId,
            script:
                'if (window.__jsLabRequestAbort) window.__jsLabRequestAbort();',
          )
          .timeout(const Duration(milliseconds: 250));
    } catch (_) {
      // Expected if the JS thread is frozen inside `while (true) {}`.
    }

    // Attempt OS-level renderer termination (Android API 29+).
    var terminatedOsRenderer = false;
    try {
      terminatedOsRenderer = await _gateway.terminateRenderer(viewId);
    } catch (_) {}

    await _disposeAndRecreateWebView(
      viewId: viewId,
      detail: terminatedOsRenderer
          ? '$reason OS renderer process terminated and fresh sandbox created.'
          : '$reason Disposable WebView destroyed and recreated.',
    );
  }

  Future<void> clearSandboxStorage() async {
    final viewId = state.activeViewId;
    if (viewId != null) {
      await _gateway.clearSandboxData(viewId);
    }
    _appendLog(
      SandboxLogSeverity.system,
      'Cleared sandbox localStorage, cookies, and WebView cache.',
    );
  }

  void _startWatchdog({required String runId, required int viewId}) {
    const checkInterval = Duration(milliseconds: 400);
    _watchdogTimer = Timer.periodic(checkInterval, (timer) async {
      if (state.activeRunId != runId) {
        timer.cancel();
        return;
      }

      final now = DateTime.now();
      final elapsedMs = _runStartedAt == null
          ? 0
          : now.difference(_runStartedAt!).inMilliseconds;
      final sinceAckMs = _lastHeartbeatAckAt == null
          ? 0
          : now.difference(_lastHeartbeatAckAt!).inMilliseconds;

      // Trigger external recovery if hard wall-clock timeout exceeded while still running.
      if (elapsedMs > state.timeoutMs + 800 && sinceAckMs > 1200) {
        timer.cancel();
        await stopExecution(
          reason:
              'Watchdog detected unresponsive JavaScript (${elapsedMs}ms elapsed without heartbeat).',
        );
        return;
      }

      final seq = ++_heartbeatSequence;
      try {
        await _gateway
            .evaluateScript(
              viewId: viewId,
              script: 'window.__jsLabPing ? window.__jsLabPing($seq) : null;',
            )
            .timeout(const Duration(milliseconds: 350));
      } catch (_) {
        // Missed ping; checked against sinceAckMs on next tick.
      }
    });
  }

  Future<void> _disposeAndRecreateWebView({
    required int viewId,
    required String detail,
  }) async {
    _gateway.detachView(viewId);
    _cachedActiveViewId = null;
    _pendingRecoveryRun = true;
    _viewReadyCompleter = Completer<void>();

    state = state.copyWith(
      status: SandboxRunStatus.recovering,
      clearActiveViewId: true,
      clearActiveRunId: true,
      sandboxGeneration: state.sandboxGeneration + 1,
      recoveryCount: state.recoveryCount + 1,
      statusMessage: detail,
    );

    _appendLog(SandboxLogSeverity.system, detail);
  }

  void _handleNativeEvent(SandboxNativeEvent event) {
    switch (event) {
      case SandboxPageStartedEvent():
        if (state.activeRunId != null) {
          state = state.copyWith(status: SandboxRunStatus.running);
        }

      case SandboxPageFinishedEvent():
        if (state.activeRunId != null &&
            state.status == SandboxRunStatus.running) {
          _lastHeartbeatAckAt = DateTime.now();
          // Keep watchdog running briefly for async/timer loops, or mark page loaded.
          _recordRunDuration();
          state = state.copyWith(
            status: SandboxRunStatus.completed,
            statusMessage:
                '"${_activeProjectName ?? 'Sandbox project'}" completed cleanly.',
          );
          _cancelWatchdog();
        }

      case SandboxBridgeMessageEvent(:final rawJson):
        final activeRunId = state.activeRunId;
        if (activeRunId == null) return;
        try {
          final msg = _validator.parseAndValidate(
            rawJson,
            expectedRunId: activeRunId,
          );
          _handleValidatedMessage(msg);
        } on SandboxMessageValidationException catch (e) {
          _appendLog(
            SandboxLogSeverity.warn,
            'Ignored invalid bridge message: ${e.reason}',
          );
        }

      case SandboxBridgeRejectedEvent(:final reason):
        _appendLog(SandboxLogSeverity.warn, 'Bridge message rejected: $reason');

      case SandboxNativeConsoleEvent(
        :final level,
        :final message,
        :final sourceId,
        :final lineNumber,
      ):
        // Avoid duplicating console.log already forwarded via __jsLabBridge unless native-only (e.g. module/CORS).
        if (level == 'ERROR' && message.contains('module') ||
            message.contains('Failed to fetch') ||
            message.contains('SyntaxError') ||
            message.contains('Content Security Policy')) {
          _appendLog(
            SandboxLogSeverity.error,
            message,
            source: sourceId,
            line: lineNumber,
          );
        }

      case SandboxNetworkBlockedEvent(:final url, :final reason):
        _appendLog(
          SandboxLogSeverity.warn,
          'Blocked request to "$url": $reason',
        );

      case SandboxRendererUnresponsiveEvent():
        _appendLog(
          SandboxLogSeverity.warn,
          'Android WebView reported unresponsive renderer.',
        );
        if (state.activeRunId != null) {
          unawaited(
            stopExecution(
              reason: 'Android reported WebView renderer unresponsive.',
            ),
          );
        }

      case SandboxRendererResponsiveEvent():
        _appendLog(SandboxLogSeverity.info, 'WebView renderer responsive.');

      case SandboxRendererGoneEvent(:final didCrash):
        _cancelWatchdog();
        final viewId = state.activeViewId;
        final msg = didCrash
            ? 'WebView renderer crashed; recreating clean sandbox without losing your code.'
            : 'WebView renderer terminated cleanly; recreating fresh sandbox.';
        if (viewId != null) {
          unawaited(_disposeAndRecreateWebView(viewId: viewId, detail: msg));
        }

      case SandboxPageErrorEvent(:final description, :final errorCode):
        _cancelWatchdog();
        _appendLog(
          SandboxLogSeverity.error,
          'WebView error ($errorCode): $description',
        );
        state = state.copyWith(
          status: SandboxRunStatus.error,
          statusMessage: description,
        );
    }
  }

  void _handleValidatedMessage(SandboxBridgeMessage msg) {
    switch (msg.type) {
      case SandboxMessageType.ready:
        _lastHeartbeatAckAt = DateTime.now();
        final esSupported = msg.payload?['esModulesSupported'] as bool?;
        if (esSupported != null) {
          state = state.copyWith(esModulesDetected: esSupported);
        }

      case SandboxMessageType.heartbeat:
        _lastHeartbeatAckAt = DateTime.now();

      case SandboxMessageType.console:
        final sev = switch (msg.level) {
          'warn' => SandboxLogSeverity.warn,
          'error' => SandboxLogSeverity.error,
          'info' => SandboxLogSeverity.info,
          _ => SandboxLogSeverity.log,
        };
        _appendLog(sev, msg.text ?? '');

      case SandboxMessageType.runtimeError:
        _appendLog(
          SandboxLogSeverity.error,
          describeRuntimeError(msg.errorName, msg.text),
          source: msg.source,
          line: msg.line,
          stack: msg.stack,
        );

      case SandboxMessageType.unhandledRejection:
        _appendLog(
          SandboxLogSeverity.error,
          'Unhandled Promise Rejection (${msg.errorName ?? "Error"}): ${msg.text ?? ""}',
          stack: msg.stack,
        );

      case SandboxMessageType.loopAborted:
        _cancelWatchdog();
        _recordRunDuration();
        _appendLog(
          SandboxLogSeverity.warn,
          msg.text ?? 'Execution stopped due to loop timeout.',
        );
        state = state.copyWith(
          status: SandboxRunStatus.stopped,
          statusMessage: 'Infinite loop stopped safely by Loop Guard.',
        );

      case SandboxMessageType.domResult:
      case SandboxMessageType.eventLog:
        _appendLog(SandboxLogSeverity.info, msg.text ?? '');
    }
  }

  void _appendLog(
    SandboxLogSeverity severity,
    String message, {
    String? source,
    int? line,
    String? stack,
  }) {
    if (state.logs.length >= state.maxConsoleMessages + 10) {
      return;
    }
    final next = [
      ...state.logs,
      SandboxLogEntry(
        severity: severity,
        message: message,
        timestamp: DateTime.now(),
        source: source,
        line: line,
        stack: stack,
      ),
    ];
    state = state.copyWith(logs: next);
  }

  /// Builds a console message such as `ReferenceError: x is not defined`.
  ///
  /// Browsers already prefix `ErrorEvent.message` with `Uncaught Name:`, so
  /// that prefix is removed before the name is added once.
  @visibleForTesting
  static String describeRuntimeError(String? errorName, String? text) {
    final name = errorName ?? 'Error';
    var body = (text ?? 'Unknown error').trim();
    if (body.startsWith('Uncaught ')) body = body.substring(9);
    if (body.startsWith('$name:')) return body;
    return '$name: $body';
  }

  void _recordRunDuration() {
    final started = _runStartedAt;
    if (started == null || state.lastRunMs != null) return;
    state = state.copyWith(
      lastRunMs: DateTime.now().difference(started).inMilliseconds,
    );
  }

  /// Runs [source] typed into the console against the live page of the
  /// current run, like a browser DevTools console.
  ///
  /// The page's CSP forbids `eval`, so the command is injected through the
  /// WebView itself. It is first tried as an expression, whose value is
  /// logged, and then as statements. Variables declared in a command stay
  /// local to it; assign to `window.name = ...` to keep a value. The watchdog
  /// runs while the command executes, so `while (true) {}` is recovered the
  /// same way as in a normal run.
  Future<void> evaluateInPage(String source) async {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return;
    _appendLog(SandboxLogSeverity.input, trimmed);
    final viewId = state.activeViewId;
    final runId = state.activeRunId;
    if (viewId == null || runId == null) {
      _appendLog(
        SandboxLogSeverity.warn,
        'Run your code first, then type commands here to inspect the live page.',
      );
      return;
    }
    const report =
        "catch (e) { console.error((e && e.name ? e.name : 'Error') + ': ' + (e && e.message !== undefined ? e.message : String(e))); }";
    final asExpression =
        '(function () { try { var __jsLabValue = (\n$trimmed\n); console.log(__jsLabValue); } $report })(); "ok";';
    final asStatements =
        '(function () { try {\n$trimmed\n; } $report })(); "ok";';

    _runStartedAt = DateTime.now();
    _lastHeartbeatAckAt = DateTime.now();
    _startWatchdog(runId: runId, viewId: viewId);
    try {
      final wait = Duration(milliseconds: state.timeoutMs + 3000);
      final first = await _gateway
          .evaluateScript(viewId: viewId, script: asExpression)
          .timeout(wait);
      if (!_looksOk(first) && state.activeRunId == runId) {
        final second = await _gateway
            .evaluateScript(viewId: viewId, script: asStatements)
            .timeout(wait);
        if (!_looksOk(second)) {
          _appendLog(
            SandboxLogSeverity.error,
            'SyntaxError: this command could not be parsed.',
          );
        }
      }
    } catch (_) {
      // Timed out or the view was recycled by the watchdog.
    } finally {
      if (state.activeRunId == runId) _cancelWatchdog();
    }
  }

  static bool _looksOk(String? result) =>
      result != null && result.contains('ok');

  void _cancelWatchdog() {
    _watchdogTimer?.cancel();
    _watchdogTimer = null;
  }

  void _cleanupResources() {
    _cancelWatchdog();
    _eventSub?.cancel();
    final viewId = _cachedActiveViewId;
    if (viewId != null) {
      _cachedGateway?.detachView(viewId);
      _cachedActiveViewId = null;
    }
  }
}
