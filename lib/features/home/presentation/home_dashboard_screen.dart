import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/prose_text.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../learning/data/curriculum_catalog.dart';
import '../../review/domain/review_schedule.dart';
import '../../review/presentation/review_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../application/home_dashboard_controller.dart';

/// Home Dashboard with Welcome, Starting Path / Continue Learning, Progress,
/// Quick Access, Recommendations, Recent Activity, and Offline Daily Challenge.
class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({
    super.key,
    required this.onOpenSandboxPrototype,
    required this.onOpenSettings,
    required this.onReplayOnboarding,
    required this.onOpenLearning,
    required this.onContinueLearning,
    this.onOpenQuiz,
    this.onOpenQa,
    this.onOpenPrograms,
  });

  final VoidCallback onOpenSandboxPrototype;
  final VoidCallback onOpenSettings;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onOpenLearning;
  final ValueChanged<String> onContinueLearning;
  final VoidCallback? onOpenQuiz;
  final VoidCallback? onOpenQa;
  final VoidCallback? onOpenPrograms;

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  int? _pendingSelection;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeDashboardProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(homeDashboardProvider);
    final settings = ref.watch(
      settingsControllerProvider.select((s) => s.settings),
    );
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final semantics = AppTheme.semanticsOf(context);

    if (dash.isLoading &&
        dash.lessonProgress.isEmpty &&
        dash.recentActivities.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Loading offline workspace...'),
            ],
          ),
        ),
      );
    }

    final now = ref.watch(clockProvider)();
    final review = reviewSchedule(dash.attempts);
    final dueCount = dueReviews(review, now).length;

    return AmbientBackground(
      child: RefreshIndicator(
        onRefresh: () => ref.read(homeDashboardProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (dash.dbHealth == DatabaseHealthState.recoveredFromCorruption &&
                dash.dbHealthDetail != null) ...[
              _StatusBanner(
                icon: Icons.warning_amber_rounded,
                background: semantics.warningContainer,
                foreground: colors.onSurface,
                message: dash.dbHealthDetail!,
              ),
              const SizedBox(height: 12),
            ],
            if (dash.errorMessage != null) ...[
              _StatusBanner(
                icon: Icons.error_outline,
                background: colors.errorContainer,
                foreground: colors.onErrorContainer,
                message: dash.errorMessage!,
              ),
              const SizedBox(height: 12),
            ],
            // 1. Welcome Card
            Card(
              color:
                  Theme.of(context).appBarTheme.backgroundColor ??
                  colors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bolt_outlined, color: AppTheme.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'JS First Principles & DOM Lab',
                            style: textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Understand WHY JavaScript behaves as it does—from memory models and closures to live DOM trees. Everything runs offline.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (icon, label) in [
                          (Icons.flag_outlined, dash.currentLevelLabel),
                          (Icons.offline_pin_outlined, 'Offline Ready'),
                        ])
                          Chip(
                            avatar: Icon(icon, size: 18, color: AppTheme.brand),
                            label: Text(label),
                            backgroundColor: Colors.white,
                            labelStyle: const TextStyle(
                              color: AppTheme.brand,
                              fontWeight: FontWeight.w600,
                            ),
                            side: BorderSide.none,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Continue Learning / Welcoming Starting Path
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: dash.lastOpenedLesson == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.explore_outlined,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Your Starting Path',
                                  style: textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Begin with Level 1 Foundations. Each lesson asks you to predict what JavaScript will do, then explains the rule behind the result. You can also write and run your own code in the JS Compiler or answer today’s Daily Challenge.',
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: widget.onOpenLearning,
                                icon: const Icon(Icons.school_outlined),
                                label: const Text('Start Level 1'),
                              ),
                              OutlinedButton.icon(
                                onPressed: widget.onReplayOnboarding,
                                icon: const Icon(Icons.school_outlined),
                                label: const Text('View Method Guide'),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Continue Learning',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${lessonById(dash.lastOpenedLesson!.lessonId)?.title ?? dash.lastOpenedLesson!.lessonId} • '
                            'Mastery ${(dash.lastOpenedLesson!.masteryScore * 100).round()}%',
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: dash.lastOpenedLesson!.masteryScore,
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            onPressed: () => widget.onContinueLearning(
                              dash.lastOpenedLesson!.lessonId,
                            ),
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Continue lesson'),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Progress Overview
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Progress & Mastery', style: textTheme.titleMedium),
                    const SizedBox(height: 12),
                    StatGroup(
                      tileColor: colors.surfaceContainerHighest.withValues(
                        alpha: 0.45,
                      ),
                      iconColor: colors.primary,
                      valueStyle: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      labelStyle: textTheme.bodySmall,
                      items: [
                        StatItem(
                          icon: Icons.check_circle_outline,
                          label: 'Completed',
                          value: '${dash.completedLessonsCount}',
                        ),
                        StatItem(
                          icon: Icons.timelapse_outlined,
                          label: 'In Progress',
                          value: '${dash.inProgressLessonsCount}',
                        ),
                        StatItem(
                          icon: Icons.workspace_premium_outlined,
                          label: 'Avg Mastery',
                          value: '${(dash.averageMastery * 100).round()}%',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Streak and practice
            // Missed questions, brought back on a spaced schedule.
            if (review.isNotEmpty) ...[
              _ReviewCard(
                schedule: review,
                now: now,
                onStart: (questions) async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReviewScreen(questions: questions),
                    ),
                  );
                  await ref.read(homeDashboardProvider.notifier).refresh();
                },
              ),
              const SizedBox(height: 16),
            ],
            _StreakCard(onOpenQuiz: widget.onOpenQuiz),
            const SizedBox(height: 16),

            // 5. Quick Access
            Text('Quick Access', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.onOpenQuiz != null)
                  ActionChip(
                    avatar: const Icon(Icons.quiz_outlined),
                    label: const Text('Quiz'),
                    onPressed: widget.onOpenQuiz,
                  ),
                if (widget.onOpenQa != null)
                  ActionChip(
                    avatar: const Icon(Icons.forum_outlined),
                    label: const Text('Q&A'),
                    onPressed: widget.onOpenQa,
                  ),
                if (widget.onOpenPrograms != null)
                  ActionChip(
                    avatar: const Icon(Icons.integration_instructions_outlined),
                    label: const Text('Programs'),
                    onPressed: widget.onOpenPrograms,
                  ),
                ActionChip(
                  avatar: const Icon(Icons.science_outlined),
                  label: const Text('JS Compiler'),
                  onPressed: widget.onOpenSandboxPrototype,
                ),
                ActionChip(
                  avatar: const Icon(Icons.tune_outlined),
                  label: const Text('Settings'),
                  onPressed: widget.onOpenSettings,
                ),
                ActionChip(
                  avatar: const Icon(Icons.replay_outlined),
                  label: const Text('Onboarding'),
                  onPressed: widget.onReplayOnboarding,
                ),
                ActionChip(
                  avatar: const Icon(Icons.school_outlined),
                  label: const Text('Level 1 Curriculum'),
                  onPressed: widget.onOpenLearning,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 6. Daily Offline Challenge
            if (settings.dailyChallengeEnabled) ...[
              _DailyChallengeCard(
                dash: dash,
                pendingSelection: _pendingSelection,
                onSelectOption: (idx) =>
                    setState(() => _pendingSelection = idx),
                onSubmit: () async {
                  final sel = _pendingSelection;
                  if (sel == null) return;
                  ref.read(engagementProvider.notifier).recordActivity();
                  await ref
                      .read(homeDashboardProvider.notifier)
                      .submitDailyChallenge(sel);
                },
              ),
              const SizedBox(height: 16),
            ],

            // 7. Recommendations
            GlassPanel(
              child: ListTile(
                leading: Icon(Icons.lightbulb_outline, color: colors.primary),
                title: const Text('Recommended Next Step'),
                subtitle: Text(
                  dueCount > 0
                      ? 'Answer the $dueCount missed '
                            '${dueCount == 1 ? 'question' : 'questions'} in '
                            'Review—meeting them again after a gap is what '
                            'makes them stick.'
                      : dash.todayChallengeState == null
                      ? 'Predict today’s "${dash.todayChallenge.topic}" challenge before running code—predicting first builds durable mental models.'
                      : 'Write JavaScript, HTML and CSS and run it offline in the JS Compiler.',
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 8. Recent Activity
            GlassPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent Activity', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (dash.recentActivities.isEmpty)
                    const Text(
                      'No recorded activity yet. Answer today’s Daily Challenge or write some code in the JS Compiler to begin your learning log.',
                    )
                  else
                    for (final act in dash.recentActivities)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.history),
                        title: Text(act.title),
                        subtitle: act.detail.isEmpty ? null : Text(act.detail),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.schedule,
    required this.now,
    required this.onStart,
  });

  final List<ReviewItem> schedule;
  final DateTime now;
  final ValueChanged<List<ReviewQuestion>> onStart;

  String _when(DateTime day) {
    final days = day.difference(DateTime(now.year, now.month, now.day)).inDays;
    return days <= 1 ? 'tomorrow' : 'in $days days';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = dueReviews(schedule, now);
    final weak = weakLessonTitles(schedule);
    final next = nextReviewDay(schedule);
    return Card(
      key: const ValueKey('review-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.replay, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Review', style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (due.isNotEmpty)
              Text(
                '${due.length} ${due.length == 1 ? 'question' : 'questions'} '
                'to review',
                style: theme.textTheme.titleSmall,
              )
            else if (next != null)
              Text('Nothing to review today. Next review ${_when(next)}.'),
            if (weak.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Weak spots: ${weak.join(', ')}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (due.isNotEmpty) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                style: AppTheme.quietButton(theme.colorScheme),
                onPressed: () => onStart([for (final i in due) i.question]),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start review'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends ConsumerWidget {
  const _StreakCard({required this.onOpenQuiz});

  final VoidCallback? onOpenQuiz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(engagementProvider);
    final today = ref.watch(clockProvider)();
    final streak = stats.currentStreak(today);
    final activeToday = stats.activeOn(today);
    final theme = Theme.of(context);
    final message = streak == 0
        ? 'Learn something today to start a streak.'
        : activeToday
        ? 'You practised today. See you tomorrow!'
        : 'Practise today to keep your streak alive.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.local_fire_department,
              size: 40,
              color: streak > 0 ? Colors.deepOrange : theme.disabledColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    streak == 1 ? '1-day streak' : '$streak-day streak',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(message),
                  if (stats.bestStreak > 1)
                    Text(
                      'Best: ${stats.bestStreak} days',
                      style: theme.textTheme.labelMedium,
                    ),
                ],
              ),
            ),
            if (onOpenQuiz != null) ...[
              const SizedBox(width: 8),
              FilledButton.tonal(
                style: AppTheme.quietButton(theme.colorScheme),
                onPressed: onOpenQuiz,
                child: const Text('Quiz'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DailyChallengeCard extends StatelessWidget {
  const _DailyChallengeCard({
    required this.dash,
    required this.pendingSelection,
    required this.onSelectOption,
    required this.onSubmit,
  });

  final HomeDashboardState dash;
  final int? pendingSelection;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final challenge = dash.todayChallenge;
    final saved = dash.todayChallengeState;
    final answered = saved != null;
    final selectedIdx = saved?.selectedOption ?? pendingSelection;
    final semantics = AppTheme.semanticsOf(context);
    final textTheme = Theme.of(context).textTheme;

    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.today_outlined),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Daily Challenge • ${challenge.topic}',
                  style: textTheme.titleMedium,
                ),
              ),
            ],
          ),
          // Below the title, so neither squeezes the other at large text.
          const SizedBox(height: 4),
          Chip(label: Text(challenge.levelLabel)),
          const SizedBox(height: 8),
          ProseText(challenge.prompt, style: textTheme.bodyLarge),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: semantics.codeSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: semantics.codeBorder),
            ),
            child: SelectableText(
              challenge.codeSnippet,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: semantics.codeText,
              ),
            ),
          ),
          const SizedBox(height: 12),
          RadioGroup<int>(
            groupValue: selectedIdx,
            onChanged: (v) {
              if (!answered && v != null) {
                onSelectOption(v);
              }
            },
            child: Column(
              children: [
                for (var i = 0; i < challenge.options.length; i++)
                  RadioListTile<int>(
                    value: i,
                    title: Text(challenge.options[i]),
                    dense: true,
                    enabled: !answered,
                  ),
              ],
            ),
          ),
          if (!answered) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: selectedIdx == null ? null : onSubmit,
              icon: const Icon(Icons.check),
              label: const Text('Check Prediction'),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: saved.answeredCorrectly == true
                    ? semantics.successContainer
                    : semantics.warningContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        saved.answeredCorrectly == true
                            ? Icons.check_circle_outline
                            : Icons.info_outline,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        saved.answeredCorrectly == true
                            ? 'Correct Prediction!'
                            : 'Expected: ${challenge.options[challenge.correctIndex]}',
                        style: textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ProseText(challenge.explanation),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.message,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: TextStyle(color: foreground)),
          ),
        ],
      ),
    );
  }
}
