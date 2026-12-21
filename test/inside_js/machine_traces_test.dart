import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/inside_js/data/machine_traces.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';

/// Runs [code] in Node and returns what it logged, or null without Node.
Future<List<String>?> _runInNode(String code) async {
  try {
    final dir = await Directory.systemTemp.createTemp('trace');
    final file = File('${dir.path}/trace.js')..writeAsStringSync(code);
    final result = await Process.run('node', [file.path]);
    await dir.delete(recursive: true);
    if (result.exitCode != 0) {
      fail('Node failed:\n${result.stderr}');
    }
    final out = (result.stdout as String).trimRight();
    return out.isEmpty ? [] : out.split('\n');
  } on ProcessException {
    return null;
  }
}

void main() {
  test('ids are unique and every lesson exists', () {
    expect(
      machineTraces.map((t) => t.id).toSet(),
      hasLength(machineTraces.length),
    );
    expect(
      machineTraces.map((t) => t.lessonId).toSet(),
      hasLength(machineTraces.length),
    );
    for (final t in machineTraces) {
      expect(lessonById(t.lessonId), isNotNull, reason: t.id);
      expect(traceForLesson(t.lessonId), same(t));
    }
  });

  for (final trace in machineTraces) {
    group(trace.id, () {
      final lines = trace.code.split('\n').length;

      test('steps are complete and consistent', () {
        expect(trace.steps.length, greaterThanOrEqualTo(5));
        var logged = <String>[];
        for (final (i, step) in trace.steps.indexed) {
          final where = '${trace.id} step ${i + 1}';
          expect(step.note.trim(), isNotEmpty, reason: where);
          if (step.line != null) {
            expect(step.line, inInclusiveRange(1, lines), reason: where);
          }
          // Console output only ever grows.
          expect(step.console.take(logged.length), logged, reason: where);
          logged = step.console;
          // Every arrow points at something in memory at this step.
          final ids = {for (final o in step.heap) o.id};
          expect(ids, hasLength(step.heap.length), reason: '$where ids');
          for (final b in [
            for (final f in step.stack) ...f.bindings,
            for (final o in step.heap) ...o.props,
          ]) {
            if (b.reference != null) {
              expect(ids, contains(b.reference), reason: '$where ${b.name}');
            }
          }
          for (final n in [...step.dom, ...step.offPage]) {
            expect(n.depth, greaterThanOrEqualTo(0), reason: where);
          }
        }
      });

      if (trace.runsInNode) {
        test('its output matches real JavaScript', () async {
          final out = await _runInNode(trace.code);
          if (out == null) {
            markTestSkipped('Node is not installed');
            return;
          }
          expect(out, trace.steps.last.console);
        });
      }
    });
  }
}
