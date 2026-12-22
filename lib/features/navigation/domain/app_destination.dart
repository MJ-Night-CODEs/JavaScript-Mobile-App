import 'package:material_ui/material_ui.dart';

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
  stats(
    'Stats',
    Icons.bar_chart_outlined,
    Icons.bar_chart_rounded,
    showsBanner: true,
  ),
  insideJs('Inside JS', Icons.memory_outlined, Icons.memory, showsBanner: true),
  sandboxPrototype('JS Compiler', Icons.code, Icons.code),
  quiz('Quiz', Icons.quiz_outlined, Icons.quiz, showsBanner: true),
  qa('Q&A', Icons.forum_outlined, Icons.forum, showsBanner: true),
  programs(
    'Programs',
    Icons.integration_instructions_outlined,
    Icons.integration_instructions,
    showsBanner: true,
  ),
  projects(
    'Projects',
    Icons.construction_outlined,
    Icons.construction,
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
