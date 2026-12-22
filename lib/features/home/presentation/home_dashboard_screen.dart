import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_art.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../../core/widgets/prose_text.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../learning/data/curriculum_catalog.dart';
import '../../learning/domain/curriculum_models.dart';
import '../../review/domain/review_schedule.dart';
import '../../review/presentation/review_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../application/home_dashboard_controller.dart';

/// The Dashboard: a hero with the learner's level, Continue Learning, their
/// progress, the streak, missed questions to review, the Daily Challenge,
/// and shortcuts to the rest of the app. Every figure is the learner's own.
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
    this.onOpenStats,
    this.onOpenInsideJs,
    this.onOpenProjects,
    this.onOpenLevel,
  });

  final VoidCallback onOpenSandboxPrototype;
  final VoidCallback onOpenSettings;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onOpenLearning;
  final ValueChanged<String> onContinueLearning;
  final VoidCallback? onOpenQuiz;
  final VoidCallback? onOpenQa;
  final VoidCallback? onOpenPrograms;
  final VoidCallback? onOpenStats;
  final VoidCallback? onOpenInsideJs;
  final VoidCallback? onOpenProjects;
  final ValueChanged<CurriculumLevel>? onOpenLevel;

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

  /// The highest level the learner has opened a lesson in.
  CurriculumLevel _currentLevel(HomeDashboardState dash) {
    final top = dash.lessonProgress.fold<int>(
      1,
      (a, r) => r.level > a ? r.level : a,
    );
    return CurriculumLevel.values[(top - 1).clamp(
      0,
      CurriculumLevel.values.length - 1,
    )];
  }

  @override
  Widget build(BuildContext context) {
    final dash = ref.watch(homeDashboardProvider);
    final settings = ref.watch(
      settingsControllerProvider.select((s) => s.settings),
    );
    final colors = Theme.of(context).colorScheme;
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
    final level = _currentLevel(dash);
    var order = 0;
    Widget enter(Widget child) => Entrance(index: order++, child: child);

    final banners = [
      if (dash.dbHealth == DatabaseHealthState.recoveredFromCorruption &&
          dash.dbHealthDetail != null)
        _StatusBanner(
          icon: Icons.warning_amber_rounded,
          background: semantics.warningContainer,
          foreground: colors.onSurface,
          message: dash.dbHealthDetail!,
        ),
      if (dash.errorMessage != null)
        _StatusBanner(
          icon: Icons.error_outline,
          background: colors.errorContainer,
          foreground: colors.onErrorContainer,
          message: dash.errorMessage!,
        ),
    ];

    final hero = enter(
      _HeroCard(
        levelLabel: level.title.replaceFirst('JavaScript', 'JS'),
        onOpenLevel: widget.onOpenLevel == null
            ? widget.onOpenLearning
            : () => widget.onOpenLevel!(level),
      ),
    );
    final continueCard = enter(
      _ContinueCard(
        dash: dash,
        onContinue: widget.onContinueLearning,
        onStart: widget.onOpenLearning,
        onGuide: widget.onReplayOnboarding,
      ),
    );
    final progress = enter(
      _ProgressSection(dash: dash, onOpenStats: widget.onOpenStats),
    );
    final streak = enter(_StreakCard(onOpenQuiz: widget.onOpenQuiz));
    final reviewCard = review.isEmpty
        ? null
        : enter(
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
          );
    final challenge = settings.dailyChallengeEnabled
        ? enter(
            _DailyChallengeCard(
              dash: dash,
              pendingSelection: _pendingSelection,
              onSelectOption: (idx) => setState(() => _pendingSelection = idx),
              onSubmit: () async {
                final sel = _pendingSelection;
                if (sel == null) return;
                ref.read(engagementProvider.notifier).recordActivity();
                await ref
                    .read(homeDashboardProvider.notifier)
                    .submitDailyChallenge(sel);
              },
            ),
          )
        : null;
    final explore = enter(
      _ExploreSection(
        tiles: [
          if (widget.onOpenInsideJs != null)
            _tile(
              Icons.memory_rounded,
              'Inside JS',
              'Watch the engine step by step',
              const Color(0xFF0F766E),
              widget.onOpenInsideJs!,
            ),
          _tile(
            Icons.code_rounded,
            'JS Compiler',
            'Write and run code offline',
            LabColors.emeraldDeep,
            widget.onOpenSandboxPrototype,
          ),
          if (widget.onOpenProjects != null)
            _tile(
              Icons.construction_rounded,
              'Projects',
              'Build an app step by step',
              LabColors.violet,
              widget.onOpenProjects!,
            ),
          if (widget.onOpenPrograms != null)
            _tile(
              Icons.integration_instructions_rounded,
              'Programs',
              'Read and remix examples',
              LabColors.blue,
              widget.onOpenPrograms!,
            ),
          if (widget.onOpenQa != null)
            _tile(
              Icons.forum_rounded,
              'Q&A',
              'Common questions answered',
              const Color(0xFF0369A1),
              widget.onOpenQa!,
            ),
          _tile(
            Icons.auto_stories_rounded,
            'Method guide',
            'How lessons teach',
            const Color(0xFF475569),
            widget.onReplayOnboarding,
          ),
        ],
      ),
    );

    const gap = SizedBox(height: 18);
    return AmbientBackground(
      headerFade: true,
      child: RefreshIndicator(
        onRefresh: () => ref.read(homeDashboardProvider.notifier).refresh(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth >= 900;
            final side = (constraints.maxWidth - 1120) / 2;
            final padding = EdgeInsets.fromLTRB(
              16 + (side > 0 ? side : 0),
              12,
              16 + (side > 0 ? side : 0),
              24,
            );
            final first = [continueCard, gap, progress];
            final second = [
              streak,
              if (reviewCard != null) ...[gap, reviewCard],
            ];
            return ListView(
              padding: padding,
              children: [
                for (final banner in banners) ...[
                  banner,
                  const SizedBox(height: 12),
                ],
                hero,
                gap,
                if (twoColumns)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Column(children: first)),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          children: [
                            ...second,
                            if (challenge != null) ...[gap, challenge],
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  ...first,
                  gap,
                  ...second,
                  if (challenge != null) ...[gap, challenge],
                ],
                gap,
                explore,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.levelLabel, required this.onOpenLevel});

  final String levelLabel;
  final VoidCallback onOpenLevel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final largeText = usesLargeText(context);
    final body = text.bodyLarge?.copyWith(
      color: const Color(0xFFE3ECF2),
      height: 1.45,
    );
    final heading = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.16),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            color: LabColors.lime,
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'JS First Principles & DOM Lab',
              style: text.headlineSmall?.copyWith(
                color: Colors.white,
                height: 1.15,
              ),
            ),
          ),
        ),
      ],
    );
    final description = Text.rich(
      TextSpan(
        style: body,
        children: const [
          TextSpan(text: 'Understand '),
          TextSpan(
            text: 'WHY',
            style: TextStyle(
              color: LabColors.lime,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(
            text:
                ' JavaScript behaves as it does — from memory models and '
                'closures to live DOM trees. Everything runs ',
          ),
          TextSpan(
            text: 'offline',
            style: TextStyle(
              color: LabColors.mint,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(text: '.'),
        ],
      ),
    );
    final offline = Semantics(
      label: 'Offline ready: every lesson works without the internet',
      excludeSemantics: true,
      // A status, not a button, so it can be smaller than a tap target.
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              'Offline Ready',
              style: text.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
    final actions = Wrap(
      spacing: 8,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        GradientButton(
          label: levelLabel,
          onPressed: onOpenLevel,
          compact: true,
        ),
        offline,
      ],
    );
    return LabCard(
      gradient: LabColors.heroGradient,
      borderColor: LabColors.mint.withValues(alpha: 0.45),
      padding: const EdgeInsets.fromLTRB(16, 20, 12, 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Wide: the picture stands beside all the text. Phone: it sits
          // beside the description, as in the mock-up. Very narrow or large
          // text: no picture, so the words keep their room.
          if (width >= 520 && !largeText) {
            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      const SizedBox(height: 14),
                      description,
                      const SizedBox(height: 18),
                      actions,
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                const CodeWindowArt(size: 170),
              ],
            );
          }
          final art = width >= 330 && !largeText;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: 14),
              if (art)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: description),
                    const SizedBox(width: 6),
                    const CodeWindowArt(size: 104),
                  ],
                )
              else
                description,
              const SizedBox(height: 18),
              actions,
            ],
          );
        },
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.dash,
    required this.onContinue,
    required this.onStart,
    required this.onGuide,
  });

  final HomeDashboardState dash;
  final ValueChanged<String> onContinue;
  final VoidCallback onStart;
  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final last = dash.lastOpenedLesson;
    final mastery = last == null ? 0 : (last.masteryScore * 100).round();
    final heading = Row(
      children: [
        Icon(
          Icons.track_changes_rounded,
          color: theme.colorScheme.primary,
          size: 30,
        ),
        const SizedBox(width: 10),
        // The pill moves under the title when the two do not fit a line.
        Expanded(
          child: Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Semantics(
                header: true,
                child: Text(
                  last == null ? 'Your Starting Path' : 'Continue Learning',
                  style: text.titleLarge,
                ),
              ),
              if (last != null) LabPill(label: 'Mastery • $mastery%'),
            ],
          ),
        ),
      ],
    );
    final Widget body;
    if (last == null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Begin with Level 1 Foundations. Each lesson asks you to predict '
            'what JavaScript will do, then explains the rule behind the '
            'result.',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              GradientButton(label: 'Start Level 1', onPressed: onStart),
              OutlinedButton.icon(
                onPressed: onGuide,
                icon: const Icon(Icons.auto_stories_outlined),
                label: const Text('View Method Guide'),
              ),
            ],
          ),
        ],
      );
    } else {
      final title = lessonById(last.lessonId)?.title ?? last.lessonId;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium?.copyWith(fontSize: 17)),
          const SizedBox(height: 12),
          AnimatedBar(
            value: last.masteryScore,
            height: 12,
            semanticsLabel: 'Mastery of $title',
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: 'Continue Lesson',
            onPressed: () => onContinue(last.lessonId),
          ),
        ],
      );
    }
    return LabCard(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final art =
              constraints.maxWidth >= 300 &&
              last != null &&
              !usesLargeText(context);
          final artWidth = constraints.maxWidth >= 420 ? 118.0 : 92.0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              const SizedBox(height: 14),
              if (art)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: body),
                    const SizedBox(width: 8),
                    LaptopArt(width: artWidth),
                  ],
                )
              else
                body,
            ],
          );
        },
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.dash, required this.onOpenStats});

  final HomeDashboardState dash;
  final VoidCallback? onOpenStats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final mastery = (dash.averageMastery * 100).round();
    final stats = [
      (
        Icons.check_circle_outline_rounded,
        dash.completedLessonsCount,
        '',
        'Completed',
        LabColors.emerald,
        const Color(0xFFE3F7EE),
      ),
      (
        Icons.schedule_rounded,
        dash.inProgressLessonsCount,
        '',
        'In Progress',
        LabColors.blue,
        const Color(0xFFE4EDFC),
      ),
      (
        Icons.star_outline_rounded,
        mastery,
        '%',
        'Avg Mastery',
        LabColors.violet,
        const Color(0xFFECE8FC),
      ),
    ];
    Widget tile((IconData, int, String, String, Color, Color) s) {
      final (icon, value, suffix, label, accent, tint) = s;
      final ink = dark ? Color.lerp(accent, Colors.white, 0.35)! : accent;
      return LabCard(
        onTap: onOpenStats,
        semanticLabel: '$label: $value$suffix',
        padding: EdgeInsets.zero,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? [accent.withValues(alpha: 0.10), accent.withValues(alpha: 0.22)]
              : [Colors.white, tint],
        ),
        child: ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: StatWave(
                    color: accent.withValues(alpha: dark ? 0.22 : 0.16),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 18, 8, 22),
                  child: Column(
                    children: [
                      Icon(icon, color: ink, size: 32),
                      const SizedBox(height: 8),
                      CountUpText(
                        value: value,
                        suffix: suffix,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final stack = usesLargeText(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Your Progress',
          icon: Icons.bar_chart_rounded,
          trailing: onOpenStats == null
              ? null
              : TextButton(
                  onPressed: onOpenStats,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Keep going!'),
                      SizedBox(width: 4),
                      Icon(Icons.rocket_launch_rounded, size: 18),
                    ],
                  ),
                ),
        ),
        if (stack)
          for (final s in stats) ...[tile(s), const SizedBox(height: 10)]
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, s) in stats.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: tile(s)),
              ],
            ],
          ),
      ],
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
    final text = Theme.of(context).textTheme;
    final message = streak == 0
        ? 'Learn something today to start a streak.'
        : activeToday
        ? 'You practised today. See you tomorrow!'
        : 'Practise today to keep your streak alive.';
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          streak == 1 ? '1-day streak' : '$streak-day streak',
          style: text.titleLarge?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 2),
        Text(
          message,
          style: text.bodyMedium?.copyWith(color: const Color(0xFFD9D5F5)),
        ),
        if (stats.bestStreak > 1)
          Text(
            'Best: ${stats.bestStreak} days',
            style: text.labelMedium?.copyWith(color: const Color(0xFFBDB6EE)),
          ),
      ],
    );
    final quiz = onOpenQuiz == null
        ? null
        : OutlinedButton(
            onPressed: onOpenQuiz,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
              backgroundColor: Colors.white.withValues(alpha: 0.06),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Quiz'),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          );
    return LabCard(
      gradient: LabColors.streakGradient,
      borderColor: const Color(0xFF6D5BD0).withValues(alpha: 0.6),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FlameArt(size: 54, lit: streak > 0),
              const SizedBox(width: 12),
              Expanded(child: words),
              if (quiz != null && !usesLargeText(context)) ...[
                const SizedBox(width: 8),
                quiz,
              ],
            ],
          ),
          if (quiz != null && usesLargeText(context)) ...[
            const SizedBox(height: 12),
            quiz,
          ],
        ],
      ),
    );
  }
}

