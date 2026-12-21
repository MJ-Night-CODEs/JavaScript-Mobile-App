import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../learning/application/exercise_evaluator.dart';
import '../../sandbox_prototype/domain/playground_workspace.dart';
import '../domain/guided_project.dart';

/// Runs a step's checks against the learner's page.
abstract interface class GuidedCheckRunner {
  Future<List<BehavioralTestCaseResult>> check(
    GuidedProject project,
    ProjectStep step,
    PlaygroundWorkspace workspace,
  );
}

final guidedCheckRunnerProvider = Provider<GuidedCheckRunner>(
  (ref) => SandboxGuidedCheckRunner(SandboxBehavioralCodeRunner(ref)),
);

class SandboxGuidedCheckRunner implements GuidedCheckRunner {
  SandboxGuidedCheckRunner(this._runner);

  final SandboxBehavioralCodeRunner _runner;

  @override
  Future<List<BehavioralTestCaseResult>> check(
    GuidedProject project,
    ProjectStep step,
    PlaygroundWorkspace workspace,
  ) {
    return _runner.runPageTests(
      html: workspace.files['index.html'] ?? project.html,
      css: workspace.files['styles.css'] ?? '',
      learnerJs: workspace.files['main.js'] ?? '',
      tests: step.checks,
      setup: step.setup,
    );
  }
}
