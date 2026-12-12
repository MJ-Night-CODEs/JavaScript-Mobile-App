import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Allowed message types crossing the narrow sandbox-to-Flutter bridge.
enum SandboxMessageType {
  ready,
  heartbeat,
  console,
  runtimeError,
  unhandledRejection,
  loopAborted,
  domResult,
  eventLog;

  static SandboxMessageType? fromWire(String? raw) => switch (raw) {
    'ready' => SandboxMessageType.ready,
    'heartbeat' => SandboxMessageType.heartbeat,
    'console' => SandboxMessageType.console,
    'runtimeError' => SandboxMessageType.runtimeError,
    'unhandledRejection' => SandboxMessageType.unhandledRejection,
    'loopAborted' => SandboxMessageType.loopAborted,
    'domResult' => SandboxMessageType.domResult,
    'eventLog' => SandboxMessageType.eventLog,
    _ => null,
  };
}

/// Validated, bounded message received from the isolated WebView sandbox.
@immutable
class SandboxBridgeMessage {
  const SandboxBridgeMessage({
    required this.type,
    required this.runId,
    required this.timestampMs,
    this.level,
    this.text,
    this.source,
    this.line,
    this.column,
    this.stack,
    this.errorName,
    this.payload,
  });

  final SandboxMessageType type;
  final String runId;
  final int timestampMs;
  final String? level;
  final String? text;
  final String? source;
  final int? line;
  final int? column;
  final String? stack;
  final String? errorName;
  final Map<String, Object?>? payload;
}

class SandboxMessageValidationException implements Exception {
  const SandboxMessageValidationException(this.reason);
  final String reason;

  @override
  String toString() => 'SandboxMessageValidationException: $reason';
}

/// Strictly validates untrusted JSON strings emitted from the sandbox WebView.
class SandboxMessageValidator {
  const SandboxMessageValidator({
    this.maxRawBytes = 65536,
    this.maxTextLength = 8192,
  });

  final int maxRawBytes;
  final int maxTextLength;

  SandboxBridgeMessage parseAndValidate(
    String rawJson, {
    required String expectedRunId,
  }) {
    if (rawJson.length > maxRawBytes) {
      throw SandboxMessageValidationException(
        'Bridge payload exceeded $maxRawBytes bytes.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } catch (_) {
      throw const SandboxMessageValidationException('Invalid JSON payload.');
    }

    if (decoded is! Map<String, Object?>) {
      throw const SandboxMessageValidationException(
        'Payload must be a JSON object.',
      );
    }

    final type = SandboxMessageType.fromWire(decoded['type'] as String?);
    if (type == null) {
      throw SandboxMessageValidationException(
        'Unsupported bridge message type: ${decoded['type']}.',
      );
    }

    final runId = decoded['runId'];
    if (runId is! String || runId.isEmpty || runId != expectedRunId) {
      throw const SandboxMessageValidationException(
        'Message runId does not match the active sandbox run.',
      );
    }

    final ts = decoded['timestampMs'];
    final timestampMs = ts is int ? ts : DateTime.now().millisecondsSinceEpoch;

    String? boundText(Object? value) {
      if (value == null) return null;
      final str = value.toString();
      if (str.length <= maxTextLength) return str;
      return '${str.substring(0, maxTextLength)}… [truncated ${str.length - maxTextLength} chars]';
    }

    final rawPayload = decoded['payload'];
    final Map<String, Object?>? payloadMap = rawPayload is Map<String, Object?>
        ? rawPayload
        : null;

    return SandboxBridgeMessage(
      type: type,
      runId: runId,
      timestampMs: timestampMs,
      level: boundText(decoded['level']),
      text: boundText(decoded['text']),
      source: boundText(decoded['source']),
      line: decoded['line'] is int ? decoded['line'] as int : null,
      column: decoded['column'] is int ? decoded['column'] as int : null,
      stack: boundText(decoded['stack']),
      errorName: boundText(decoded['errorName']),
      payload: payloadMap,
    );
  }
}
