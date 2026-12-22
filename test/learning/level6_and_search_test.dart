import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/lesson_search.dart';

void main() {
  group('Level 6 Browser APIs', () {
    // id, expected demo line notes, expected worked-example line notes.
    const expectations = {
      'l6_storage_cookies': (12, [14, 13]),
      'l6_time_urls_navigation': (11, [7, 6, 5]),
      'l6_observers_scheduling': (11, [10, 9]),
      'l6_capabilities_permissions': (15, [15, 10]),
    };

    test('has four modules in order with one complete lesson each', () {
      expect(level6Modules.map((m) => m.id), [
        'l6_m1_storage_cookies',
        'l6_m2_time_urls_navigation',
        'l6_m3_observers_scheduling',
        'l6_m4_capabilities_permissions',
      ]);
      final lessons = [for (final m in level6Modules) ...m.lessons];
      expect(lessons.map((l) => l.id), expectations.keys);
      expect(lessons.map((l) => l.orderIndex), [27, 28, 29, 30]);
      expect(
        lessons.every((l) => l.level == CurriculumLevel.level6BrowserApis),
        isTrue,
      );
    });

    for (final entry in expectations.entries) {
      test('${entry.key} is fully enriched and annotated line by line', () {
        final lesson = lessonById(entry.key)!;
        final (demoNotes, workedNotes) = entry.value;
        expect(lesson.analogy, isNotEmpty);
        expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(12));
        expect(lesson.mentalModel.steps, hasLength(4));
        expect(lesson.demoCode.split('\n'), hasLength(demoNotes));
        expect(lesson.demoLineNotes, hasLength(demoNotes));
        expect(lesson.workedExamples, hasLength(workedNotes.length));
        for (final (i, example) in lesson.workedExamples.indexed) {
          expect(example.code.split('\n'), hasLength(workedNotes[i]));
          expect(example.lineNotes, hasLength(workedNotes[i]));
        }
        expect(lesson.prediction.options, hasLength(4));
        expect(lesson.experiment.thingsToTry.length, greaterThanOrEqualTo(4));
        expect(lesson.exercises.length, greaterThanOrEqualTo(2));
        expect(lesson.exercises.every((e) => e.hints.length >= 2), isTrue);
        for (final exercise in lesson.exercises.where(
          (e) => e.type.isCodeBehavioral,
        )) {
          expect(exercise.behavioralTests, hasLength(2));
          expect(exercise.referenceSolution, isNotEmpty);
        }
        final comparison = lesson.legacyComparison!;
        expect(comparison.bookChapter, startsWith('Chapter'));
        expect(comparison.whatChanged.length, greaterThanOrEqualTo(4));
      });
    }

    test('the worker experiment ships its worker as a same-origin file', () {
      final lesson = lessonById('l6_capabilities_permissions')!;
      expect(lesson.experiment.extraFiles.keys, ['worker.js']);
      expect(lesson.experiment.starterJs, contains("new Worker('worker.js')"));
    });
  });

  test('catalog order is contiguous, unique and lookups are consistent', () {
    final lessons = availableLessons;
    expect(lessons.map((l) => l.id).toSet(), hasLength(lessons.length));
    expect(lessons.map((l) => l.orderIndex), [
      for (var i = 1; i <= lessons.length; i++) i,
    ]);
    for (final lesson in lessons) {
      expect(identical(lessonById(lesson.id), lesson), isTrue);
    }
    expect(lessonById('missing'), isNull);
  });

  test('Then vs now appears on the book-linked lessons', () {
    final withComparison = availableLessons
        .where((l) => l.legacyComparison != null)
        .map((l) => l.id)
        .toList();
    expect(withComparison, [
      'l1_what_is_js',
      'l3_timers_callbacks',
      'l4_creating_updating_page',
      'l5_event_basics',
      'l6_storage_cookies',
      'l6_time_urls_navigation',
      'l6_observers_scheduling',
      'l6_capabilities_permissions',
      'l7_es_modules',
      'l7_module_graph',
      'l7_dynamic_import',
      'l7_commonjs_node',
      'l8_using_libraries',
      'l8_dates_dayjs',
      'l8_charts_chartjs',
      'l8_svg_d3',
      'l8_alpine_tradeoffs',
      'l9_debugging_errors',
      'l9_tests_assertions',
      'l9_performance_memory',
      'l9_web_security',
    ]);
  });

  group('LessonSearchIndex', () {
    final index = LessonSearchIndex(availableLessons);

    test('matches titles, key terms and code words case-insensitively', () {
      expect(
        index.search('COOKIE').map((l) => l.id),
        contains('l6_storage_cookies'),
      );
      expect(
        index.search('IntersectionObserver').single.id,
        'l6_observers_scheduling',
      );
    });

    test('requires every query word and ranks title matches first', () {
      final results = index.search('storage cookies');
      expect(results.first.id, 'l6_storage_cookies');
      expect(index.search('cookies zzzz'), isEmpty);
      expect(index.search('   '), isEmpty);
    });

    test('finds a lesson by its book chapter', () {
      expect(
        index.search('chapter 8').map((l) => l.id),
        contains('l6_storage_cookies'),
      );
    });
  });
}
