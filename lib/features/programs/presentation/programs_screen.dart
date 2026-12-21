import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/adaptive_layout.dart';
import '../data/program_library.dart';
import '../domain/program_models.dart';
import 'program_detail_screen.dart';

/// The library of explained example programs.
class ProgramsScreen extends ConsumerStatefulWidget {
  const ProgramsScreen({super.key});

  @override
  ConsumerState<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends ConsumerState<ProgramsScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(ProgramExample program) {
    if (_category != null && program.category != _category) return false;
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return program.title.toLowerCase().contains(q) ||
        program.summary.toLowerCase().contains(q) ||
        program.concepts.any((c) => c.toLowerCase().contains(q));
  }

  void _open(ProgramExample program) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProgramDetailScreen(program: program),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = programLibrary.where(_matches).toList();
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search ${programLibrary.length} programs or concepts',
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
              for (final category in [null, ...programCategories])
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
              ? const Center(child: Text('No programs match your search.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final program = results[index];
                    final showHeader =
                        index == 0 ||
                        results[index - 1].category != program.category;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showHeader)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                            child: Text(
                              program.category,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        _ProgramCard(
                          program: program,
                          onTap: () => _open(program),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.program, required this.onTap});

  final ProgramExample program;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final level = Text(
      program.level.label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: program.level == ProgramLevel.beginner
            ? Colors.green.shade700
            : Colors.orange.shade800,
        fontWeight: FontWeight.w700,
      ),
    );
    // With large text the level moves under the summary, leaving the title
    // the full width.
    final largeText = usesLargeText(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(
            program.usesPage ? Icons.web : Icons.terminal,
            color: colors.primary,
          ),
        ),
        title: Text(
          program.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(program.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (largeText) ...[const SizedBox(height: 4), level],
          ],
        ),
        trailing: largeText ? null : level,
      ),
    );
  }
}
