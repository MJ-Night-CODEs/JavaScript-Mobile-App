import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sandbox/application/sandbox_watchdog_controller.dart';
import '../../sandbox/domain/virtual_file.dart';
import '../domain/curriculum_models.dart';

@immutable
class BehavioralTestCaseResult {
  const BehavioralTestCaseResult({
    required this.description,
    required this.passed,
    required this.detail,
  });

  final String description;
  final bool passed;
  final String detail;
}

@immutable
class ExerciseEvaluationResult {
  const ExerciseEvaluationResult({
    required this.passed,
    required this.score,
    required this.feedback,
    this.testResults = const [],
    this.isSelfCheck = false,
  });

  final bool passed;
  final double score;
  final String feedback;
  final List<BehavioralTestCaseResult> testResults;
  final bool isSelfCheck;
}

/// Executes behavioral JavaScript test assertions against learner code.
abstract interface class BehavioralCodeRunner {
  /// Runs [tests] after [learnerCode] in [page].
  Future<List<BehavioralTestCaseResult>> runTests({
    required String learnerCode,
    required List<BehavioralTestCase> tests,
    ExercisePage page = const ExercisePage(),
  });
}

final behavioralCodeRunnerProvider = Provider<BehavioralCodeRunner>((ref) {
  return SandboxBehavioralCodeRunner(ref);
});

/// Runs behavioral assertions inside the isolated WebView sandbox without
/// keyword matching.
class SandboxBehavioralCodeRunner implements BehavioralCodeRunner {
  SandboxBehavioralCodeRunner(this._ref);

  final Ref _ref;

  @override
  Future<List<BehavioralTestCaseResult>> runTests({
    required String learnerCode,
    required List<BehavioralTestCase> tests,
    ExercisePage page = const ExercisePage(),
  }) async {
    final attached = await _ref
        .read(sandboxWatchdogProvider.notifier)
        .waitUntilAttached();
    if (!attached) {
      return [
        const BehavioralTestCaseResult(
          description: 'Sandbox Runtime Check',
          passed: false,
          detail: 'Sandbox WebView is not attached yet. Open on an Android device/emulator or wait for initialization.',
        ),
      ];
    }

    final harnessScript = buildBehavioralHarnessScript(
      learnerCode: learnerCode,
      tests: tests,
    );

    final project = VirtualProject(
      id: 'assessment_harness',
      name: 'Assessment Behavioral Runner',
      useEsModules: page.useModules,
      files: [
        VirtualFile(
          path: 'index.html',
          type: VirtualFileType.html,
          content: page.html,
        ),
        VirtualFile(
          path: 'main.js',
          type: VirtualFileType.javascript,
          content: harnessScript,
        ),
        for (final MapEntry(key: path, value: content) in page.files.entries)
          VirtualFile(
            path: path,
            type: VirtualFileType.fromPath(path) ?? VirtualFileType.javascript,
            content: content,
          ),
      ],
    );

    return _runHarness(project, tests, clearConsole: false);
  }

  /// Runs [tests] in a page made from the learner's own files, for guided
  /// project checks. Local storage starts empty and [setup] runs before the
  /// learner's code, so every check starts from the same state.
  Future<List<BehavioralTestCaseResult>> runPageTests({
    required String html,
    required String css,
    required String learnerJs,
    required List<BehavioralTestCase> tests,
    String setup = '',
  }) async {
    final attached = await _ref
        .read(sandboxWatchdogProvider.notifier)
        .waitUntilAttached();
    if (!attached) {
      return [
        const BehavioralTestCaseResult(
          description: 'Sandbox Runtime Check',
          passed: false,
          detail: 'The JS Compiler is still starting. Try again in a moment.',
        ),
      ];
    }
    final project = VirtualProject(
      // A compiler_ id, so the preview does not label it as a lesson run.
      id: 'compiler_project_check',
      name: 'Project check',
      useEsModules: false,
      files: [
        VirtualFile(
          path: 'index.html',
          type: VirtualFileType.html,
          content: html,
        ),
        VirtualFile(
          path: 'styles.css',
          type: VirtualFileType.css,
          content: css,
        ),
        VirtualFile(
          path: 'main.js',
          type: VirtualFileType.javascript,
          content: buildPageCheckScript(
            learnerJs: learnerJs,
            tests: tests,
            setup: setup,
          ),
        ),
      ],
    );
    // A clear console means no result from an earlier check can be read.
    return _runHarness(project, tests, clearConsole: true);
  }

