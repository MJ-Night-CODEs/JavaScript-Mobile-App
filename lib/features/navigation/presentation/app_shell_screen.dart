import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/lifecycle/autosave_coordinator.dart';
import '../../app_actions/presentation/app_action_handlers.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../feedback/presentation/feedback_screen.dart';
import '../../home/application/home_dashboard_controller.dart';
import '../../home/presentation/home_dashboard_screen.dart';
import '../../learning/data/curriculum_catalog.dart';
import '../../learning/domain/curriculum_models.dart';
import '../../learning/presentation/curriculum_screen.dart';
import '../../learning/presentation/lesson_screen.dart';
import '../../monetization/application/ads_controller.dart';
import '../../monetization/application/premium_controller.dart';
import '../../monetization/presentation/ad_banner_slot.dart';
import '../../monetization/presentation/go_pro_screen.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../programs/presentation/programs_screen.dart';
import '../../qa/presentation/qa_screen.dart';
import '../../quiz/presentation/quiz_home_screen.dart';
import '../../sandbox_prototype/application/compiler_launch.dart';
import '../../sandbox_prototype/presentation/prototype_lab_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/presentation/about_privacy_screen.dart';
import '../../settings/presentation/settings_screen.dart';

/// Top-level screens, in IndexedStack order.
enum AppDestination {
  home(
    'Dashboard',
    Icons.dashboard_outlined,
    Icons.dashboard,
    showsBanner: true,
  ),
  learning(
    'Curriculum',
    Icons.school_outlined,
    Icons.school,
    showsBanner: true,
  ),
  sandboxPrototype('JS Compiler', Icons.code, Icons.code),
  quiz('Quiz', Icons.quiz_outlined, Icons.quiz, showsBanner: true),
  qa('Q&A', Icons.forum_outlined, Icons.forum, showsBanner: true),
  programs(
    'Programs',
    Icons.integration_instructions_outlined,
    Icons.integration_instructions,
    showsBanner: true,
  ),
  settings('Settings', Icons.settings_outlined, Icons.settings),
  aboutPrivacy('About & Privacy', Icons.info_outline, Icons.info);

  const AppDestination(
    this.label,
    this.icon,
    this.selectedIcon, {
    this.showsBanner = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Browsing screens may show a small banner ad (never lessons, the
  /// compiler or settings).
  final bool showsBanner;

  int get tabIndex => index;
}

/// Top-level Material 3 shell providing the expandable Navigation Drawer,
/// toolbar theme toggle, state preservation, onboarding gate, and back routing.
class AppShellScreen extends ConsumerStatefulWidget {
  const AppShellScreen({super.key});

  @override
  ConsumerState<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends ConsumerState<AppShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AppLifecycleListener _lifecycleListener;
  AppDestination _destination = AppDestination.home;
  bool _replayingOnboarding = false;

  /// Destinations built so far. Tabs are created the first time they are
  /// shown and then kept alive by the IndexedStack, so cold start only pays for
  /// the dashboard instead of every screen at once.
  final Set<AppDestination> _builtDestinations = {AppDestination.home};

  /// The sandbox owns a native WebView renderer process and a loopback server.
  /// It is mounted on first need (opening the sandbox or a lesson) rather than
  /// during app launch, which is the slowest part of startup on older phones.
  bool get _sandboxMounted =>
      _builtDestinations.contains(AppDestination.sandboxPrototype);

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onInactive: _flushAutosave,
      onPause: _flushAutosave,
      onDetach: _flushAutosave,
    );
    Future.microtask(
      () => ref.read(settingsControllerProvider.notifier).initialize(),
    );
    // Streak and quiz stats are needed by the drawer header straight away.
    Future.microtask(() => ref.read(engagementProvider.notifier).initialize());
  }

  bool _servicesStarted = false;
  Timer? _servicesTimer;

  /// Pro status, consent and ads start shortly after the main screen first
  /// appears: never during onboarding, and never ahead of the dashboard.
  void _startServicesOnce() {
    if (_servicesStarted) return;
    _servicesStarted = true;
    _servicesTimer = Timer(const Duration(milliseconds: 800), () async {
      if (!mounted) return;
      final premium = ref.read(premiumProvider.notifier);
      unawaited(premium.initialize());
      await premium.statusKnown;
      if (!mounted) return;
      await ref.read(adsProvider.notifier).start();
    });
  }

  /// Programs and Q&A send code to the JS Compiler: switch to it and close
  /// any detail pages on top of the shell.
  Future<void> _onCompilerLaunch(CompilerLaunchRequest request) async {
    Navigator.of(context).popUntil((route) => route.isFirst);
    await _ensureSandboxMounted();
    if (!mounted) return;
    _selectDestination(AppDestination.sandboxPrototype);
  }

  void _closeDrawer() {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  void _openGoPro() {
    _closeDrawer();
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const GoProScreen()));
  }

