import '../../sandbox_prototype/domain/playground_workspace.dart';
import 'guided_project.dart';

String guidedStepTitle(GuidedProject project, int step) =>
    '${project.title} · Step ${step + 1} of ${project.steps.length}';

/// The JS Compiler project for [step]: its starting code, or with
/// [finished] our version once the step is done.
PlaygroundWorkspace workspaceForStep(
  GuidedProject project,
  int step, {
  bool finished = false,
}) {
  return PlaygroundWorkspace(
    templateId: GuidedStepRef(project.id, step).templateId,
    title: guidedStepTitle(project, step),
    activeFile: 'main.js',
    files: {
      'main.js': finished ? project.steps[step].js : project.jsBefore(step),
      'index.html': project.html,
      'styles.css': project.css,
    },
  );
}

/// The learner's own code, moved on to [step].
PlaygroundWorkspace advanceWorkspace(
  PlaygroundWorkspace workspace,
  GuidedProject project,
  int step,
) {
  return workspace.copyWith(
    templateId: GuidedStepRef(project.id, step).templateId,
    title: guidedStepTitle(project, step),
  );
}