  /// The script for [runPageTests]: empty storage, [setup], the learner's
  /// code, then the checks.
  static String buildPageCheckScript({
    required String learnerJs,
    required List<BehavioralTestCase> tests,
    String setup = '',
  }) {
    return buildBehavioralHarnessScript(
      learnerCode:
          'try { localStorage.clear(); } catch (_) {}\n$setup\n$learnerJs',
      tests: tests,
    );
  }

  Future<List<BehavioralTestCaseResult>> _runHarness(
    VirtualProject project,
    List<BehavioralTestCase> tests, {
    required bool clearConsole,
  }) async {
    final controller = _ref.read(sandboxWatchdogProvider.notifier);
    await controller.runProject(project, clearConsoleBeforeRun: clearConsole);

    // Poll briefly for the `__JSLAB_ASSESSMENT__:` marker emitted via console/bridge.
    final deadline = DateTime.now().add(const Duration(seconds: 4));
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final current = _ref.read(sandboxWatchdogProvider);
      for (final entry in current.logs.reversed) {
        if (entry.message.startsWith('__JSLAB_ASSESSMENT__:')) {
          final jsonStr = entry.message.substring(
            '__JSLAB_ASSESSMENT__:'.length,
          );
          return parseHarnessOutput(jsonStr, tests);
        }
        if (entry.severity == SandboxLogSeverity.error &&
            current.status == SandboxRunStatus.completed) {
          return [
            BehavioralTestCaseResult(
              description: 'Code Execution',
              passed: false,
              detail: entry.message,
            ),
          ];
        }
      }
      if (current.status == SandboxRunStatus.stopped ||
          current.status == SandboxRunStatus.error) {
        return [
          BehavioralTestCaseResult(
            description: 'Execution Guard',
            passed: false,
            detail: current.statusMessage,
          ),
        ];
      }
    }

    return [
      const BehavioralTestCaseResult(
        description: 'Timeout',
        passed: false,
        detail: 'Behavioral test run timed out before reporting results.',
      ),
    ];
  }

  static final _awaits = RegExp(r'\bawait\b');

  /// Generates CSP-safe self-contained JS executing [learnerCode] then each [BehavioralTestCase].
  static String buildBehavioralHarnessScript({
    required String learnerCode,
    required List<BehavioralTestCase> tests,
  }) {
    final testEntries = StringBuffer();
    for (var i = 0; i < tests.length; i++) {
      final t = tests[i];
      // A check that awaits something runs as an async function; the
      // others stay synchronous, so they all run before any timer fires.
      final kind = _awaits.hasMatch(t.assertionScript)
          ? 'async function'
          : 'function';
      testEntries.writeln(
        '  { description: ${jsonEncode(t.description)}, run: $kind() { ${t.assertionScript} } },',
      );
    }

    return '''
$learnerCode
;
(async function () {
  const __tests = [
$testEntries  ];
  const __results = [];
  for (let i = 0; i < __tests.length; i++) {
    const t = __tests[i];
    try {
      let out = t.run();
      if (out && typeof out.then === 'function') out = await out;
      if (out && typeof out === 'object' && 'passed' in out) {
        __results.push({
          description: t.description,
          passed: Boolean(out.passed),
          detail: String(out.detail || (out.passed ? 'Passed' : 'Failed'))
        });
      } else {
        __results.push({
          description: t.description,
          passed: Boolean(out !== false),
          detail: out === false ? 'Assertion returned false' : 'Passed'
        });
      }
    } catch (err) {
      __results.push({
        description: t.description,
        passed: false,
        detail: err && err.message ? String(err.message) : String(err)
      });
    }
  }
  console.info('__JSLAB_ASSESSMENT__:' + JSON.stringify(__results));
})();
''';
  }

  static List<BehavioralTestCaseResult> parseHarnessOutput(
    String rawJson,
    List<BehavioralTestCase> fallbackTests,
  ) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return [
          for (final item in decoded)
            if (item is Map)
              BehavioralTestCaseResult(
                description: (item['description'] as String?) ?? 'Test',
                passed: (item['passed'] as bool?) ?? false,
                detail: (item['detail'] as String?) ?? '',
              ),
        ];
      }
    } catch (_) {}
    return [
      for (final t in fallbackTests)
        BehavioralTestCaseResult(
          description: t.description,
          passed: false,
          detail: 'Could not parse behavioral test output.',
        ),
    ];
  }
}

