import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/prose_text.dart';
import '../../learning/application/exercise_evaluator.dart';
import '../../sandbox_prototype/application/compiler_launch.dart';
import '../../sandbox_prototype/domain/playground_workspace.dart';
import '../application/guided_checks.dart';
import '../application/guided_progress.dart';
import '../data/guided_project_library.dart';
import '../domain/guided_project.dart';
import '../domain/guided_workspace.dart';

/// Shown above the JS Compiler's code while a guided project step is open:
/// which step it is, its instructions, and a button that checks the page.
class GuidedStepBar extends ConsumerStatefulWidget {
  const GuidedStepBar({
    super.key,
    required this.stepRef,
    required this.snapshot,
    required this.onChecked,
  });

  final GuidedStepRef stepRef;

  /// The learner's current files.
  final PlaygroundWorkspace Function() snapshot;

  /// Called after a check, so the compiler can show the learner's page again.
  final VoidCallback onChecked;

  @override
  ConsumerState<GuidedStepBar> createState() => _GuidedStepBarState();
}

class _GuidedStepBarState extends ConsumerState<GuidedStepBar> {
  bool _checking = false;

  GuidedProject? get _project => guidedProjectById(widget.stepRef.projectId);

  Future<void> _check(GuidedProject project, int index) async {
    setState(() => _checking = true);
    final List<BehavioralTestCaseResult> results;
    try {
      results = await ref
          .read(guidedCheckRunnerProvider)
          .check(project, project.steps[index], widget.snapshot());
    } finally {
      if (mounted) setState(() => _checking = false);
    }
    if (!mounted) return;
    final passed = results.isNotEmpty && results.every((r) => r.passed);
    if (passed) {
      ref.read(guidedProgressProvider.notifier).markDone(project.id, index);
    }
    widget.onChecked();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => GuidedResultsSheet(
        project: project,
        step: index,
        results: results,
        onNext: () {
          Navigator.of(sheetContext).pop();
          ref
              .read(compilerLaunchProvider.notifier)
              .open(
                advanceWorkspace(widget.snapshot(), project, index + 1),
                run: false,
              );
        },
        onInstructions: () {
          Navigator.of(sheetContext).pop();
          showGuidedInstructions(context, project, index);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final project = _project;
    final index = widget.stepRef.step;
    if (project == null || index >= project.steps.length) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final step = project.steps[index];
    return Material(
      key: const ValueKey('guided-step-bar'),
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.construction, color: colors.onSecondaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guidedStepTitle(project, index),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                      Text(
                        step.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () =>
                      showGuidedInstructions(context, project, index),
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Instructions'),
                ),
                FilledButton.tonalIcon(
                  style: AppTheme.quietButton(colors),
                  onPressed: _checking ? null : () => _check(project, index),
                  icon: _checking
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.fact_check_outlined),
                  label: Text(_checking ? 'Checking…' : 'Check my work'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The goal, instructions and hints for one step.
Future<void> showGuidedInstructions(
  BuildContext context,
  GuidedProject project,
  int step,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => GuidedInstructionsSheet(project: project, step: step),
  );
}

class GuidedInstructionsSheet extends ConsumerStatefulWidget {
  const GuidedInstructionsSheet({
    super.key,
    required this.project,
    required this.step,
  });

  final GuidedProject project;
  final int step;

  @override
  ConsumerState<GuidedInstructionsSheet> createState() =>
      _GuidedInstructionsSheetState();
}

class _GuidedInstructionsSheetState
    extends ConsumerState<GuidedInstructionsSheet> {
  int _hintsShown = 0;

  void _open({required bool finished}) {
    Navigator.of(context).pop();
    ref
        .read(compilerLaunchProvider.notifier)
        .open(
          workspaceForStep(widget.project, widget.step, finished: finished),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final step = widget.project.steps[widget.step];
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            guidedStepTitle(widget.project, widget.step),
            style: theme.textTheme.labelLarge,
          ),
          Text(step.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          ProseText(step.goal, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          Text('What to do', style: theme.textTheme.titleMedium),
          for (final (i, line) in step.instructions.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('${i + 1}.', style: theme.textTheme.bodyLarge),
                  ),
                  Expanded(
                    child: ProseText(line, style: theme.textTheme.bodyLarge),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          for (final hint in step.hints.take(_hintsShown))
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.lightbulb_outline),
                title: ProseText(hint),
              ),
            ),
          if (_hintsShown < step.hints.length)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _hintsShown++),
                icon: const Icon(Icons.lightbulb_outline),
                label: Text(_hintsShown == 0 ? 'Show a hint' : 'Another hint'),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Starting again or seeing our version replaces the code in the JS Compiler. Undo brings yours back.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _open(finished: false),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Start this step again'),
              ),
              TextButton.icon(
                onPressed: () => _open(finished: true),
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('See our version'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What each check found, and the way on.
class GuidedResultsSheet extends StatelessWidget {
  const GuidedResultsSheet({
    super.key,
    required this.project,
    required this.step,
    required this.results,
    required this.onNext,
    required this.onInstructions,
  });

  final GuidedProject project;
  final int step;
  final List<BehavioralTestCaseResult> results;
  final VoidCallback onNext;
  final VoidCallback onInstructions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = AppTheme.semanticsOf(context);
    final passedCount = results.where((r) => r.passed).length;
    final passed = results.isNotEmpty && passedCount == results.length;
    final last = step == project.steps.length - 1;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  passed ? Icons.check_circle_outline : Icons.info_outline,
                  color: passed ? semantics.success : theme.colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    passed
                        ? 'Step ${step + 1} done'
                        : 'Not yet: $passedCount of ${results.length} checks passed',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final result in results)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  result.passed ? Icons.check : Icons.close,
                  color: result.passed
                      ? semantics.success
                      : theme.colorScheme.error,
                  semanticLabel: result.passed ? 'Passed' : 'Not passed',
                ),
                title: Text(result.description),
                subtitle: _detail(result) == null
                    ? null
                    : Text(_detail(result)!),
              ),
            const SizedBox(height: 12),
            if (passed && last) ...[
              Text(
                'You built ${project.title}. It runs offline, in this app, from code you wrote.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ] else if (passed)
              FilledButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_forward),
                label: Text('Next: ${project.steps[step + 1].title}'),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: onInstructions,
                    icon: const Icon(Icons.list_alt),
                    label: const Text('Instructions and hints'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Keep coding'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// The runner's message for a failed check, when it says more than
  /// "failed" (for example an error in the learner's code).
  static String? _detail(BehavioralTestCaseResult result) {
    if (result.passed) return null;
    final detail = result.detail.trim();
    if (detail.isEmpty ||
        detail == 'Assertion returned false' ||
        detail == 'Failed') {
      return null;
    }
    return detail;
  }
}
