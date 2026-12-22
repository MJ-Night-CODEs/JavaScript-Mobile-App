import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/learning/application/exercise_evaluator.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';

/// Runs [code] in Node; null when Node is not installed.
Future<String?> _node(String code) async {
  try {
    final dir = await Directory.systemTemp.createTemp('l9');
    final file = File('${dir.path}/run.js')..writeAsStringSync(code);
    final result = await Process.run('node', [file.path]);
    await dir.delete(recursive: true);
    expect(result.exitCode, 0, reason: '${result.stderr}');
    return (result.stdout as String).trimRight();
  } on ProcessException {
    return null;
  }
}

Future<List<bool>?> _harness(String code, LessonExercise e) async {
  final out = await _node(
    SandboxBehavioralCodeRunner.buildBehavioralHarnessScript(
      learnerCode: code,
      tests: e.behavioralTests,
    ),
  );
  if (out == null) return null;
  final line = out
      .split('\n')
      .firstWhere((l) => l.startsWith('__JSLAB_ASSESSMENT__:'));
  final results = jsonDecode(line.substring('__JSLAB_ASSESSMENT__:'.length));
  return [for (final r in results as List) (r as Map)['passed'] as bool];
}

void main() {
  const expectations = {
    'l9_debugging_errors': (12, [10, 8]),
    'l9_tests_assertions': (13, [11, 9]),
    'l9_performance_memory': (14, [10, 14]),
    'l9_web_security': (15, [11, 8]),
  };

  test('Level 9 has four modules in order, one lesson each', () {
    expect(level9Modules.map((m) => m.id), [
      'l9_m1_debugging_errors',
      'l9_m2_tests_assertions',
      'l9_m3_performance_memory',
      'l9_m4_web_security',
    ]);
    final lessons = [for (final m in level9Modules) ...m.lessons];
    expect(lessons.map((l) => l.id), expectations.keys);
    expect(lessons.map((l) => l.orderIndex), [40, 41, 42, 43]);
    expect(
      lessons.every((l) => l.level == CurriculumLevel.level9Advanced),
      isTrue,
    );
    expect(modulesForLevel(CurriculumLevel.level9Advanced), level9Modules);
  });

  for (final MapEntry(key: id, value: (demoLines, workedLines))
      in expectations.entries) {
    group(id, () {
      late Lesson lesson;
      setUpAll(() => lesson = lessonById(id)!);

      test('is fully enriched and annotated line by line', () {
        expect(lesson.analogy, isNotEmpty);
        expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(12));
        expect(lesson.keyTerms.length, greaterThanOrEqualTo(4));
        expect(lesson.commonMisunderstandings.length, greaterThanOrEqualTo(5));
        expect(lesson.mentalModel.steps, hasLength(4));
        expect(lesson.demoCode.split('\n'), hasLength(demoLines));
        expect(lesson.demoLineNotes, hasLength(demoLines));
        expect(lesson.workedExamples, hasLength(workedLines.length));
        for (final (i, example) in lesson.workedExamples.indexed) {
          expect(example.code.split('\n'), hasLength(workedLines[i]));
          expect(example.lineNotes, hasLength(workedLines[i]));
        }
        expect(lesson.prediction.options, hasLength(4));
        expect(lesson.experiment.thingsToTry.length, greaterThanOrEqualTo(4));
        expect(lesson.exercises.length, greaterThanOrEqualTo(3));
        for (final e in lesson.exercises) {
          expect(e.hints.length, greaterThanOrEqualTo(2), reason: e.id);
          expect(e.explanation, isNotEmpty, reason: e.id);
          if (e.type == AssessmentType.multipleChoice) {
            expect(e.options, hasLength(4), reason: e.id);
            expect(e.wrongOptionFeedback, hasLength(3), reason: e.id);
          }
          if (e.type.isCodeBehavioral) {
            expect(e.behavioralTests.length, greaterThanOrEqualTo(2));
            expect(e.referenceSolution, isNotEmpty);
          }
        }
        final comparison = lesson.legacyComparison!;
        expect(comparison.bookChapter, startsWith('Chapter'));
        expect(comparison.whatChanged.length, greaterThanOrEqualTo(4));
      });

      test('the demo prints what the lesson says', () async {
        final out = await _node(lesson.demoCode);
        if (out == null) return markTestSkipped('Node is not installed');
        expect(out, lesson.demoExpectedOutput);
      });

      test('each worked example prints what it says', () async {
        for (final example in lesson.workedExamples) {
          final out = await _node(example.code);
          if (out == null) return markTestSkipped('Node is not installed');
          expect(out, example.expectedOutput, reason: example.title);
        }
      });

      test('the prediction answer is what really prints', () async {
        final out = await _node(lesson.prediction.code);
        if (out == null) return markTestSkipped('Node is not installed');
        expect(
          out.replaceAll('\n', ' then '),
          lesson.prediction.options[lesson.prediction.correctIndex],
        );
      });

      test('model answers pass every check; starters do not', () async {
        for (final e in lesson.exercises.where(
          (e) => e.type.isCodeBehavioral,
        )) {
          final model = await _harness(e.referenceSolution, e);
          if (model == null) return markTestSkipped('Node is not installed');
          expect(model, everyElement(isTrue), reason: '${e.id} model answer');
          final starter = await _harness(e.starterCode, e);
          expect(starter, contains(false), reason: '${e.id} starter');
        }
      });
    });
  }
}
