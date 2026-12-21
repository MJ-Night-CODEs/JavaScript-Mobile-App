import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/backup/domain/app_backup.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/application/guided_progress.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/data/guided_project_library.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/domain/guided_project.dart';
import 'package:js_first_principles_dom_lab/features/guided_projects/domain/guided_workspace.dart';
import 'package:js_first_principles_dom_lab/features/learning/application/exercise_evaluator.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';

/// Element ids a script looks up, such as '#books' or "#roll".
final _idLookups = RegExp(r'''['"`]#([A-Za-z][\w-]*)''');

Set<String> _idsIn(String html) => {
  for (final m in RegExp(r'id="([^"]+)"').allMatches(html)) m.group(1)!,
};

void main() {
  // Each step's own code passing its checks, and the code before it failing
  // them, was checked by running every step in Firefox; these tests keep the
  // content well formed as it changes.
  test('three projects in level order, five steps each', () {
    expect(guidedProjects.map((p) => p.id), [
      'race_to_20',
      'flashcards',
      'little_bookshop',
    ]);
    expect(guidedProjects.map((p) => p.afterLevel), [
      CurriculumLevel.level5Events,
      CurriculumLevel.level6BrowserApis,
      CurriculumLevel.level9Advanced,
    ]);
    for (final project in guidedProjects) {
      expect(project.steps, hasLength(5), reason: project.id);
      expect(guidedProjectById(project.id), same(project));
    }
    expect(guidedProjectById('missing'), isNull);
  });

  for (final project in guidedProjects) {
    group(project.id, () {
      final ids = _idsIn(project.html);

      test('every step is complete and builds on the one before', () {
        expect(project.summary, isNotEmpty);
        expect(project.concepts.length, greaterThanOrEqualTo(4));
        for (final (i, step) in project.steps.indexed) {
          final where = '${project.id} step ${i + 1}';
          expect(step.title, isNotEmpty, reason: where);
          expect(step.goal, isNotEmpty, reason: where);
          expect(
            step.instructions.length,
            greaterThanOrEqualTo(4),
            reason: where,
          );
          expect(step.hints.length, greaterThanOrEqualTo(2), reason: where);
          expect(step.checks.length, greaterThanOrEqualTo(2), reason: where);
          expect(step.js, isNot(project.jsBefore(i)), reason: where);
          expect(
            step.js.length,
            greaterThan(project.jsBefore(i).length),
            reason: where,
          );
          for (final check in step.checks) {
            expect(check.description, isNotEmpty, reason: where);
            expect(check.assertionScript, contains('return'), reason: where);
          }
        }
      });

      test('scripts and checks only look up elements the page has', () {
        final scripts = [
          project.starterJs,
          for (final step in project.steps) ...[
            step.js,
            step.setup,
            for (final check in step.checks) check.assertionScript,
          ],
        ];
        for (final script in scripts) {
          for (final m in _idLookups.allMatches(script)) {
            expect(ids, contains(m.group(1)), reason: m.group(0));
          }
        }
      });

      test('every version of main.js and every check script parses', () async {
        final dir = await Directory.systemTemp.createTemp('guided');
        addTearDown(() => dir.delete(recursive: true));
        for (final (i, step) in project.steps.indexed) {
          final file = File('${dir.path}/step$i.js')
            ..writeAsStringSync(
              SandboxBehavioralCodeRunner.buildPageCheckScript(
                learnerJs: step.js,
                tests: step.checks,
                setup: step.setup,
              ),
            );
          final ProcessResult result;
          try {
            result = await Process.run('node', ['--check', file.path]);
          } on ProcessException {
            return markTestSkipped('Node is not installed');
          }
          expect(
            result.exitCode,
            0,
            reason: '${project.id} step ${i + 1}: ${result.stderr}',
          );
        }
      });
    });
  }

  group('GuidedStepRef', () {
    test('round-trips through a template id', () {
      const ref = GuidedStepRef('flashcards', 3);
      expect(ref.templateId, 'guided:flashcards:3');
      expect(GuidedStepRef.parse(ref.templateId), ref);
    });

    test('ignores other template ids', () {
      for (final id in [
        'hello_js',
        'program_tip',
        'guided:',
        'guided::1',
        'guided:x',
        'guided:x:-1',
        'guided:x:two',
        'guided:x:1:2',
      ]) {
        expect(GuidedStepRef.parse(id), isNull, reason: id);
      }
    });
  });

  test('a step opens with its starting code, or our finished version', () {
    final project = guidedProjects.first;
    final start = workspaceForStep(project, 2);
    expect(start.templateId, 'guided:race_to_20:2');
    expect(start.displayTitle, 'Race to 20 · Step 3 of 5');
    expect(start.files['main.js'], project.steps[1].js);
    expect(start.files['index.html'], project.html);
    expect(start.files['styles.css'], project.css);
    expect(start.activeFile, 'main.js');
    expect(
      workspaceForStep(project, 2, finished: true).files['main.js'],
      project.steps[2].js,
    );
    expect(workspaceForStep(project, 0).files['main.js'], project.starterJs);

    final mine = start.withContent('main.js', '// mine');
    final moved = advanceWorkspace(mine, project, 3);
    expect(moved.templateId, 'guided:race_to_20:3');
    expect(moved.displayTitle, 'Race to 20 · Step 4 of 5');
    expect(moved.files['main.js'], '// mine');
  });

  group('progress', () {
    test('encodes and decodes, dropping anything malformed', () {
      expect(
        decodeGuidedProgress(
          encodeGuidedProgress({
            'a': {2, 0},
          }),
        ),
        {
          'a': {0, 2},
        },
      );
      expect(decodeGuidedProgress(null), isEmpty);
      expect(decodeGuidedProgress('not json'), isEmpty);
      expect(decodeGuidedProgress('[1]'), isEmpty);
      expect(decodeGuidedProgress('{"a":[1,"x",-1],"b":3}'), {
        'a': {1},
      });
    });

    test(
      'marks steps done, saves them and keeps them across a reload',
      () async {
        final store = MemoryGuidedProgressStore({
          'flashcards': {0},
        });
        final container = ProviderContainer(
          overrides: [guidedProgressStoreProvider.overrideWithValue(store)],
        );
        addTearDown(container.dispose);
        container.read(guidedProgressProvider);
        await Future<void>.delayed(Duration.zero);
        expect(container.read(guidedProgressProvider), {
          'flashcards': {0},
        });
        container
            .read(guidedProgressProvider.notifier)
            .markDone('race_to_20', 1);
        expect(store.saved['race_to_20'], {1});
        expect(store.saved['flashcards'], {0});
        store.saved = {
          'little_bookshop': {4},
        };
        await container.read(guidedProgressProvider.notifier).reload();
        expect(container.read(guidedProgressProvider)['little_bookshop'], {4});
      },
    );

    test('is included in backups', () {
      expect(
        AppBackup.isBackedUpPreference(
          SharedPreferencesGuidedProgressStore.key,
        ),
        isTrue,
      );
    });
  });
}
