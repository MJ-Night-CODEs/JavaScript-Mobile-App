import 'package:material_ui/material_ui.dart';

import '../../learning/data/curriculum_catalog.dart';
import '../data/machine_traces.dart';
import '../domain/machine_trace.dart';
import 'trace_page.dart';

/// Every walkthrough of what the engine does, step by step.
class InsideJsScreen extends StatelessWidget {
  const InsideJsScreen({super.key});

  static IconData _icon(MachineTrace t) {
    if (t.steps.any((s) => s.dom.isNotEmpty)) {
      return Icons.account_tree_outlined;
    }
    if (t.steps.any((s) => s.tasks.isNotEmpty || s.microtasks.isNotEmpty)) {
      return Icons.schedule;
    }
    if (t.steps.any((s) => s.heap.isNotEmpty)) {
      return Icons.memory;
    }
    return Icons.layers_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Watch JavaScript run', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Short programs shown one step at a time: the call stack, what is '
          'in memory, the work waiting its turn, and the page.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        for (final trace in machineTraces)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Icon(_icon(trace)),
              ),
              title: Text(
                trace.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(trace.summary.replaceAll('`', '')),
                  const SizedBox(height: 4),
                  Text(
                    'Lesson: ${lessonById(trace.lessonId)?.title ?? ''}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TracePage(trace: trace),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
