import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../guided_projects/presentation/guided_projects_screen.dart';
import '../../inside_js/presentation/inside_js_screen.dart';
import '../../../core/lifecycle/autosave_coordinator.dart';
import '../../app_actions/presentation/app_action_handlers.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../feedback/presentation/feedback_screen.dart';
import '../../home/application/home_dashboard_controller.dart';
import '../../home/presentation/home_dashboard_screen.dart';
import '../../learning/application/curriculum_request.dart';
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
import '../../stats/presentation/stats_screen.dart';
import '../domain/app_destination.dart';
import 'glass/glass_backdrop.dart';
import 'glass/glass_style.dart';
import 'glass_sidebar_panel.dart';
import 'glass_sidebar_rail.dart';
import 'lab_chrome.dart';

/// Top-level Material 3 shell providing the glass sidebar (a drawer on phones,
/// an expanding icon bar on wide screens),
/// toolbar theme toggle, state preservation, onboarding gate, and back routing.
class AppShellScreen extends ConsumerStatefulWidget {
  const AppShellScreen({super.key});

  @override
  ConsumerState<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends ConsumerState<AppShellScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _pageKey = GlobalKey();
  late final AppLifecycleListener _lifecycleListener;
  AppDestination _destination = AppDestination.home;
  bool _replayingOnboarding = false;

  /// Screens at least this wide get the icon bar instead of the drawer.
  static const double _wideBreakpoint = 600;

  bool _drawerOpen = false;
  bool _levelsOpen = false;

