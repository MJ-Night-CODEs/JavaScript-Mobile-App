import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../domain/js_loop_guard.dart';
import '../domain/virtual_file.dart';

/// Configuration for a single sandbox execution mounted on [LoopbackSandboxServer].
class MountedSandboxRun {
  MountedSandboxRun({
    required this.runId,
    required this.project,
    required this.loopGuardEnabled,
    required this.loopTimeoutMs,
    required this.allowExternalNetwork,
    required this.maxConsoleMessages,
  });

  final String runId;
  final VirtualProject project;
  final bool loopGuardEnabled;
  final int loopTimeoutMs;
  final bool allowExternalNetwork;
  final int maxConsoleMessages;
}

/// Localhost-only HTTP server (`127.0.0.1`) that serves virtual HTML/CSS/JS
/// files and real ES modules (`application/javascript`) with strict CSP headers.
class LoopbackSandboxServer {
  LoopbackSandboxServer({JsLoopGuard? loopGuard, this._vendorFile})
    : _loopGuard = loopGuard ?? const JsLoopGuard();

  final JsLoopGuard _loopGuard;

  /// Supplies bundled libraries served at `vendor/...` when the project has
  /// no file of its own there. They are sent as they are, without the loop
  /// guard, which is only for the learner's own code.
  final Future<String?> Function(String path)? _vendorFile;
  HttpServer? _server;
  String? _sessionToken;
  MountedSandboxRun? _activeRun;

  bool get isRunning => _server != null;
  int? get port => _server?.port;
  String? get sessionToken => _sessionToken;

  Future<void> start() async {
    if (_server != null) return;
    _sessionToken = _generateToken();
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen(_handleRequest, onError: (_) {});
  }

  Future<void> stop() async {
    _activeRun = null;
    final server = _server;
    _server = null;
    _sessionToken = null;
    await server?.close(force: true);
  }

  /// Registers [project] under a fresh [runId] and returns its launch URL and origin prefix.
  ({String launchUrl, String allowedOriginPrefix}) mountRun(
    MountedSandboxRun run,
  ) {
    final server = _server;
    final token = _sessionToken;
    if (server == null || token == null) {
      throw StateError(
        'LoopbackSandboxServer must be started before mounting a run.',
      );
    }
    _activeRun = run;
    final prefix = 'http://127.0.0.1:${server.port}/$token/${run.runId}/';
    return (
      launchUrl: '$prefix${run.project.entryHtmlPath}',
      allowedOriginPrefix: prefix,
    );
  }

