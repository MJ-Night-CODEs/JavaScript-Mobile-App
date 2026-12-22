import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';

import 'support/node_runner.dart';

void main() {
  // Lines in the demo and in each worked example, file markers included.
  const expectations = {
    'l7_es_modules': (11, [11, 11]),
    'l7_module_graph': (14, [9, 13]),
    'l7_dynamic_import': (14, [11, 10]),
    'l7_commonjs_node': (12, [6, 5]),
  };

  test('Level 7 has four modules in order, one lesson each', () {
    expect(level7Modules.map((m) => m.id), [
      'l7_m1_es_modules',
      'l7_m2_module_graph',
      'l7_m3_dynamic_import',
      'l7_m4_commonjs_node',
    ]);
    final lessons = [for (final m in level7Modules) ...m.lessons];
    expect(lessons.map((l) => l.id), expectations.keys);
    expect(lessons.map((l) => l.orderIndex), [31, 32, 33, 34]);
    expect(
      lessons.every((l) => l.level == CurriculumLevel.level7Modules),
      isTrue,
    );
    expect(modulesForLevel(CurriculumLevel.level7Modules), level7Modules);
    // Every prerequisite is a real lesson that comes earlier.
    for (final lesson in lessons) {
      for (final id in lesson.prerequisiteLessonIds) {
        expect(lessonById(id)!.orderIndex, lessThan(lesson.orderIndex));
      }
    }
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
        final out = await nodeOutput(lesson.demoCode);
        if (out == null) return markTestSkipped('Node is not installed');
        expect(out, lesson.demoExpectedOutput);
      });

      test('each worked example prints what it says', () async {
        for (final example in lesson.workedExamples) {
          final out = await nodeOutput(example.code);
          if (out == null) return markTestSkipped('Node is not installed');
          expect(out, example.expectedOutput, reason: example.title);
        }
      });

      test('the prediction answer is what really prints', () async {
        final out = await nodeOutput(lesson.prediction.code);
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
          final model = await harnessInNode(e, e.referenceSolution);
          if (model == null) return markTestSkipped('Node is not installed');
          expect(model, everyElement(isTrue), reason: '${e.id} model answer');
          final starter = await harnessInNode(e, e.starterCode);
          expect(starter, contains(false), reason: '${e.id} starter');
        }
      });

      test('the experiment\'s own files are all there', () {
        final experiment = lesson.experiment;
        for (final file in RegExp(
          r"from '\./([\w-]+\.js)'|import\('\./([\w-]+\.js)'\)",
        ).allMatches(experiment.starterJs)) {
          final name = file.group(1) ?? file.group(2)!;
          // chart.js in Module 3 is missing on purpose.
          if (id == 'l7_dynamic_import' && name == 'chart.js') continue;
          expect(experiment.extraFiles, contains(name), reason: name);
        }
      });
    });
  }
}
