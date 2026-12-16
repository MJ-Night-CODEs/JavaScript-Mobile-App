import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/lifecycle/autosave_coordinator.dart';
import '../../home/application/home_dashboard_controller.dart';
import '../../home/presentation/home_dashboard_screen.dart';
import '../../learning/data/curriculum_catalog.dart';
import '../../learning/domain/curriculum_models.dart';
import '../../learning/presentation/curriculum_screen.dart';
import '../../learning/presentation/lesson_screen.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../../sandbox_prototype/presentation/prototype_lab_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/presentation/about_privacy_screen.dart';
import '../../settings/presentation/settings_screen.dart';

/// Active Phase 2 destinations. Unbuilt Phase 3–7 screens remain hidden.
enum AppDestination {
  home(0, 'Dashboard', Icons.dashboard_outlined, Icons.dashboard),
  learning(1, 'Curriculum', Icons.school_outlined, Icons.school),
  sandboxPrototype(
    2,
    'Sandbox Prototype',
    Icons.science_outlined,
    Icons.science,
  ),
  settings(3, 'Settings', Icons.settings_outlined, Icons.settings),
  aboutPrivacy(4, 'About & Privacy', Icons.info_outline, Icons.info);

  const AppDestination(this.tabIndex, this.label, this.icon, this.selectedIcon);

  final int tabIndex;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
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
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _selectDestination(AppDestination next) {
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
      ),
      AppDestination.learning => CurriculumScreen(onOpenLesson: _openLesson),
      AppDestination.sandboxPrototype => const PrototypeLabScreen(
        embedded: true,
      ),
      AppDestination.settings => SettingsScreen(
        onReplayOnboarding: () => setState(() => _replayingOnboarding = true),
        onOpenAboutPrivacy: () =>
            _selectDestination(AppDestination.aboutPrivacy),
        onDataChanged: () =>
            ref.read(homeDashboardProvider.notifier).refresh(),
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
            if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
              Navigator.of(context).pop();
            }
            setState(() => _replayingOnboarding = true);
          },
        ),
        body: IndexedStack(
          index: _destination.tabIndex,
          children: [
            for (final destination in AppDestination.values)
              _builtDestinations.contains(destination)
                  ? _buildDestination(destination)
                  : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class _AppNavigationDrawer extends StatelessWidget {
  const _AppNavigationDrawer({
    required this.current,
    required this.completedCount,
    required this.averageMastery,
    required this.themeMode,
    required this.onSelect,
    required this.onCycleTheme,
    required this.onReplayOnboarding,
  });

  final AppDestination current;
  final int completedCount;
  final double averageMastery;
  final ThemeMode themeMode;
  final ValueChanged<AppDestination> onSelect;
  final VoidCallback onCycleTheme;
  final VoidCallback onReplayOnboarding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: colors.primaryContainer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        child: const Icon(Icons.code),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'JS First Principles',
                              style: textTheme.titleMedium?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Offline JS & DOM Lab',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: averageMastery,
                    backgroundColor: colors.surface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$completedCount lessons completed • ${(averageMastery * 100).round()}% mastery',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            ExpansionTile(
              leading: const Icon(Icons.school_outlined),
              title: const Text('Learning'),
              children: [
                _DrawerDestinationTile(
                  destination: AppDestination.learning,
                  current: current,
                  onTap: () => onSelect(AppDestination.learning),
                ),
              ],
            ),
            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home'),
              children: [
                _DrawerDestinationTile(
                  destination: AppDestination.home,
                  current: current,
                  onTap: () => onSelect(AppDestination.home),
                ),
              ],
            ),
            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(Icons.terminal_outlined),
              title: const Text('Practice'),
              children: [
                _DrawerDestinationTile(
                  destination: AppDestination.sandboxPrototype,
                  current: current,
                  onTap: () => onSelect(AppDestination.sandboxPrototype),
                ),
              ],
            ),
            ExpansionTile(
              initiallyExpanded: true,
              leading: const Icon(Icons.info_outline),
              title: const Text('App Information'),
              children: [
                _DrawerDestinationTile(
                  destination: AppDestination.settings,
                  current: current,
                  onTap: () => onSelect(AppDestination.settings),
                ),
                _DrawerDestinationTile(
                  destination: AppDestination.aboutPrivacy,
                  current: current,
                  onTap: () => onSelect(AppDestination.aboutPrivacy),
                ),
                ListTile(
                  leading: const Icon(Icons.replay_outlined),
                  title: const Text('Replay Onboarding'),
                  onTap: onReplayOnboarding,
                ),
              ],
            ),
            const Divider(),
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
          ],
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
      leading: Icon(isSelected ? destination.selectedIcon : destination.icon),
      title: Text(destination.label),
      onTap: onTap,
    );
  }
}
