import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/code_block.dart';
import '../../sandbox_prototype/application/compiler_launch.dart';
import '../../sandbox_prototype/domain/playground_workspace.dart';
import '../data/qa_bank.dart';
import '../domain/qa_models.dart';

/// Searchable questions and answers, grouped by category.
class QaScreen extends ConsumerStatefulWidget {
  const QaScreen({super.key});

  @override
  ConsumerState<QaScreen> createState() => _QaScreenState();
}

class _QaScreenState extends ConsumerState<QaScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _run(QaEntry entry) {
    ref
        .read(compilerLaunchProvider.notifier)
        .open(
          PlaygroundWorkspace(
            templateId: 'qa_${entry.id}',
            title: entry.question,
            activeFile: 'main.js',
            files: {
              'main.js': '// ${entry.question}\n${entry.code!}\n',
              'index.html': '<main>\n  <p>This example prints to the Console tab.</p>\n</main>',
              'styles.css':
                  'body {\n  font-family: system-ui, sans-serif;\n}\n',
            },
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final results = [
      for (final entry in qaEntries)
        if ((_category == null || entry.category == _category) &&
            entry.matches(_query))
          entry,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search ${qaEntries.length} questions',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              isDense: true,
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final category in [null, ...qaCategories])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category ?? 'All'),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No questions match. Try another word, or pick "All".',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: results.length,
                  itemBuilder: (context, index) => _QaCard(
                    key: ValueKey(results[index].id),
                    entry: results[index],
                    onRun: _run,
                  ),
                ),
        ),
      ],
    );
  }
}

class _QaCard extends StatelessWidget {
  const _QaCard({super.key, required this.entry, required this.onRun});

  final QaEntry entry;
  final ValueChanged<QaEntry> onRun;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: Icon(Icons.help_outline, color: theme.colorScheme.primary),
        title: Text(
          entry.question,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(entry.category),
        children: [
          Text(entry.answer, style: theme.textTheme.bodyLarge),
          if (entry.code != null) ...[
            const SizedBox(height: 8),
            CodeBlock(code: entry.code!, allowTokenTaps: false),
          ],
          if (entry.output != null) ...[
            Text('Output', style: theme.textTheme.labelLarge),
            CodeBlock(code: entry.output!, isOutput: true),
          ],
          if (entry.code != null)
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: entry.code!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Code copied')),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy code'),
                ),
                if (entry.runnable)
                  FilledButton.tonalIcon(
                    style: AppTheme.quietButton(Theme.of(context).colorScheme),
                    onPressed: () => onRun(entry),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Run in JS Compiler'),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
