import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../data/curriculum_catalog.dart';
import '../domain/curriculum_models.dart';
import '../domain/lesson_search.dart';

class CurriculumScreen extends ConsumerStatefulWidget {
  const CurriculumScreen({super.key, required this.onOpenLesson});

  final Future<void> Function(Lesson lesson) onOpenLesson;

  @override
  ConsumerState<CurriculumScreen> createState() => _CurriculumScreenState();
}

/// One row of the lazily built curriculum list.
sealed class _Row {
  const _Row();
}

class _HeaderRow extends _Row {
  const _HeaderRow();
}

class _SearchRow extends _Row {
  const _SearchRow();
}

class _ErrorRow extends _Row {
  const _ErrorRow();
}

class _LevelRow extends _Row {
  const _LevelRow(this.level, this.lessons);
  final CurriculumLevel level;
  final List<Lesson> lessons;
}

class _ModuleRow extends _Row {
  const _ModuleRow(this.module);
  final CurriculumModule module;
}

class _LessonRow extends _Row {
  const _LessonRow(this.lesson, {this.showModule = false});
  final Lesson lesson;
  final bool showModule;
}

class _MessageRow extends _Row {
  const _MessageRow(this.text);
  final String text;
}

class _CurriculumScreenState extends ConsumerState<CurriculumScreen> {
  final _searchController = TextEditingController();
  Map<String, LessonProgressRecord> _progress = {};
  final Set<CurriculumLevel> _expanded = {};
  bool _expandedInitialized = false;
  String _query = '';
  String? _error;

  // The catalog is static for an app run, so group it once instead of
  // re-filtering and re-sorting every module on each rebuild.
  late final List<Lesson> _lessons = availableLessons;
  late final Map<CurriculumLevel, List<CurriculumModule>> _modulesByLevel = {
    for (final level in CurriculumLevel.values)
      if (modulesForLevel(level).isNotEmpty) level: modulesForLevel(level),
  };
  late final LessonSearchIndex _searchIndex = LessonSearchIndex(_lessons);

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    try {
      final records = await ref
          .read(learningRepositoryProvider)
          .fetchAllLessonProgress();
      if (!mounted) return;
      setState(() {
        _progress = {for (final record in records) record.lessonId: record};
        _error = null;
        if (!_expandedInitialized) {
          _expandedInitialized = true;
          // Records arrive most recently opened first; open that level so the
          // learner lands where they left off.
          final recent = records.isEmpty
              ? null
              : lessonById(records.first.lessonId);
          _expanded.add(recent?.level ?? CurriculumLevel.level1Foundations);
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load saved lesson progress: $error';
        if (!_expandedInitialized) {
          _expandedInitialized = true;
          _expanded.add(CurriculumLevel.level1Foundations);
        }
      });
    }
  }

  bool _isCompleted(Lesson lesson) =>
      _progress[lesson.id]?.status == LessonCompletionStatus.completed;

  List<_Row> _rows() {
    final rows = <_Row>[const _HeaderRow(), const _SearchRow()];
    if (_error != null) rows.add(const _ErrorRow());

    if (_query.trim().isNotEmpty) {
      final matches = _searchIndex.search(_query);
      if (matches.isEmpty) {
        rows.add(
          _MessageRow(
            'No lessons match “${_query.trim()}”. Try a concept such as cookies, closure, promise or event.',
          ),
        );
      } else {
        rows.add(
          _MessageRow(
            '${matches.length} matching lesson${matches.length == 1 ? '' : 's'}',
          ),
        );
        for (final lesson in matches) {
          rows.add(_LessonRow(lesson, showModule: true));
        }
      }
      return rows;
    }

    final expandedSet = _expandedInitialized
        ? _expanded
        : {CurriculumLevel.level1Foundations};
    for (final entry in _modulesByLevel.entries) {
      final levelLessons = [
        for (final module in entry.value) ...module.lessons,
      ];
      rows.add(_LevelRow(entry.key, levelLessons));
      if (!expandedSet.contains(entry.key)) continue;
      for (final module in entry.value) {
        rows.add(_ModuleRow(module));
        for (final lesson in module.lessons) {
          rows.add(_LessonRow(lesson));
        }
      }
    }
    rows.add(
      const _MessageRow(
        'Curriculum progress is saved on this device. More modules will be added in learning order.',
      ),
    );
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows();
    return RefreshIndicator(
      onRefresh: _loadProgress,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rows.length,
        itemBuilder: (context, index) => _buildRow(context, rows[index]),
      ),
    );
  }

  Widget _buildRow(BuildContext context, _Row row) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    switch (row) {
      case _HeaderRow():
        final completed = _lessons.where(_isCompleted).length;
        return Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your JavaScript learning path',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Build from JavaScript foundations into the runtime mechanics behind each statement and function call. Predict first, inspect the explanation, and practise each idea.',
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: _lessons.isEmpty ? 0 : completed / _lessons.length,
                ),
                const SizedBox(height: 4),
                Text(
                  '$completed of ${_lessons.length} available lessons completed',
                ),
              ],
            ),
          ),
        );
      case _SearchRow():
        return Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: 'Search lessons',
              hintText: 'cookies, closure, promise, DOM…',
              border: const OutlineInputBorder(),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        );
      case _ErrorRow():
        return Card(
          child: ListTile(
            leading: const Icon(Icons.error_outline),
            title: Text(_error ?? ''),
            trailing: IconButton(
              tooltip: 'Retry',
              onPressed: _loadProgress,
              icon: const Icon(Icons.refresh),
            ),
          ),
        );
      case _LevelRow(:final level, :final lessons):
        final expanded = _expanded.contains(level);
        final done = lessons.where(_isCompleted).length;
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Card(
            color: colors.surfaceContainerHigh,
            child: ListTile(
              minVerticalPadding: 12,
              title: Text(level.title, style: theme.textTheme.titleMedium),
              subtitle: Text(
                '${level.difficultyLabel} • $done of ${lessons.length} completed',
              ),
              trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
              onTap: () => setState(() {
                _expandedInitialized = true;
                expanded ? _expanded.remove(level) : _expanded.add(level);
              }),
            ),
          ),
        );
      case _ModuleRow(:final module):
        return Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(module.title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(module.description, style: theme.textTheme.bodySmall),
            ],
          ),
        );
      case _LessonRow(:final lesson, :final showModule):
        return _LessonTile(
          lesson: lesson,
          progress: _progress[lesson.id],
          showModule: showModule,
          onTap: () async {
            await widget.onOpenLesson(lesson);
            await _loadProgress();
          },
        );
      case _MessageRow(:final text):
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(text),
        );
    }
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.progress,
    required this.onTap,
    this.showModule = false,
  });

  final Lesson lesson;
  final LessonProgressRecord? progress;
  final VoidCallback onTap;
  final bool showModule;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (progress?.status) {
      LessonCompletionStatus.completed => ('Completed', Icons.check_circle),
      LessonCompletionStatus.inProgress => ('In progress', Icons.timelapse),
      _ => ('Not started', Icons.play_circle_outline),
    };
    final details = [
      if (showModule) 'Level ${lesson.level.number}',
      label,
      '${lesson.estimatedMinutes} min',
      '${((progress?.masteryScore ?? 0) * 100).round()}% mastery',
      if (lesson.legacyComparison != null) 'Then vs now',
    ].join(' • ');
    return Card(
      child: ListTile(
        minVerticalPadding: 12,
        leading: Icon(icon),
        title: Text(lesson.title),
        subtitle: Text(details),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