  void unmountRun(String runId) {
    if (_activeRun?.runId == runId) {
      _activeRun = null;
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final response = request.response;
    try {
      if (request.method != 'GET' && request.method != 'HEAD') {
        response.statusCode = HttpStatus.methodNotAllowed;
        response.write('Method Not Allowed');
        await response.close();
        return;
      }

      final token = _sessionToken;
      final run = _activeRun;
      if (token == null || run == null) {
        response.statusCode = HttpStatus.serviceUnavailable;
        response.write('No active sandbox run.');
        await response.close();
        return;
      }

      final segments = request.uri.pathSegments;
      if (segments.length < 3 ||
          segments[0] != token ||
          segments[1] != run.runId) {
        response.statusCode = HttpStatus.forbidden;
        response.write('Forbidden: invalid sandbox token or runId.');
        await response.close();
        return;
      }

      final rawRelativePath = segments.sublist(2).join('/');
      if (rawRelativePath == '__jslab_runtime.js') {
        _writeSuccess(
          response,
          mimeType: 'application/javascript; charset=utf-8',
          body: _buildRuntimeScript(run),
          run: run,
        );
        await response.close();
        return;
      }

      final String normalizedPath;
      try {
        normalizedPath = VirtualProject.normalizeVirtualPath(rawRelativePath);
      } on VirtualPathException catch (e) {
        response.statusCode = HttpStatus.forbidden;
        response.write('Forbidden path: ${e.message}');
        await response.close();
        return;
      }

      if (normalizedPath == run.project.entryHtmlPath) {
        final html = _buildEntryHtml(run);
        _writeSuccess(
          response,
          mimeType: 'text/html; charset=utf-8',
          body: html,
          run: run,
        );
        await response.close();
        return;
      }

      final file = run.project.fileAt(normalizedPath);
      if (file == null && normalizedPath.startsWith('vendor/')) {
        final library = await _vendorFile?.call(normalizedPath);
        if (library != null) {
          _writeSuccess(
            response,
            mimeType: 'application/javascript; charset=utf-8',
            body: library,
            run: run,
          );
          await response.close();
          return;
        }
      }
      if (file == null) {
        response.statusCode = HttpStatus.notFound;
        response.headers.set('Content-Type', 'text/plain; charset=utf-8');
        response.headers.set('Cache-Control', 'no-store');
        response.write('Module or file not found: $normalizedPath');
        await response.close();
        return;
      }

      var body = file.content;
      if (file.type == VirtualFileType.javascript && run.loopGuardEnabled) {
        body = _loopGuard.instrument(body);
      }

      _writeSuccess(
        response,
        mimeType: file.type.mimeType,
        body: body,
        run: run,
      );
      await response.close();
    } catch (_) {
      try {
        response.statusCode = HttpStatus.internalServerError;
        await response.close();
      } catch (_) {}
    }
  }

  void _writeSuccess(
    HttpResponse response, {
    required String mimeType,
    required String body,
    required MountedSandboxRun run,
  }) {
    response.statusCode = HttpStatus.ok;
    response.headers.set('Content-Type', mimeType);
    response.headers.set('X-Content-Type-Options', 'nosniff');
    response.headers.set('Cache-Control', 'no-store');
    response.headers.set('Content-Security-Policy', _buildCsp(run));
    response.write(body);
  }

  String _buildCsp(MountedSandboxRun run) {
    final connectSrc = run.allowExternalNetwork ? "'self' https:" : "'self'";
    return [
      "default-src 'self'",
      "script-src 'self'",
      "style-src 'self' 'unsafe-inline'",
      "connect-src $connectSrc",
      "img-src 'self' data: blob:",
      "object-src 'none'",
      "base-uri 'none'",
      "form-action 'none'",
    ].join('; ');
  }

  String _buildEntryHtml(MountedSandboxRun run) {
    final project = run.project;
    final htmlFile = project.fileAt(project.entryHtmlPath);
    final rawHtml = htmlFile?.content ?? '<div id="app"></div>';
    const faviconTag = '<link rel="icon" href="data:,">';
    final runtimeTag = '<script src="./__jslab_runtime.js"></script>';

    final lower = rawHtml.toLowerCase();
    final isFullDoc = lower.contains('<html') || lower.contains('<!doctype');

    if (isFullDoc) {
      final headOpen = RegExp(r'<head[^>]*>', caseSensitive: false);
      final match = headOpen.firstMatch(rawHtml);
      if (match != null) {
        return rawHtml.replaceRange(
          match.end,
          match.end,
          '\n  $faviconTag\n  $runtimeTag',
        );
      }
      return '$faviconTag\n$runtimeTag\n$rawHtml';
    }

    final cssLinks = project.files.values
        .where((f) => f.type == VirtualFileType.css)
        .map(
          (f) =>
              '  <link rel="stylesheet" href="./${_escapeHtmlAttr(f.path)}">',
        )
        .join('\n');

    final entryJsFile = project.fileAt(project.entryJsPath);
    final scriptTag = entryJsFile == null
        ? ''
        : project.useEsModules
        ? '  <script type="module" src="./${_escapeHtmlAttr(entryJsFile.path)}"></script>'
        : '  <script src="./${_escapeHtmlAttr(entryJsFile.path)}"></script>';

    return '''<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  $faviconTag
  $runtimeTag
$cssLinks
</head>
<body>
$rawHtml
$scriptTag
</body>
</html>''';
  }

  String _buildRuntimeScript(MountedSandboxRun run) {
    final runIdJson = jsonEncode(run.runId);
    final maxConsole = run.maxConsoleMessages;
    final budgetMs = run.loopTimeoutMs;

    return '''
(function () {
  'use strict';
  const RUN_ID = $runIdJson;
  const MAX_CONSOLE = $maxConsole;
  const LOOP_BUDGET_MS = $budgetMs;
  const START_TIME = Date.now();
  let consoleCount = 0;
  let consoleTruncatedNotified = false;
  let loopIter = 0;
  let aborted = false;

  function emit(type, extra) {
    try {
      const payload = Object.assign({
        type: type,
        runId: RUN_ID,
        timestampMs: Date.now()
      }, extra || {});
      if (window.__jsLabBridge && typeof window.__jsLabBridge.postMessage === 'function') {
        window.__jsLabBridge.postMessage(JSON.stringify(payload));
      }
    } catch (_) {}
  }

  function safeFormat(value, depth, seen) {
    if (depth === undefined) depth = 0;
    if (seen === undefined) seen = new WeakSet();
    if (value === null) return 'null';
    if (value === undefined) return 'undefined';
    const t = typeof value;
    if (t === 'string') return value;
    if (t === 'number' || t === 'boolean' || t === 'bigint' || t === 'symbol') {
      return String(value);
    }
    if (t === 'function') {
      return '[Function: ' + (value.name || 'anonymous') + ']';
    }
    if (value instanceof Error) {
      return value.name + ': ' + value.message;
    }
    if (depth >= 3) return '[Object]';
    if (typeof value === 'object') {
      if (seen.has(value)) return '[Circular]';
      seen.add(value);
      if (Array.isArray(value)) {
        const items = value.slice(0, 25).map(function (v) {
          return safeFormat(v, depth + 1, seen);
        });
        if (value.length > 25) items.push('...(' + (value.length - 25) + ' more)');
        return '[' + items.join(', ') + ']';
      }
      const keys = Object.keys(value).slice(0, 25);
      const pairs = keys.map(function (k) {
        return k + ': ' + safeFormat(value[k], depth + 1, seen);
      });
      return '{ ' + pairs.join(', ') + ' }';
    }
    return String(value);
  }

  ['log', 'info', 'warn', 'error', 'debug'].forEach(function (level) {
    const orig = console[level] ? console[level].bind(console) : function () {};
    console[level] = function () {
      if (consoleCount >= MAX_CONSOLE) {
        if (!consoleTruncatedNotified) {
          consoleTruncatedNotified = true;
          emit('console', {
            level: 'warn',
            text: 'Console output limit (' + MAX_CONSOLE + ' entries) reached; further logs suppressed.'
          });
        }
        return;
      }
      consoleCount++;
      const args = Array.prototype.slice.call(arguments);
      const text = args.map(function (a) { return safeFormat(a); }).join(' ');
      emit('console', { level: level, text: text });
      orig.apply(console, arguments);
    };
  });

  window.addEventListener('error', function (event) {
    const err = event.error;
    emit('runtimeError', {
      errorName: err && err.name ? String(err.name) : 'Error',
      text: event.message || (err ? String(err.message) : 'Unknown error'),
      source: event.filename || '',
      line: typeof event.lineno === 'number' ? event.lineno : null,
      column: typeof event.colno === 'number' ? event.colno : null,
      stack: err && err.stack ? String(err.stack) : ''
    });
  });

  window.addEventListener('unhandledrejection', function (event) {
    const reason = event.reason;
    const isErr = reason instanceof Error;
    emit('unhandledRejection', {
      errorName: isErr ? reason.name : 'UnhandledPromiseRejection',
      text: isErr ? reason.message : safeFormat(reason),
      stack: isErr && reason.stack ? String(reason.stack) : ''
    });
  });

  window.__jsLabTick = function () {
    if (aborted || window.__jsLabAbortRequested) {
      aborted = true;
      throw new Error('SandboxExecutionAborted: Execution stopped.');
    }
    loopIter++;
    if ((loopIter & 511) === 0) {
      const elapsed = Date.now() - START_TIME;
      if (elapsed > LOOP_BUDGET_MS) {
        aborted = true;
        emit('loopAborted', {
          text: 'Execution stopped: loop exceeded ' + LOOP_BUDGET_MS + 'ms budget (' + loopIter + ' iterations).'
        });
        throw new Error('SandboxExecutionTimeout: loop exceeded ' + LOOP_BUDGET_MS + 'ms budget.');
      }
    }
  };

  window.__jsLabPing = function (seq) {
    emit('heartbeat', { payload: { seq: seq } });
    return seq;
  };

  window.__jsLabRequestAbort = function () {
    window.__jsLabAbortRequested = true;
    aborted = true;
  };

  emit('ready', {
    payload: {
      esModulesSupported: 'noModule' in HTMLScriptElement.prototype
    }
  });
})();
''';
  }

  String _escapeHtmlAttr(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('"', '&quot;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }

  String _generateToken() {
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
