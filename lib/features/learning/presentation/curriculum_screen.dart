import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../data/curriculum_catalog.dart';
import '../domain/curriculum_models.dart';

class CurriculumScreen extends ConsumerStatefulWidget {
  const CurriculumScreen({super.key, required this.onOpenLesson});

  final Future<void> Function(Lesson lesson) onOpenLesson;

  @override
  ConsumerState<CurriculumScreen> createState() => _CurriculumScreenState();
}

class _CurriculumScreenState extends ConsumerState<CurriculumScreen> {
  Map<String, LessonProgressRecord> _progress = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProgress();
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
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Could not load saved lesson progress: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final lessons = availableLessons;
    final completed = lessons
        .where(
          (lesson) =>
              _progress[lesson.id]?.status == LessonCompletionStatus.completed,
        )
        .length;

    return RefreshIndicator(
      onRefresh: _loadProgress,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level 1: Foundations',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Start with how JavaScript runs, then build a mental model for syntax, bindings, and values. Predict first, inspect the explanation, and practise each idea.',
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: lessons.isEmpty ? 0 : completed / lessons.length,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$completed of ${lessons.length} available lessons completed',
                  ),
                ],
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(_error!),
                trailing: IconButton(
                  tooltip: 'Retry',
                  onPressed: _loadProgress,
                  icon: const Icon(Icons.refresh),
                ),
              ),
            ),
          ],
          for (final module in level1Modules) ...[
            const SizedBox(height: 12),
            Text(module.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(module.description),
            const SizedBox(height: 8),
            for (final lesson in module.lessons)
              _LessonTile(
                lesson: lesson,
                progress: _progress[lesson.id],
                onTap: () async {
                  await widget.onOpenLesson(lesson);
                  await _loadProgress();
                },
              ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Level 1 content is being added in order. Later levels will appear as their lessons are completed.',
          ),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.progress,
    required this.onTap,
  });

  final Lesson lesson;
  final LessonProgressRecord? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (progress?.status) {
      LessonCompletionStatus.completed => ('Completed', Icons.check_circle),
      LessonCompletionStatus.inProgress => ('In progress', Icons.timelapse),
      _ => ('Not started', Icons.play_circle_outline),
    };
    return Card(
      child: ListTile(
        minVerticalPadding: 12,
        leading: Icon(icon),
        title: Text(lesson.title),
        subtitle: Text(
          '$label • ${lesson.estimatedMinutes} min • ${((progress?.masteryScore ?? 0) * 100).round()}% mastery',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
