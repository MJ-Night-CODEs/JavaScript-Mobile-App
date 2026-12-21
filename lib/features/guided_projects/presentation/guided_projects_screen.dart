import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/guided_progress.dart';
import '../data/guided_project_library.dart';
import '../domain/guided_project.dart';
import 'guided_project_screen.dart';

/// The guided projects, each built in steps in the JS Compiler.
class GuidedProjectsScreen extends ConsumerWidget {
  const GuidedProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final progress = ref.watch(guidedProgressProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Build a project', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Small apps built one step at a time in the JS Compiler. Each step '
          'says what to add, and Check my work tests your real page.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        for (final project in guidedProjects)
          _ProjectCard(
            project: project,
            done: progress[project.id]?.length ?? 0,
          ),
      ],
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project, required this.done});

  final GuidedProject project;
  final int done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = project.steps.length;
    final status = done == 0
        ? 'Not started · $total steps'
        : done >= total
        ? 'Finished · $total of $total steps'
        : '$done of $total steps done';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GuidedProjectScreen(project: project),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(project.title, style: theme.textTheme.titleLarge),
              Text(
                'After ${project.afterLevel.title}',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              Text(project.summary, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: done / total,
                semanticsLabel: '${project.title} progress',
              ),
              const SizedBox(height: 6),
              Text(status, style: theme.textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
