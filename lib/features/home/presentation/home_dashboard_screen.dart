import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../learning/data/curriculum_catalog.dart';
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
  });

  final VoidCallback onOpenSandboxPrototype;
  final VoidCallback onOpenSettings;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onOpenLearning;
  final ValueChanged<String> onContinueLearning;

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

    return RefreshIndicator(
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
                Theme.of(context).appBarTheme.backgroundColor ?? colors.primary,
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
                      Icon(Icons.bolt_outlined, color: Colors.white),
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
                    style: textTheme.bodyMedium?.copyWith(color: Colors.white),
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
                            Icon(Icons.explore_outlined, color: colors.primary),
                            const SizedBox(width: 8),
                            Text(
                              'Your Starting Path',
                              style: textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Begin with Level 1 Foundations. Each lesson asks you to predict what JavaScript will do, then explains the rule behind the result. You can also explore the sandbox prototype or answer today’s Daily Challenge.',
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
                        Text('Continue Learning', style: textTheme.titleMedium),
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
                  Row(
                    children: [
                      Expanded(
                        child: _MetricTile(
                          icon: Icons.check_circle_outline,
                          label: 'Completed',
                          value: '${dash.completedLessonsCount}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricTile(
                          icon: Icons.timelapse_outlined,
                          label: 'In Progress',
                          value: '${dash.inProgressLessonsCount}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MetricTile(
                          icon: Icons.workspace_premium_outlined,
                          label: 'Avg Mastery',
                          value: '${(dash.averageMastery * 100).round()}%',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Quick Access (Only real working Phase 2 destinations)
          Text('Quick Access', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.science_outlined),
                label: const Text('Sandbox Prototype'),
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

          // 5. Daily Offline Challenge
          if (settings.dailyChallengeEnabled) ...[
            _DailyChallengeCard(
              dash: dash,
              pendingSelection: _pendingSelection,
              onSelectOption: (idx) => setState(() => _pendingSelection = idx),
              onSubmit: () async {
                final sel = _pendingSelection;
                if (sel == null) return;
                await ref
                    .read(homeDashboardProvider.notifier)
                    .submitDailyChallenge(sel);
              },
            ),
            const SizedBox(height: 16),
          ],

          // 6. Recommendations
          Card(
            child: ListTile(
              leading: Icon(Icons.lightbulb_outline, color: colors.primary),
              title: const Text('Recommended Next Step'),
              subtitle: Text(
                dash.todayChallengeState == null
                    ? 'Predict today’s "${dash.todayChallenge.topic}" challenge before running code—predicting first builds durable mental models.'
                    : 'Test ES Module relative imports and infinite-loop watchdog recovery inside the Sandbox Prototype.',
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 7. Recent Activity
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Recent Activity', style: textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (dash.recentActivities.isEmpty)
                    const Text(
                      'No recorded activity yet. Answer today’s Daily Challenge or explore the Sandbox Prototype to begin your learning log.',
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
          ),
        ],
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

    return Card(
      child: Padding(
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
                Chip(label: Text(challenge.levelLabel)),
              ],
            ),
            const SizedBox(height: 8),
            Text(challenge.prompt, style: textTheme.bodyLarge),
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
                    Text(challenge.explanation),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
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
