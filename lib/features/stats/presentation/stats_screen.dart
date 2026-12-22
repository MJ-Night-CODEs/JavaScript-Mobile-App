import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../home/application/home_dashboard_controller.dart';
import '../../learning/data/curriculum_catalog.dart';
import '../../learning/domain/curriculum_models.dart';
import '../../review/domain/review_schedule.dart';
import '../../review/presentation/review_screen.dart';

/// Progress and statistics: how much of the course is done, mastery by
/// level, streak and quiz figures, missed questions to review, and recent
/// activity. Every figure comes from the learner's saved progress.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({
    super.key,
    required this.onOpenLevel,
    required this.onOpenQuiz,
  });

  final ValueChanged<CurriculumLevel> onOpenLevel;
  final VoidCallback onOpenQuiz;

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeDashboardProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(homeDashboardProvider);
    final engagement = ref.watch(engagementProvider);
    final now = ref.watch(clockProvider)();
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final total = availableLessons.length;
    final byLesson = {for (final p in dash.lessonProgress) p.lessonId: p};
    final review = reviewSchedule(dash.attempts);
    final due = dueReviews(review, now);
    final weak = weakLessonTitles(review);
    final streak = engagement.currentStreak(now);
    final answered = engagement.questionsAnswered;
    final accuracy = answered == 0
        ? 0
        : (engagement.questionsCorrect * 100 / answered).round();
    var index = 0;

    return RefreshIndicator(
      onRefresh: () => ref.read(homeDashboardProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Entrance(
            index: index++,
            child: _OverviewCard(
              completed: dash.completedLessonsCount,
              started: dash.lessonProgress.length,
              total: total,
              mastery: dash.averageMastery,
            ),
          ),
          const SizedBox(height: 14),
          Entrance(
            index: index++,
            child: StatGroup(
              tileColor: theme.colorScheme.surfaceContainerLow,
              iconColor: theme.colorScheme.primary,
              valueStyle: text.titleLarge,
              labelStyle: text.bodySmall,
              items: [
                StatItem(
                  icon: Icons.local_fire_department_outlined,
                  label: 'Day streak',
                  value: '$streak',
                ),
                StatItem(
                  icon: Icons.emoji_events_outlined,
                  label: 'Best streak',
                  value: '${engagement.bestStreak}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Entrance(
            index: index++,
            child: StatGroup(
              tileColor: theme.colorScheme.surfaceContainerLow,
              iconColor: theme.colorScheme.primary,
              valueStyle: text.titleLarge,
              labelStyle: text.bodySmall,
              items: [
                StatItem(
                  icon: Icons.task_alt,
                  label: 'Quiz accuracy',
                  value: answered == 0 ? '–' : '$accuracy%',
                ),
                StatItem(
                  icon: Icons.quiz_outlined,
                  label: 'Quizzes done',
                  value: '${engagement.quizzesCompleted}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const SectionHeader(title: 'Mastery by level', icon: Icons.layers),
          for (final level in CurriculumLevel.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Entrance(
                index: index++,
                child: _LevelRow(
                  level: level,
                  progress: byLesson,
                  onTap: () => widget.onOpenLevel(level),
                ),
              ),
            ),
          const SectionHeader(title: 'Review', icon: Icons.replay),
          Entrance(
            index: index++,
            child: LabCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    due.isNotEmpty
                        ? '${due.length} missed '
                              '${due.length == 1 ? 'question' : 'questions'} '
                              'to review today'
                        : review.isEmpty
                        ? 'Questions you miss come back here after 1, 3, 7 '
                              'and 21 days.'
                        : 'Nothing to review today.',
                    style: text.titleSmall,
                  ),
                  if (weak.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Weak spots: ${weak.join(', ')}',
                      style: text.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (due.isNotEmpty)
                    GradientButton(
                      label: 'Start review',
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReviewScreen(
                              questions: [for (final i in due) i.question],
                            ),
                          ),
                        );
                        await ref
                            .read(homeDashboardProvider.notifier)
                            .refresh();
                      },
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: widget.onOpenQuiz,
                      icon: const Icon(Icons.quiz_outlined),
                      label: const Text('Practise with a quiz'),
                    ),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'Recent activity', icon: Icons.history),
          Entrance(
            index: index++,
            child: LabCard(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: dash.recentActivities.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'No activity yet. Open a lesson, answer the Daily '
                        'Challenge or run code in the JS Compiler, and it '
                        'will be listed here.',
                      ),
                    )
                  : Column(
                      children: [
                        for (final act in dash.recentActivities)
                          _ActivityTile(activity: act, now: now),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.completed,
    required this.started,
    required this.total,
    required this.mastery,
  });

  final int completed;
  final int started;
  final int total;
  final double mastery;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = total == 0 ? 0 : (completed * 100 / total).round();
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Course progress',
          style: text.labelLarge?.copyWith(color: LabColors.mint),
        ),
        const SizedBox(height: 4),
        Text(
          '$completed of $total lessons completed',
          style: text.titleLarge?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          '$started started • average mastery ${(mastery * 100).round()}%',
          style: text.bodyMedium?.copyWith(color: const Color(0xFFD5E2EC)),
        ),
      ],
    );
    final ring = ProgressRing(
      value: total == 0 ? 0 : completed / total,
      size: 104,
      child: CountUpText(
        value: percent,
        suffix: '%',
        semanticsLabel: '$percent% of the course completed',
        style: text.headlineSmall?.copyWith(color: Colors.white),
      ),
    );
    return LabCard(
      gradient: LabColors.heroGradient,
      borderColor: LabColors.mint.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth < 320
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [ring, const SizedBox(height: 14), summary],
              )
            : Row(
                children: [
                  ring,
                  const SizedBox(width: 18),
                  Expanded(child: summary),
                ],
              ),
      ),
    );
  }
}

class _LevelRow extends StatelessWidget {
  const _LevelRow({
    required this.level,
    required this.progress,
    required this.onTap,
  });

  final CurriculumLevel level;
  final Map<String, LessonProgressRecord> progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final lessons = [
      for (final module in modulesForLevel(level)) ...module.lessons,
    ];
    final records = [for (final lesson in lessons) ?progress[lesson.id]];
    final done = records
        .where((r) => r.status == LessonCompletionStatus.completed)
        .length;
    final mastery = records.isEmpty
        ? 0.0
        : records.fold<double>(0, (a, r) => a + r.masteryScore) /
              records.length;
    return LabCard(
      onTap: onTap,
      semanticLabel:
          '${level.title}, $done of ${lessons.length} lessons completed, '
          'mastery ${(mastery * 100).round()}%',
      padding: const EdgeInsets.all(14),
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LabColors.levelGradient(level.number),
              ),
              child: Text(
                '${level.number}',
                style: text.titleMedium?.copyWith(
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
                  Text(
                    level.title.replaceFirst(RegExp(r'^Level \d+: '), ''),
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  AnimatedBar(
                    value: lessons.isEmpty ? 0 : done / lessons.length,
                    height: 8,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$done of ${lessons.length} completed • '
                    'mastery ${(mastery * 100).round()}%',
                    style: text.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity, required this.now});

  final ActivityLogRecord activity;
  final DateTime now;

  String _when() {
    final diff = now.difference(activity.createdAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    if (diff.inDays == 1) return 'yesterday';
    return '${diff.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: IconTile(
        icon: Icons.history_rounded,
        color: theme.colorScheme.primary,
        size: 40,
      ),
      title: Text(activity.title),
      subtitle: Text(
        [if (activity.detail.isNotEmpty) activity.detail, _when()].join(' • '),
      ),
    );
  }
}