/// Evaluates multiple choice, predict output, find-the-error, behavioral coding,
/// and honest self-check concept explanation exercises.
class ExerciseEvaluator {
  const ExerciseEvaluator(this._codeRunner);

  final BehavioralCodeRunner _codeRunner;

  Future<ExerciseEvaluationResult> evaluate({
    required LessonExercise exercise,
    int? selectedOptionIndex,
    String? submittedCode,
    bool selfCheckConfirmed = false,
  }) async {
    switch (exercise.type) {
      case AssessmentType.multipleChoice:
      case AssessmentType.predictOutput:
      case AssessmentType.findTheError:
        if (selectedOptionIndex == null) {
          return const ExerciseEvaluationResult(
            passed: false,
            score: 0.0,
            feedback: 'Select an answer before checking.',
          );
        }
        final isCorrect = selectedOptionIndex == exercise.correctOptionIndex;
        final specificFeedback =
            exercise.wrongOptionFeedback[selectedOptionIndex];
        return ExerciseEvaluationResult(
          passed: isCorrect,
          score: isCorrect ? 1.0 : 0.0,
          feedback: isCorrect
              ? exercise.explanation
              : (specificFeedback ?? 'Not quite. ${exercise.explanation}'),
        );

      case AssessmentType.codeCompletion:
      case AssessmentType.codeModification:
      case AssessmentType.debugging:
        final code = (submittedCode ?? '').trim();
        if (code.isEmpty) {
          return const ExerciseEvaluationResult(
            passed: false,
            score: 0.0,
            feedback: 'Write or modify JavaScript code before running tests.',
          );
        }
        final results = await _codeRunner.runTests(
          learnerCode: code,
          tests: exercise.behavioralTests,
          page: exercise.page,
        );
        final passedCount = results.where((r) => r.passed).length;
        final total = results.isEmpty ? 1 : results.length;
        final allPassed = results.isNotEmpty && passedCount == total;
        return ExerciseEvaluationResult(
          passed: allPassed,
          score: passedCount / total,
          feedback: allPassed
              ? 'All behavioral tests passed! ${exercise.explanation}'
              : '$passedCount of $total behavioral checks passed. Inspect failing cases below.',
          testResults: results,
        );

      case AssessmentType.conceptExplanation:
        // Never pretend to auto-grade free text; provide model answer + honest self-check.
        return ExerciseEvaluationResult(
          passed: selfCheckConfirmed,
          score: selfCheckConfirmed ? 1.0 : 0.0,
          isSelfCheck: true,
          feedback: selfCheckConfirmed
              ? 'Self-check completed. Compare your reasoning with the model explanation.'
              : 'Compare your explanation against the model answer and check the criteria when ready.',
        );
    }
  }
}
