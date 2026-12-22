import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/vendor_libraries.dart';

import 'support/node_runner.dart';

/// Libraries each lesson's snippets use, in the order a page loads them.
const _libraries = {
  'l8_using_libraries': ['lodash.js'],
  'l8_dates_dayjs': ['dayjs.js', 'dayjs-relative-time.js'],
  'l8_charts_chartjs': ['chart.js'],
  'l8_svg_d3': ['d3.js'],
  'l8_alpine_tradeoffs': ['alpine.esm.js'],
};

/// Snippets and exercises that need a page (a canvas, the DOM or Alpine).
/// They cannot run in Node; they were run in Firefox under the sandbox's
/// security policy, as PROGRESS.md records.
const _browserOnly = {
  'l8_charts_chartjs',
  'l8_alpine_tradeoffs',
  'l8_svg_d3: The data join adds and removes shapes',
  'l8_d3_ex3',
};

bool _inBrowser(String lessonId, [String? part]) =>
    _browserOnly.contains(lessonId) ||
    (part != null && _browserOnly.contains('$lessonId: $part'));

void main() {
  // Lines in the demo and in each worked example.
  const expectations = {
    'l8_using_libraries': (12, [11, 8]),
    'l8_dates_dayjs': (7, [7, 7]),
    'l8_charts_chartjs': (17, [14, 12]),
    'l8_svg_d3': (7, [7, 12]),
    'l8_alpine_tradeoffs': (16, [16, 19]),
  };

  test('Level 8 has five modules in order, one lesson each', () {
    expect(level8Modules.map((m) => m.id), [
      'l8_m1_using_libraries',
      'l8_m2_dates_dayjs',
      'l8_m3_charts_chartjs',
      'l8_m4_svg_d3',
      'l8_m5_alpine_tradeoffs',
    ]);
    final lessons = [for (final m in level8Modules) ...m.lessons];
    expect(lessons.map((l) => l.id), expectations.keys);
    expect(lessons.map((l) => l.orderIndex), [35, 36, 37, 38, 39]);
    expect(
      lessons.every((l) => l.level == CurriculumLevel.level8Frameworks),
      isTrue,
    );
    expect(modulesForLevel(CurriculumLevel.level8Frameworks), level8Modules);
    for (final lesson in lessons) {
      for (final id in lesson.prerequisiteLessonIds) {
        expect(lessonById(id)!.orderIndex, lessThan(lesson.orderIndex));
      }
    }
  });

  test('every library a lesson loads is bundled with the app', () {
    final bundled = {for (final l in vendorLibraries) l.file};
    final script = RegExp(r'vendor/([\w.-]+\.js)');
    for (final lesson in [for (final m in level8Modules) ...m.lessons]) {
      final pages = [
        lesson.experiment.starterHtml,
        lesson.experiment.starterJs,
        lesson.demoCode,
        for (final e in lesson.exercises) e.page.html,
      ];
      for (final page in pages) {
        for (final match in script.allMatches(page)) {
          expect(bundled, contains(match.group(1)), reason: lesson.id);
        }
      }
    }
  });

  for (final MapEntry(key: id, value: (demoLines, workedLines))
      in expectations.entries) {
    group(id, () {
      late Lesson lesson;
      setUpAll(() => lesson = lessonById(id)!);
      final libraries = _libraries[id]!;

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
        if (_inBrowser(id)) return markTestSkipped('checked in Firefox');
        final out = await nodeOutput(lesson.demoCode, libraries: libraries);
        if (out == null) return markTestSkipped('Node is not installed');
        expect(out, lesson.demoExpectedOutput);
      });

      test('each worked example prints what it says', () async {
        for (final example in lesson.workedExamples) {
          if (_inBrowser(id, example.title)) continue;
          final out = await nodeOutput(example.code, libraries: libraries);
          if (out == null) return markTestSkipped('Node is not installed');
          expect(out, example.expectedOutput, reason: example.title);
        }
      });

      test('the prediction answer is what really prints', () async {
        if (_inBrowser(id)) return markTestSkipped('checked in Firefox');
        final out = await nodeOutput(
          lesson.prediction.code,
          libraries: libraries,
        );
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
          if (_inBrowser(id) || _browserOnly.contains(e.id)) continue;
          final model = await harnessInNode(e, e.referenceSolution);
          if (model == null) return markTestSkipped('Node is not installed');
          expect(model, everyElement(isTrue), reason: '${e.id} model answer');
          final starter = await harnessInNode(e, e.starterCode);
          expect(starter, contains(false), reason: '${e.id} starter');
        }
      });
    });
  }
}
