import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/learning/application/experiment_project.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';

/// Code that only works in an ES module: static import/export or await
/// outside any function (at the start of a line), or import.meta anywhere.
final _moduleOnly = RegExp(
  r'^(import\s|import\{|export\s|await\s)|\bimport\.meta\b',
  multiLine: true,
);

bool _needsModules(ExperimentPrompt e) => [
  e.starterJs,
  ...e.extraFiles.entries
      .where((f) => f.key.endsWith('.js'))
      .map((f) => f.value),
].any(_moduleOnly.hasMatch);

void main() {
  test(
    'experiments that use import, export or top-level await run as modules',
    () {
      for (final lesson in availableLessons) {
        expect(
          lesson.experiment.useModules,
          _needsModules(lesson.experiment),
          reason: lesson.id,
        );
      }
    },
  );

  test('the sandbox project follows the experiment', () {
    final modules = lessonById('l7_es_modules')!;
    final classic = lessonById('l1_what_is_js')!;
    final project = experimentProject(modules);
    expect(project.useEsModules, isTrue);
    expect(experimentProject(classic).useEsModules, isFalse);
    expect(project.id, 'lesson_l7_es_modules');
    expect(project.files.keys, [
      'index.html',
      'styles.css',
      'main.js',
      ...modules.experiment.extraFiles.keys,
    ]);
    expect(project.files['main.js']!.content, modules.experiment.starterJs);
  });
}
