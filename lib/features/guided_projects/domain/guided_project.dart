import 'package:flutter/foundation.dart';

import '../../learning/domain/curriculum_models.dart';

/// A small app built in steps inside the JS Compiler.
///
/// The page ([html], [css]) is complete from the start; each step asks the
/// learner to add JavaScript to `main.js`, and its [ProjectStep.checks] test
/// the real page in the sandbox.
@immutable
class GuidedProject {
  const GuidedProject({
    required this.id,
    required this.title,
    required this.summary,
    required this.afterLevel,
    required this.concepts,
    required this.html,
    required this.css,
    required this.starterJs,
    required this.steps,
  });

  final String id;
  final String title;
  final String summary;

  /// The level whose ideas the project needs.
  final CurriculumLevel afterLevel;
  final List<String> concepts;
  final String html;
  final String css;
  final String starterJs;
  final List<ProjectStep> steps;

  /// `main.js` at the start of [step]: our finished version of the step
  /// before it.
  String jsBefore(int step) => step == 0 ? starterJs : steps[step - 1].js;
}

/// One step of a [GuidedProject].
@immutable
class ProjectStep {
  const ProjectStep({
    required this.title,
    required this.goal,
    required this.instructions,
    required this.hints,
    required this.js,
    required this.checks,
    this.setup = '',
  });

  final String title;

  /// What the page should do once the step is done, in one sentence.
  final String goal;
  final List<String> instructions;
  final List<String> hints;

  /// Our `main.js` once this step is done.
  final String js;

  /// Synchronous checks run in the page after the learner's `main.js`.
  final List<BehavioralTestCase> checks;

  /// Script run before the learner's code when checking, for example to put
  /// saved data in localStorage.
  final String setup;
}

/// Which project and step a JS Compiler workspace belongs to, stored in the
/// workspace's template id as `guided:<projectId>:<step>`.
@immutable
class GuidedStepRef {
  const GuidedStepRef(this.projectId, this.step);

  final String projectId;
  final int step;

  static const _prefix = 'guided:';

  String get templateId => '$_prefix$projectId:$step';

  static GuidedStepRef? parse(String templateId) {
    if (!templateId.startsWith(_prefix)) return null;
    final parts = templateId.substring(_prefix.length).split(':');
    if (parts.length != 2 || parts[0].isEmpty) return null;
    final step = int.tryParse(parts[1]);
    if (step == null || step < 0) return null;
    return GuidedStepRef(parts[0], step);
  }

  @override
  bool operator ==(Object other) =>
      other is GuidedStepRef &&
      other.projectId == projectId &&
      other.step == step;

  @override
  int get hashCode => Object.hash(projectId, step);
}
