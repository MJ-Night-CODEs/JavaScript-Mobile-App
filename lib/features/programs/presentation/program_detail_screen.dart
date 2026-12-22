import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../sandbox_prototype/application/compiler_launch.dart';
import '../domain/program_models.dart';
import '../domain/program_workspace.dart';

/// One program: what it does, the code, how it works step by step, and what
/// it prints, with a button that runs it in the JS Compiler.
class ProgramDetailScreen extends ConsumerWidget {
  const ProgramDetailScreen({super.key, required this.program});

  final ProgramExample program;

  void _run(WidgetRef ref) {
    ref.read(engagementProvider.notifier).recordActivity();
    ref
        .read(compilerLaunchProvider.notifier)
        .open(workspaceForProgram(program));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: labHeaderBackground,
        title: Text(program.title),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              IconButton.outlined(
                tooltip: 'Copy main.js',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: program.js));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('main.js copied')),
                  );
                },
                icon: const Icon(Icons.copy),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => _run(ref),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Run in JS Compiler'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: AmbientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(program.category)),
                Chip(label: Text(program.level.label)),
                Chip(
                  avatar: Icon(
                    program.usesPage ? Icons.web : Icons.terminal,
                    size: 18,
                  ),
                  label: Text(
                    program.usesPage ? 'Interactive page' : 'Console',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(program.summary, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Text('You will practise', style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final concept in program.concepts)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      concept,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _SectionTitle(icon: Icons.code, text: 'main.js'),
            CodeBlock(code: program.js.trimRight(), allowTokenTaps: false),
            if (program.html != null) ...[
              const SizedBox(height: 8),
              _SectionTitle(icon: Icons.html, text: 'index.html'),
              CodeBlock(code: program.html!, allowTokenTaps: false),
            ],
            if (program.css != null) ...[
              const SizedBox(height: 8),
              _SectionTitle(
                icon: Icons.palette_outlined,
                text: 'styles.css (plus a shared base style)',
              ),
              CodeBlock(code: program.css!, allowTokenTaps: false),
            ],
            const SizedBox(height: 20),
            _SectionTitle(icon: Icons.menu_book_outlined, text: 'How it works'),
            const SizedBox(height: 4),
            for (var i = 0; i < program.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: colors.primary,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        program.steps[i],
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            if (program.expectedOutput != null) ...[
              const SizedBox(height: 12),
              _SectionTitle(icon: Icons.terminal, text: 'Output'),
              CodeBlock(code: program.expectedOutput!, isOutput: true),
            ] else ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.touch_app_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('Try it'),
                  subtitle: const Text(
                    'Run it, then use the page in the Preview tab. Messages '
                    'appear in the Console tab.',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