  /// Fades the new page in when the learner switches pages.
  late final AnimationController _pageFade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );

  /// Present while the icon bar is expanded, so Back collapses it.
  LocalHistoryEntry? _expandedEntry;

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

  void _closeSidebar() {
    _scaffoldKey.currentState?.closeDrawer();
    _expandedEntry?.remove();
  }

  void _setExpanded(bool expanded) {
    if (!expanded) {
      _expandedEntry?.remove();
      return;
    }
    if (_expandedEntry != null) return;
    final entry = LocalHistoryEntry(
      // The panel has its own close button; no back arrow in the app bar.
      impliesAppBarDismissal: false,
      onRemove: () {
        _expandedEntry = null;
        if (mounted) setState(() {});
      },
    );
    setState(() => _expandedEntry = entry);
    ModalRoute.of(context)?.addLocalHistoryEntry(entry);
  }

  void _openLevel(CurriculumLevel level) {
    ref.read(curriculumRequestProvider.notifier).openLevel(level);
    _selectDestination(AppDestination.learning);
  }

  void _openLessonSearch() {
    ref.read(curriculumRequestProvider.notifier).openSearch();
    _selectDestination(AppDestination.learning);
  }

  void _openGoPro() {
    _closeSidebar();
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const GoProScreen()));
  }

  void _openFeedback() {
    _closeSidebar();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const FeedbackScreen()),
    );
  }

  void _sidebarAction(Future<void> Function(BuildContext) action) {
    _closeSidebar();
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
    _pageFade.dispose();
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
    // The compiler hosts a native WebView, which is costly to fade.
    final involvesCompiler =
        next == AppDestination.sandboxPrototype ||
        _destination == AppDestination.sandboxPrototype;
    if (next != _destination && !involvesCompiler && !reduceMotion(context)) {
      _pageFade.forward(from: 0);
    } else {
      _pageFade.value = 1;
    }
    setState(() {
      _destination = next;
      _builtDestinations.add(next);
      _navHidden = false;
    });
    _closeSidebar();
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
        onOpenStats: () => _selectDestination(AppDestination.stats),
        onOpenInsideJs: () => _selectDestination(AppDestination.insideJs),
        onOpenProjects: () => _selectDestination(AppDestination.projects),
        onOpenLevel: _openLevel,
      ),
      AppDestination.learning => CurriculumScreen(onOpenLesson: _openLesson),
      AppDestination.stats => StatsScreen(
        onOpenLevel: _openLevel,
        onOpenQuiz: () => _selectDestination(AppDestination.quiz),
      ),
      AppDestination.insideJs => const InsideJsScreen(),
      AppDestination.quiz => const QuizHomeScreen(),
      AppDestination.qa => const QaScreen(),
      AppDestination.programs => const ProgramsScreen(),
      AppDestination.projects => const GuidedProjectsScreen(),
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

    final wide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;
    // A menu left open while the phone turns stays usable until it is closed.
    final showRail = wide && !_drawerOpen;
    if (!wide && _expandedEntry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _expandedEntry?.remove();
      });
    }
    final expanded = showRail && _expandedEntry != null;
    final glass = GlassStyle.of(context);
    final insets = MediaQuery.paddingOf(context);
    final barTop = insets.top + kToolbarHeight;
    final settings = ref.read(settingsControllerProvider.notifier);
    final data = SidebarData(
      current: _destination,
      levelsOpen: _levelsOpen,
      completedCount: dashState.completedLessonsCount,
      averageMastery: dashState.averageMastery,
    );
    final actions = SidebarActions(
      onSelect: _selectDestination,
      onOpenLevel: _openLevel,
      onSearch: _openLessonSearch,
      onToggleLevels: () => setState(() => _levelsOpen = !_levelsOpen),
      onNightMode: (night) =>
          settings.setThemeMode(night ? ThemeMode.dark : ThemeMode.light),
      onReplayOnboarding: () {
        _closeSidebar();
        setState(() => _replayingOnboarding = true);
      },
      onGoPro: _openGoPro,
      onRate: () => _sidebarAction((c) => AppActionHandlers.rate(c, ref)),
      onFeedback: _openFeedback,
      onShare: () => _sidebarAction((_) => AppActionHandlers.share(ref)),
      onMoreApps: () =>
          _sidebarAction((c) => AppActionHandlers.moreApps(c, ref)),
      onCheckUpdates: () =>
          _sidebarAction((c) => AppActionHandlers.checkForUpdates(c, ref)),
    );

    return PopScope(
      canPop: _destination == AppDestination.home && !_drawerOpen && !expanded,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // The open menu and its second page are local history entries, so
        // popping closes the topmost one.
        if (ModalRoute.of(context)?.willHandlePopInternally ?? false) {
          Navigator.of(context).pop();
          return;
        }
        if (_destination != AppDestination.home) {
          _selectDestination(AppDestination.home);
        }
      },
      // The page is a scaffold of its own, so the glass can take a snapshot of
      // it without the menu in the picture.
      child: Scaffold(
        key: _scaffoldKey,
        drawerScrimColor: glass.scrim,
        onDrawerChanged: (open) => setState(() => _drawerOpen = open),
        drawer: showRail
            ? null
            : GlassBackdropScope(
                sourceKey: _pageKey,
                child: GlassSidebarDrawer(
                  data: data,
                  actions: actions,
                  onClose: _closeSidebar,
                ),
              ),
        body: Stack(
          children: [
            Positioned.fill(
              key: const ValueKey('page'),
              child: GlassBackdropSource(
                key: _pageKey,
                child: _buildPage(
                  showRail: showRail,
                  adsReady: adsReady,
                  themeAction: ThemeToggle(
                    onChanged: (night) => settings.setThemeMode(
                      night ? ThemeMode.dark : ThemeMode.light,
                    ),
                  ),
                ),
              ),
            ),
            if (expanded)
              Positioned.fill(
                key: const ValueKey('scrim'),
                top: barTop,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: () => _setExpanded(false),
                  child: ColoredBox(color: glass.scrim),
                ),
              ),
            if (showRail)
              Positioned(
                key: const ValueKey('rail'),
                left: insets.left,
                top: barTop,
                bottom: insets.bottom,
                child: GlassBackdropScope(
                  sourceKey: _pageKey,
                  child: GlassSidebarRail(
                    data: data,
                    actions: actions,
                    expanded: expanded,
                    onExpandedChanged: _setExpanded,
                    pageOffset: Offset(insets.left, barTop),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage({
    required bool showRail,
    required bool adsReady,
    required Widget themeAction,
  }) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        leadingWidth: 66,
        leading: showRail
            ? null
            : HeaderMenuButton(
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
        automaticallyImplyLeading: false,
        titleSpacing: showRail ? 16 : 4,
        title: HeaderTitle(destination: _destination),
        actions: [themeAction],
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: LabColors.headerGradient),
        ),
      ),
      body: Stack(
        children: [
          if (showRail)
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: GlassRailBackdrop.width,
              child: GlassRailBackdrop(),
            ),
          // Keyed so the pages keep their state when the bar comes and goes.
          Positioned.fill(
            key: const ValueKey('pages'),
            child: SafeArea(
              left: showRail,
              top: false,
              right: false,
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: showRail ? GlassSidebarRail.reservedWidth : 0,
                ),
                child: _buildPages(adsReady, showRail: showRail),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The bottom bar slides away while the page scrolls down and comes back
  /// on the first scroll up, so a small phone keeps room for the content.
  bool _navHidden = false;

  bool _onPageScroll(ScrollUpdateNotification note) {
    final delta = note.scrollDelta ?? 0;
    if (note.metrics.axis != Axis.vertical || delta.abs() < 2) return false;
    final hide = delta > 0 ? note.metrics.pixels > 24 : false;
    if (hide != _navHidden) setState(() => _navHidden = hide);
    return false;
  }

  Widget _buildPages(bool adsReady, {required bool showRail}) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    // The compiler needs the whole height for its editor and keyboard.
    final showBottomNav =
        !showRail &&
        !keyboardOpen &&
        _destination != AppDestination.sandboxPrototype;
    final fade = CurvedAnimation(parent: _pageFade, curve: Curves.easeOut);
    return Column(
      children: [
        Expanded(
          child: AmbientBackground(
            child: FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.015),
                  end: Offset.zero,
                ).animate(fade),
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: _onPageScroll,
                  child: IndexedStack(
                    index: _destination.tabIndex,
                    children: [
                      for (final destination in AppDestination.values)
                        _builtDestinations.contains(destination)
                            ? _readableWidth(
                                destination,
                                _buildDestination(destination),
                              )
                            : const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        // Kept alive while hidden so switching tabs does not request a new ad
        // every time.
        if (adsReady)
          Offstage(
            offstage: !_destination.showsBanner,
            child: const AdBannerSlot(),
          ),
        if (showBottomNav) _bottomNav(),
      ],
    );
  }

  /// On a wide screen a page keeps a readable width, centred, rather than
  /// stretching its cards edge to edge. The Dashboard lays out its own
  /// columns and the compiler wants every pixel.
  Widget _readableWidth(AppDestination destination, Widget page) {
    if (destination == AppDestination.home ||
        destination == AppDestination.sandboxPrototype) {
      return page;
    }
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: page,
      ),
    );
  }

  Widget _bottomNav() {
    // A screen reader user keeps the bar in place: it should never vanish
    // from under their focus.
    final hidden = _navHidden && !MediaQuery.accessibleNavigationOf(context);
    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: hidden ? 0 : 1,
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        child: IgnorePointer(
          ignoring: hidden,
          child: ExcludeSemantics(
            excluding: hidden,
            child: LabBottomNav(
              current: _destination,
              onSelect: _selectDestination,
            ),
          ),
        ),
      ),
    );
  }
}
