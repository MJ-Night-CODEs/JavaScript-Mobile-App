import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/lab_art.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../../core/widgets/prose_text.dart';
import '../application/curriculum_request.dart';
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
  final _searchFocus = FocusNode();
  final _scrollController = ScrollController();
  final _requestedLevelKey = GlobalKey();
  CurriculumLevel? _requestedLevel;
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
    final pending = ref.read(curriculumRequestProvider);
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handleRequest(pending);
      });
    }
  }

  /// Shows what the sidebar asked for: one open level, or the search field.
  void _handleRequest(CurriculumRequest request) {
    ref.read(curriculumRequestProvider.notifier).consumed(request.serial);
    final level = request.level;
    if (level != null) {
      _searchController.clear();
      setState(() {
        _query = '';
        _requestedLevel = level;
        _expandedInitialized = true;
        _expanded
          ..clear()
          ..add(level);
      });
    }
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      level == null ? _searchFocus.requestFocus() : _revealRequestedLevel();
    });
  }

  /// The list is built lazily, so step down until the level's row exists.
  void _revealRequestedLevel([int attemptsLeft = 12]) {
    if (!mounted || !_scrollController.hasClients) return;
    final row = _requestedLevelKey.currentContext;
    if (row != null) {
      Scrollable.ensureVisible(
        row,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    final position = _scrollController.position;
    if (attemptsLeft == 0 || position.pixels >= position.maxScrollExtent) {
      return;
    }
    _scrollController.jumpTo(
      (position.pixels + position.viewportDimension).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _revealRequestedLevel(attemptsLeft - 1),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _scrollController.dispose();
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
    ref.listen(curriculumRequestProvider, (_, request) {
      if (request != null) _handleRequest(request);
    });
    final rows = _rows();
    return RefreshIndicator(
      onRefresh: _loadProgress,
      child: ListView.builder(
        controller: _scrollController,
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
        return LabCard(
          gradient: LabColors.heroGradient,
          borderColor: LabColors.mint.withValues(alpha: 0.4),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const LabLogo(size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your JavaScript learning path',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Build from JavaScript foundations into the runtime mechanics behind each statement and function call. Predict first, inspect the explanation, and practise each idea.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFE3ECF2),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              AnimatedBar(
                value: _lessons.isEmpty ? 0 : completed / _lessons.length,
                gradient: LabColors.actionGradient,
                track: Colors.white.withValues(alpha: 0.24),
                semanticsLabel: 'Course progress',
              ),
              const SizedBox(height: 8),
              Text(
                '$completed of ${_lessons.length} available lessons completed',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      case _SearchRow():
        return Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocus,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: 'Search lessons',
              hintText: 'cookies, closure, promise, DOM…',
              filled: true,
              fillColor: colors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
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
          key: level == _requestedLevel ? _requestedLevelKey : null,
          padding: const EdgeInsets.only(top: 12),
          child: LabCard(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            onTap: () => setState(() {
              _expandedInitialized = true;
              expanded ? _expanded.remove(level) : _expanded.add(level);
            }),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LabColors.levelGradient(level.number),
                  ),
                  child: Text(
                    '${level.number}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(level.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${level.difficultyLabel} • $done of ${lessons.length} completed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedBar(
                        value: lessons.isEmpty ? 0 : done / lessons.length,
                        height: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: reduceMotion(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  child: Icon(
                    Icons.expand_more,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      case _ModuleRow(:final module):
        return Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                module.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              ProseText(module.description, style: theme.textTheme.bodySmall),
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
    final theme = Theme.of(context);
    final (label, icon, iconColor) = switch (progress?.status) {
      LessonCompletionStatus.completed => (
        'Completed',
        Icons.check_circle,
        AppTheme.semanticsOf(context).success,
      ),
      LessonCompletionStatus.inProgress => (
        'In progress',
        Icons.timelapse,
        theme.colorScheme.primary,
      ),
      _ => ('Not started', Icons.chevron_right, theme.colorScheme.outline),
    };
    final details = [
      if (showModule) 'Level ${lesson.level.number}',
      label,
      '${lesson.estimatedMinutes} min',
      '${((progress?.masteryScore ?? 0) * 100).round()}% mastery',
      if (lesson.legacyComparison != null) 'Then vs now',
    ].join(' • ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: LabColors.level(lesson.level.number)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    '${lesson.orderIndex}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: theme.brightness == Brightness.dark
                          ? Color.lerp(
                              LabColors.level(lesson.level.number),
                              Colors.white,
                              0.6,
                            )
                          : LabColors.level(lesson.level.number),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lesson.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        details,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, color: iconColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