  void _openFeedback() {
    _closeDrawer();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const FeedbackScreen()),
    );
  }

  void _drawerAction(Future<void> Function(BuildContext) action) {
    _closeDrawer();
    unawaited(action(context));
  }

  void _flushAutosave() {
    unawaited(ref.read(autosaveCoordinatorProvider).flushAll());
  }

  /// Mounts the hidden sandbox host while the shell is still on screen so its
  /// WebView can be laid out and attached before a lesson route covers it.
  Future<void> _ensureSandboxMounted() async {
    if (_sandboxMounted) return;
    setState(() => _builtDestinations.add(AppDestination.sandboxPrototype));
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _openLesson(Lesson lesson) async {
    await _ensureSandboxMounted();
    if (!mounted) return;
    ref.read(engagementProvider.notifier).recordActivity();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: lesson)),
    );
    if (mounted) {
      await ref.read(homeDashboardProvider.notifier).refresh();
    }
  }

  void _continueLesson(String lessonId) {
    final lesson = lessonById(lessonId);
    if (lesson != null) unawaited(_openLesson(lesson));
  }

  @override
  void dispose() {
    _servicesTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _selectDestination(AppDestination next) {
    if (_destination == AppDestination.sandboxPrototype &&
        next != AppDestination.sandboxPrototype) {
      // The compiler's Undo message belongs to the compiler. Only leaving
      // it hides messages: arriving there must keep the one it just showed.
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    }
    setState(() {
      _destination = next;
      _builtDestinations.add(next);
    });
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildDestination(AppDestination destination) {
    return switch (destination) {
      AppDestination.home => HomeDashboardScreen(
        onOpenSandboxPrototype: () =>
            _selectDestination(AppDestination.sandboxPrototype),
        onOpenSettings: () => _selectDestination(AppDestination.settings),
        onReplayOnboarding: () => setState(() => _replayingOnboarding = true),
        onOpenLearning: () => _selectDestination(AppDestination.learning),
        onContinueLearning: _continueLesson,
        onOpenQuiz: () => _selectDestination(AppDestination.quiz),
        onOpenQa: () => _selectDestination(AppDestination.qa),
        onOpenPrograms: () => _selectDestination(AppDestination.programs),
      ),
      AppDestination.learning => CurriculumScreen(onOpenLesson: _openLesson),
      AppDestination.quiz => const QuizHomeScreen(),
      AppDestination.qa => const QaScreen(),
      AppDestination.programs => const ProgramsScreen(),
      AppDestination.sandboxPrototype => const PrototypeLabScreen(
        embedded: true,
      ),
      AppDestination.settings => SettingsScreen(
        onReplayOnboarding: () => setState(() => _replayingOnboarding = true),
        onOpenAboutPrivacy: () =>
            _selectDestination(AppDestination.aboutPrivacy),
        onDataChanged: () => ref.read(homeDashboardProvider.notifier).refresh(),
      ),
      AppDestination.aboutPrivacy => const AboutPrivacyScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = ref.watch(settingsControllerProvider);
    final dashState = ref.watch(homeDashboardProvider);

    if (!settingsState.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!settingsState.settings.onboardingCompleted || _replayingOnboarding) {
      return OnboardingScreen(
        onFinished: () => setState(() => _replayingOnboarding = false),
      );
    }

    ref.listen(compilerLaunchProvider, (_, request) {
      if (request != null) unawaited(_onCompilerLaunch(request));
    });
    _startServicesOnce();
    final adsReady = ref.watch(adsProvider.select((s) => s.ready));

    final themeMode = settingsState.settings.themeMode;
    final themeIcon = switch (themeMode) {
      ThemeMode.system => Icons.brightness_auto,
      ThemeMode.light => Icons.light_mode,
      ThemeMode.dark => Icons.dark_mode,
    };
    final themeLabel = switch (themeMode) {
      ThemeMode.system => 'Theme: Follow System',
      ThemeMode.light => 'Theme: Light',
      ThemeMode.dark => 'Theme: Dark',
    };

    return PopScope(
      canPop:
          _destination == AppDestination.home &&
          !(_scaffoldKey.currentState?.isDrawerOpen ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
          Navigator.of(context).pop();
          return;
        }
        if (_destination != AppDestination.home) {
          _selectDestination(AppDestination.home);
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(_destination.label),
          actions: [
            IconButton(
              tooltip: themeLabel,
              icon: Icon(themeIcon),
              onPressed: () => ref
                  .read(settingsControllerProvider.notifier)
                  .cycleThemeMode(),
            ),
          ],
        ),
        drawer: _AppNavigationDrawer(
          current: _destination,
          completedCount: dashState.completedLessonsCount,
          averageMastery: dashState.averageMastery,
          themeMode: themeMode,
          onSelect: _selectDestination,
          onCycleTheme: () =>
              ref.read(settingsControllerProvider.notifier).cycleThemeMode(),
          onReplayOnboarding: () {
            _closeDrawer();
            setState(() => _replayingOnboarding = true);
          },
          onGoPro: _openGoPro,
          onRate: () => _drawerAction((c) => AppActionHandlers.rate(c, ref)),
          onFeedback: _openFeedback,
          onShare: () => _drawerAction((_) => AppActionHandlers.share(ref)),
          onMoreApps: () =>
              _drawerAction((c) => AppActionHandlers.moreApps(c, ref)),
          onCheckUpdates: () =>
              _drawerAction((c) => AppActionHandlers.checkForUpdates(c, ref)),
        ),
        body: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: _destination.tabIndex,
                children: [
                  for (final destination in AppDestination.values)
                    _builtDestinations.contains(destination)
                        ? _buildDestination(destination)
                        : const SizedBox.shrink(),
                ],
              ),
            ),
            // Kept alive while hidden so switching tabs does not request a
            // new ad every time.
            if (adsReady)
              Offstage(
                offstage: !_destination.showsBanner,
                child: const AdBannerSlot(),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppNavigationDrawer extends ConsumerWidget {
  const _AppNavigationDrawer({
    required this.current,
    required this.completedCount,
    required this.averageMastery,
    required this.themeMode,
    required this.onSelect,
    required this.onCycleTheme,
    required this.onReplayOnboarding,
    required this.onGoPro,
    required this.onRate,
    required this.onFeedback,
    required this.onShare,
    required this.onMoreApps,
    required this.onCheckUpdates,
  });

  final AppDestination current;
  final int completedCount;
  final double averageMastery;
  final ThemeMode themeMode;
  final ValueChanged<AppDestination> onSelect;
  final VoidCallback onCycleTheme;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onGoPro;
  final VoidCallback onRate;
  final VoidCallback onFeedback;
  final VoidCallback onShare;
  final VoidCallback onMoreApps;
  final VoidCallback onCheckUpdates;

  static const _learn = [
    AppDestination.home,
    AppDestination.learning,
    AppDestination.sandboxPrototype,
  ];
  static const _practice = [
    AppDestination.quiz,
    AppDestination.qa,
    AppDestination.programs,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final headerColor =
        theme.appBarTheme.backgroundColor ?? theme.colorScheme.primary;
    final isPro = ref.watch(premiumProvider.select((s) => s.isPremium));
    final today = ref.watch(clockProvider)();
    final streak = ref.watch(
      engagementProvider.select((s) => s.currentStreak(today)),
    );

    final actionStyle = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    Widget tile(AppDestination destination) => _DrawerDestinationTile(
      destination: destination,
      current: current,
      onTap: () => onSelect(destination),
    );

    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  color: headerColor,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.paddingOf(context).top + 20,
                    16,
                    16,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'JS',
                          style: textTheme.titleLarge?.copyWith(
                            color: headerColor,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              'JS First Principles',
                              textAlign: TextAlign.center,
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (isPro) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'PRO',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Offline JS & DOM Lab',
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: averageMastery,
                          minHeight: 6,
                          color: Colors.white,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              '$completedCount lessons • ${(averageMastery * 100).round()}% mastery',
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.local_fire_department,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  streak == 1 ? '1 day' : '$streak days',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const _DrawerSection('Learn'),
                for (final destination in _learn) tile(destination),
                const _DrawerSection('Practice'),
                for (final destination in _practice) tile(destination),
                const _DrawerSection('Support the app'),
                ListTile(
                  leading: Icon(
                    isPro ? Icons.workspace_premium : Icons.block,
                    color: Colors.amber.shade800,
                  ),
                  titleTextStyle: actionStyle,
                  title: Text(isPro ? 'JS Lab Pro' : 'Remove ads'),
                  subtitle: Text(
                    isPro ? 'Thank you for your support!' : 'One-time purchase',
                  ),
                  onTap: onGoPro,
                ),
                ListTile(
                  leading: const Icon(Icons.star_rate_outlined),
                  titleTextStyle: actionStyle,
                  title: const Text('Rate the app'),
                  onTap: onRate,
                ),
                ListTile(
                  leading: const Icon(Icons.feedback_outlined),
                  titleTextStyle: actionStyle,
                  title: const Text('Send feedback'),
                  onTap: onFeedback,
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  titleTextStyle: actionStyle,
                  title: const Text('Share with friends'),
                  onTap: onShare,
                ),
                ListTile(
                  leading: const Icon(Icons.apps),
                  titleTextStyle: actionStyle,
                  title: const Text('More apps'),
                  onTap: onMoreApps,
                ),
                const _DrawerSection('App'),
                ListTile(
                  leading: const Icon(Icons.system_update_outlined),
                  titleTextStyle: actionStyle,
                  title: const Text('Check for updates'),
                  onTap: onCheckUpdates,
                ),
                tile(AppDestination.settings),
                tile(AppDestination.aboutPrivacy),
                ListTile(
                  leading: const Icon(Icons.replay_outlined),
                  titleTextStyle: actionStyle,
                  title: const Text('Replay Onboarding'),
                  onTap: onReplayOnboarding,
                ),
                ListTile(
                  leading: Icon(switch (themeMode) {
                    ThemeMode.system => Icons.brightness_auto,
                    ThemeMode.light => Icons.light_mode,
                    ThemeMode.dark => Icons.dark_mode,
                  }),
                  title: Text(
                    'Theme: ${switch (themeMode) {
                      ThemeMode.system => 'System',
                      ThemeMode.light => 'Light',
                      ThemeMode.dark => 'Dark',
                    }}',
                  ),
                  subtitle: const Text('Tap to cycle Light / Dark / System'),
                  onTap: onCycleTheme,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Lessons work offline • Progress stays on this device',
                  style: textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerSection extends StatelessWidget {
  const _DrawerSection(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _DrawerDestinationTile extends StatelessWidget {
  const _DrawerDestinationTile({
    required this.destination,
    required this.current,
    required this.onTap,
  });

  final AppDestination destination;
  final AppDestination current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = destination == current;
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      selected: isSelected,
      selectedTileColor: colors.secondaryContainer,
      selectedColor: colors.onSecondaryContainer,
      minVerticalPadding: 10,
      titleTextStyle: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w600),
      leading: Icon(isSelected ? destination.selectedIcon : destination.icon),
      title: Text(destination.label),
      onTap: onTap,
    );
  }
}
