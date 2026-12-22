import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../../core/widgets/prose_text.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../sandbox_prototype/application/compiler_launch.dart';
import '../../sandbox_prototype/data/playground_store.dart';
import '../../sandbox_prototype/domain/playground_workspace.dart';
import '../application/guided_progress.dart';
import '../domain/guided_project.dart';
import '../domain/guided_workspace.dart';

/// One guided project: what it builds and its steps, each opening in the
/// JS Compiler.
class GuidedProjectScreen extends ConsumerStatefulWidget {
  const GuidedProjectScreen({super.key, required this.project});

  final GuidedProject project;

  @override
  ConsumerState<GuidedProjectScreen> createState() =>
      _GuidedProjectScreenState();
}

class _GuidedProjectScreenState extends ConsumerState<GuidedProjectScreen> {
  /// The learner's code in the JS Compiler, when it belongs to this project.
  PlaygroundWorkspace? _yourWork;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final saved = await ref.read(playgroundStoreProvider).load();
      final step = saved == null ? null : GuidedStepRef.parse(saved.templateId);
      if (!mounted || step == null || step.projectId != widget.project.id) {
        return;
      }
      setState(() => _yourWork = saved);
    });
  }

  void _open(PlaygroundWorkspace workspace, {bool run = true}) {
    ref.read(engagementProvider.notifier).recordActivity();
    ref.read(compilerLaunchProvider.notifier).open(workspace, run: run);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final project = widget.project;
    final done = ref.watch(guidedProgressProvider)[project.id] ?? const {};
    final next = [for (var i = 0; i < project.steps.length; i++) i]
        .where((i) => !done.contains(i))
        .firstOrNull;
    final yourWork = _yourWork;
    final yourStep = yourWork == null
        ? null
        : GuidedStepRef.parse(yourWork.templateId)?.step;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: labHeaderBackground,
        title: Text(project.title),
      ),
      body: AmbientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text(project.summary, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('After ${project.afterLevel.title}')),
                for (final concept in project.concepts)
                  Chip(label: Text(concept)),
              ],
            ),
            if (yourWork != null && yourStep != null) ...[
              const SizedBox(height: 16),
              Card(
                key: const ValueKey('your-work'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your code', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Step ${yourStep + 1} is open in the JS Compiler with your changes.',
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _open(yourWork, run: false),
                        icon: const Icon(Icons.code),
                        label: const Text('Continue in the JS Compiler'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text('Steps', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Opening a step loads a fresh copy that includes all earlier steps. '
              'If you already had code open, Undo brings it back.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final (i, step) in project.steps.indexed)
              _StepCard(
                number: i + 1,
                step: step,
                done: done.contains(i),
                // The tangerine button marks the one next step, unless
                // Continue already does.
                isNext: i == next && yourWork == null,
                onStart: () => _open(workspaceForStep(project, i)),
                onFinished: () =>
                    _open(workspaceForStep(project, i, finished: true)),
              ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.step,
    required this.done,
    required this.isNext,
    required this.onStart,
    required this.onFinished,
  });

  final int number;
  final ProjectStep step;
  final bool done;
  final bool isNext;
  final VoidCallback onStart;
  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantics = AppTheme.semanticsOf(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: done
                      ? semantics.success
                      : colors.secondaryContainer,
                  foregroundColor: done
                      ? colors.surface
                      : colors.onSecondaryContainer,
                  child: done
                      ? Icon(Icons.check, size: 18, semanticLabel: 'Done')
                      : Text('$number'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(step.title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ProseText(step.goal),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isNext)
                  FilledButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow),
                    label: Text('Start step $number'),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(done ? 'Do it again' : 'Start step $number'),
                  ),
                TextButton(
                  onPressed: onFinished,
                  child: const Text('See our version'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