typedef _ExploreTile = (IconData, String, String, Color, VoidCallback);

_ExploreTile _tile(
  IconData icon,
  String title,
  String hint,
  Color color,
  VoidCallback onTap,
) => (icon, title, hint, color, onTap);

class _ExploreSection extends StatelessWidget {
  const _ExploreSection({required this.tiles});

  final List<_ExploreTile> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Explore', icon: Icons.explore_rounded),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720
                ? 3
                : constraints.maxWidth >= 340 && !usesLargeText(context)
                ? 2
                : 1;
            final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (icon, title, hint, color, onTap) in tiles)
                  SizedBox(
                    width: width,
                    child: LabCard(
                      onTap: onTap,
                      semanticLabel: '$title. $hint',
                      padding: const EdgeInsets.all(14),
                      child: ExcludeSemantics(
                        child: Row(
                          children: [
                            IconTile(
                              icon: icon,
                              color: dark
                                  ? Color.lerp(color, Colors.white, 0.4)!
                                  : color,
                              size: 42,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    hint,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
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
    return LabCard(
      key: const ValueKey('review-card'),
      child: Padding(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconTile(
                  icon: Icons.replay_rounded,
                  color: theme.colorScheme.primary,
                  size: 40,
                ),
                const SizedBox(width: 4),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Review', style: theme.textTheme.titleLarge),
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

    return LabCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: Icons.today_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 40,
              ),
              const SizedBox(width: 12),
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
                  ChoiceTile<int>(
                    value: i,
                    title: Text(challenge.options[i]),
                    enabled: !answered,
                  ),
              ],
            ),
          ),
          if (!answered) ...[
            const SizedBox(height: 8),
            GradientButton(
              label: 'Check Prediction',
              icon: Icons.check_rounded,
              trailing: false,
              onPressed: selectedIdx == null ? null : onSubmit,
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
        borderRadius: BorderRadius.circular(18),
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
