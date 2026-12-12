import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/sandbox_message.dart';

void main() {
  const validator = SandboxMessageValidator(
    maxRawBytes: 512,
    maxTextLength: 40,
  );

  group('SandboxMessageValidator', () {
    test('accepts valid message matching active runId', () {
      final raw = jsonEncode({
        'type': 'console',
        'runId': 'run_1',
        'timestampMs': 1000,
        'level': 'log',
        'text': 'Hello DOM',
      });
      final msg = validator.parseAndValidate(raw, expectedRunId: 'run_1');
      expect(msg.type, SandboxMessageType.console);
      expect(msg.level, 'log');
      expect(msg.text, 'Hello DOM');
    });

    test(
      'rejects stale runId, unknown type, invalid JSON, and oversized payloads',
      () {
        expect(
          () => validator.parseAndValidate('not json', expectedRunId: 'run_1'),
          throwsA(isA<SandboxMessageValidationException>()),
        );
        expect(
          () => validator.parseAndValidate(
            jsonEncode({'type': 'openNativeFile', 'runId': 'run_1'}),
            expectedRunId: 'run_1',
          ),
          throwsA(isA<SandboxMessageValidationException>()),
        );
        expect(
          () => validator.parseAndValidate(
            jsonEncode({
              'type': 'console',
              'runId': 'run_old',
              'text': 'stale',
            }),
            expectedRunId: 'run_1',
          ),
          throwsA(isA<SandboxMessageValidationException>()),
        );
        expect(
          () => validator.parseAndValidate('x' * 600, expectedRunId: 'run_1'),
          throwsA(isA<SandboxMessageValidationException>()),
        );
      },
    );

    test('truncates long console messages safely', () {
      final raw = jsonEncode({
        'type': 'console',
        'runId': 'run_1',
        'text': 'A' * 80,
      });
      final msg = validator.parseAndValidate(raw, expectedRunId: 'run_1');
      expect(msg.text, contains('truncated 40 chars'));
    });
  });
}
