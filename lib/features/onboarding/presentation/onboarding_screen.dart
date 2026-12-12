import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/application/settings_controller.dart';

/// Offline onboarding flow introducing the first-principles method, Predict
/// Before Run, Code Lab, DOM inspection, local progress, and theme selection.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  static const _totalPages = 4;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await ref
        .read(settingsControllerProvider.notifier)
        .markOnboardingCompleted(true);
    widget.onFinished();
  }

  void _goToPage(int nextIndex) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _pageController.jumpToPage(nextIndex);
    } else {
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(
      settingsControllerProvider.select((s) => s.settings.themeMode),
    );
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final pages = [
      _OnboardingPageData(
        icon: Icons.psychology_outlined,
        title: 'Learn JavaScript From First Principles',
        subtitle:
            'Understand WHY code behaves the way it does—completely offline.',
        bullets: const [
          'No accounts, no cloud lock-in, and no internet required for core learning.',
          'Covers Foundations, Execution Contexts, Closures, Prototypes, Event Loop, DOM, Events, Browser APIs & Modules.',
          'All progress, snippets, and projects stay private on your Android device.',
        ],
      ),
      _OnboardingPageData(
        icon: Icons.help_outline,
        title: 'Predict Before You Run',
        subtitle: 'Build accurate mental models before reading the answer.',
        bullets: const [
          'Every concept walks through Introduction, Mental Model, Demo, Prediction, Experimentation, Explanation & Assessment.',
          'You predict output first, then observe what V8 and the browser actually do.',
          'Progress uses mastery checks—not just opening a page.',
        ],
      ),
      _OnboardingPageData(
        icon: Icons.terminal_outlined,
        title: 'Interactive Code Lab & DOM Sandbox',
        subtitle: 'Experiment safely—even if you write while (true) {}.',
        bullets: const [
          'Edit HTML, CSS, and multi-file ES modules side by side.',
          'Inspect live DOM trees, computed styles, and event bubbling/capturing.',
          'An external watchdog and disposable WebView protect the app from infinite loops.',
        ],
      ),
      _OnboardingPageData(
        icon: Icons.palette_outlined,
        title: 'Track Progress & Pick Your Theme',
        subtitle: 'Switch Light, Dark, or System anytime from the toolbar or Settings.',
        bullets: const [
          'Your dashboard highlights next steps, weak concepts, and a daily offline challenge.',
          'Choose the theme that is easiest on your eyes right now:',
        ],
        showThemePicker: true,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    'Step ${_pageIndex + 1} of $_totalPages',
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: (_pageIndex + 1) / _totalPages,
              semanticsLabel: 'Onboarding progress',
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (idx) => setState(() => _pageIndex = idx),
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            page.icon,
                            size: 32,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(page.title, style: textTheme.headlineSmall),
                        const SizedBox(height: 8),
                        Text(
                          page.subtitle,
                          style: textTheme.titleMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        for (final bullet in page.bullets) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 20,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(bullet, style: textTheme.bodyLarge),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (page.showThemePicker) ...[
                          const SizedBox(height: 8),
                          SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: Icon(Icons.brightness_auto),
                                label: Text('System'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode),
                                label: Text('Light'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode),
                                label: Text('Dark'),
                              ),
                            ],
                            selected: {themeMode},
                            onSelectionChanged: (sel) {
                              ref
                                  .read(settingsControllerProvider.notifier)
                                  .setThemeMode(sel.first);
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_pageIndex > 0)
                    OutlinedButton(
                      onPressed: () => _goToPage(_pageIndex - 1),
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox(width: 88),
                  const Spacer(),
                  if (_pageIndex < _totalPages - 1)
                    FilledButton(
                      onPressed: () => _goToPage(_pageIndex + 1),
                      child: const Text('Next'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: _completeOnboarding,
                      icon: const Icon(Icons.rocket_launch_outlined),
                      label: const Text('Start Learning'),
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

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bullets,
    this.showThemePicker = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> bullets;
  final bool showThemePicker;
}
