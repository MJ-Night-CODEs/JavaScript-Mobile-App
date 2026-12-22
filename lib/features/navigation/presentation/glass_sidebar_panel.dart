import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/application/settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/lab_art.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../learning/data/curriculum_catalog.dart';
import '../../learning/domain/curriculum_models.dart';
import '../../monetization/application/premium_controller.dart';
import '../domain/app_destination.dart';
import 'glass/glass_style.dart';
import 'glass/glass_surface.dart';
import 'glass/gliding_highlight.dart';

/// Pages the panel slides between.
enum SidebarPage { menu, support }

/// Everything the sidebar can ask the app shell to do.
@immutable
class SidebarActions {
  const SidebarActions({
    required this.onSelect,
    required this.onOpenLevel,
    required this.onSearch,
    required this.onToggleLevels,
    required this.onNightMode,
    required this.onReplayOnboarding,
    required this.onGoPro,
    required this.onRate,
    required this.onFeedback,
    required this.onShare,
    required this.onMoreApps,
    required this.onCheckUpdates,
  });

  final ValueChanged<AppDestination> onSelect;
  final ValueChanged<CurriculumLevel> onOpenLevel;
  final VoidCallback onSearch;
  final VoidCallback onToggleLevels;
  final ValueChanged<bool> onNightMode;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onGoPro;
  final VoidCallback onRate;
  final VoidCallback onFeedback;
  final VoidCallback onShare;
  final VoidCallback onMoreApps;
  final VoidCallback onCheckUpdates;
}

/// Navigation state shown by both the panel and the icon bar.
@immutable
class SidebarData {
  const SidebarData({
    required this.current,
    required this.levelsOpen,
    required this.completedCount,
    required this.averageMastery,
  });

  final AppDestination current;
  final bool levelsOpen;
  final int completedCount;
  final double averageMastery;
}

/// Whether night mode is chosen, from the saved setting rather than the
/// theme: the theme fades over 450ms, and a switch reading it would show the
/// old state, so a quick second tap would repeat the first.
bool sidebarNightMode(BuildContext context, WidgetRef ref) {
  final mode = ref.watch(
    settingsControllerProvider.select((s) => s.settings.themeMode),
  );
  return switch (mode) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system =>
      MediaQuery.platformBrightnessOf(context) == Brightness.dark,
  };
}

/// How far the round open/close button reaches past the edge of the glass.
const double sidebarHandleOverhang = 24;

Duration _motion(BuildContext context, int milliseconds) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

/// The glass panel as a phone drawer: floating, with a round close button on
/// its edge. The [Drawer] itself is invisible.
class GlassSidebarDrawer extends StatelessWidget {
  const GlassSidebarDrawer({
    super.key,
    required this.data,
    required this.actions,
    required this.onClose,
  });

  final SidebarData data;
  final SidebarActions actions;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    const margin = 8.0;
    final insets = MediaQuery.paddingOf(context);
    // Very large text gets nearly the whole width of a small phone.
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 15;
    final outside = largeText ? margin + sidebarHandleOverhang : 64.0;
    final glassWidth = (MediaQuery.sizeOf(context).width - outside).clamp(
      240.0,
      304.0,
    );
    return Drawer(
      width: insets.left + margin + glassWidth + sidebarHandleOverhang,
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      child: SafeArea(
        right: false,
        minimum: const EdgeInsets.only(top: margin, bottom: margin),
        child: Padding(
          padding: const EdgeInsets.only(left: margin),
          child: Stack(
            children: [
              Positioned.fill(
                right: sidebarHandleOverhang,
                child: GlassSurface(
                  offset: Offset(
                    insets.left + margin,
                    math.max(insets.top, margin),
                  ),
                  child: GlassSidebarPanel(data: data, actions: actions),
                ),
              ),
              Positioned(
                top: 18,
                right: 0,
                child: SidebarHandle(
                  tooltip: 'Close menu',
                  pointsLeft: true,
                  onPressed: onClose,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small round button on the edge of the glass, with a 48dp touch area.
class SidebarHandle extends StatelessWidget {
  const SidebarHandle({
    super.key,
    required this.tooltip,
    required this.pointsLeft,
    required this.onPressed,
  });

  final String tooltip;
  final bool pointsLeft;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: SizedBox.square(
          dimension: 28,
          child: AnimatedRotation(
            turns: pointsLeft ? 0.5 : 0,
            duration: _motion(context, 280),
            curve: Curves.easeOutCubic,
            child: const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppTheme.brandDark,
            ),
          ),
        ),
      ),
    );
  }
}

/// The app's mark: the emerald `</>` on a dark teal tile, as in the header.
class SidebarLogo extends StatelessWidget {
  const SidebarLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.3),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [LabColors.navy, LabColors.teal],
          ),
          border: Border.all(color: LabColors.mint.withValues(alpha: 0.4)),
        ),
        child: LabLogo(size: size * 0.62),
      ),
    );
  }
}

/// The full menu: a main page and a "Support the app" page that slides in.
///
/// The support page is a local history entry, so Android's Back returns to the
/// main page before it closes the menu.
class GlassSidebarPanel extends StatefulWidget {
  const GlassSidebarPanel({
    super.key,
    required this.data,
    required this.actions,
    this.initialPage = SidebarPage.menu,
  });

  final SidebarData data;
  final SidebarActions actions;
  final SidebarPage initialPage;

  @override
  State<GlassSidebarPanel> createState() => _GlassSidebarPanelState();
}

class _GlassSidebarPanelState extends State<GlassSidebarPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(
    vsync: this,
    value: widget.initialPage == SidebarPage.support ? 1 : 0,
  );
  LocalHistoryEntry? _supportEntry;
  bool _disposing = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPage == SidebarPage.support) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _addSupportEntry();
      });
    }
  }

  void _addSupportEntry() {
    if (_supportEntry != null) return;
    final entry = LocalHistoryEntry(
      impliesAppBarDismissal: false,
      onRemove: () {
        _supportEntry = null;
        if (!_disposing) _slideTo(0);
      },
    );
    _supportEntry = entry;
    ModalRoute.of(context)?.addLocalHistoryEntry(entry);
  }

  void _openSupport() {
    _addSupportEntry();
    _slideTo(1);
  }

  void _slideTo(double page) => _slide.animateTo(
    page,
    duration: _motion(context, 380),
    curve: Curves.easeOutCubic,
  );

  @override
  void dispose() {
    _disposing = true;
    _supportEntry?.remove();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menu = _MenuPage(
      data: widget.data,
      actions: widget.actions,
      onOpenSupport: _openSupport,
    );
    final support = _SupportPage(
      actions: widget.actions,
      entrance: _slide,
      onBack: () => _supportEntry?.remove(),
    );
    return AnimatedBuilder(
      animation: _slide,
      builder: (context, _) {
        final t = _slide.value;
        return Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: t == 1,
              child: _page(offset: -0.35 * t, opacity: 1 - t, child: menu),
            ),
            if (t > 0) _page(offset: 1 - t, opacity: t, child: support),
          ],
        );
      },
    );
  }

  /// Only a settled page takes taps, focus and screen reader attention.
  Widget _page({
    required double offset,
    required double opacity,
    required Widget child,
  }) {
    final active = opacity > 0.5;
    return IgnorePointer(
      ignoring: !active,
      child: ExcludeFocus(
        excluding: !active,
        child: ExcludeSemantics(
          excluding: !active,
          child: FractionalTranslation(
            translation: Offset(offset, 0),
            child: Opacity(opacity: opacity, child: child),
          ),
        ),
      ),
    );
  }
}

class _MenuPage extends ConsumerWidget {
  const _MenuPage({
    required this.data,
    required this.actions,
    required this.onOpenSupport,
  });

  final SidebarData data;
  final SidebarActions actions;
  final VoidCallback onOpenSupport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = GlassStyle.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isPro = ref.watch(premiumProvider.select((s) => s.isPremium));
    final night = sidebarNightMode(context, ref);
    final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;

    Widget row(AppDestination destination, {Widget? trailing}) => GlidingTarget(
      id: destination,
      child: SidebarRow(
        icon: destination == data.current
            ? destination.selectedIcon
            : destination.icon,
        label: destination.label,
        selected: destination == data.current,
        trailing: trailing,
        onTap: () => actions.onSelect(destination),
      ),
    );

    final items = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SearchPill(onTap: actions.onSearch),
        const _SectionTitle('Learn'),
        row(AppDestination.home),
        row(
          AppDestination.learning,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Very large text needs the room for the word "Curriculum".
              if (textScale <= 1.5)
                _CountBadge(
                  done: data.completedCount,
                  total: availableLessons.length,
                ),
              IconButton(
                tooltip: data.levelsOpen ? 'Hide levels' : 'Show levels',
                onPressed: actions.onToggleLevels,
                icon: AnimatedRotation(
                  turns: data.levelsOpen ? 0.5 : 0,
                  duration: _motion(context, 260),
                  child: Icon(Icons.expand_more, color: style.text),
                ),
              ),
            ],
          ),
        ),
        SidebarFold(
          open: data.levelsOpen,
          child: _LevelList(onOpenLevel: actions.onOpenLevel),
        ),
        row(AppDestination.stats),
        row(AppDestination.insideJs),
        row(AppDestination.sandboxPrototype),
        const _SectionTitle('Practice'),
        row(AppDestination.quiz),
        row(AppDestination.qa),
        row(AppDestination.programs),
        row(AppDestination.projects),
        Divider(height: 17, color: style.divider),
        SidebarRow(
          icon: Icons.favorite_outline,
          label: 'Support the app',
          trailing: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: style.text),
          ),
          onTap: onOpenSupport,
        ),
        row(AppDestination.settings),
        row(AppDestination.aboutPrivacy),
        SidebarRow(
          icon: Icons.replay_outlined,
          label: 'Replay Onboarding',
          onTap: actions.onReplayOnboarding,
        ),
        MergeSemantics(
          child: SidebarRow(
            icon: night ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            label: 'Night mode',
            trailing: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Switch(value: night, onChanged: actions.onNightMode),
            ),
            onTap: () => actions.onNightMode(!night),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // On short screens the footer scrolls with the menu instead of
        // taking space from it.
        final pinFooter = constraints.maxHeight > 600 * textScale;
        final footer = _ProgressFooter(data: data);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 28, 8),
              child: Row(
                children: [
                  const SidebarLogo(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'JS First Principles',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            color: style.text,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Offline JS & DOM Lab',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: style.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isPro) const _ProBadge(),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                child: Column(
                  children: [
                    GlidingHighlight(selected: data.current, child: items),
                    if (!pinFooter) footer,
                  ],
                ),
              ),
            ),
            if (pinFooter) ...[
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: style.divider,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: footer,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SupportPage extends ConsumerWidget {
  const _SupportPage({
    required this.actions,
    required this.entrance,
    required this.onBack,
  });

  final SidebarActions actions;
  final Animation<double> entrance;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = GlassStyle.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isPro = ref.watch(premiumProvider.select((s) => s.isPremium));

    final rows = <Widget>[
      SidebarRow(
        icon: Icons.star_rate_outlined,
        label: 'Rate the app',
        onTap: actions.onRate,
      ),
      SidebarRow(
        icon: Icons.feedback_outlined,
        label: 'Send feedback',
        onTap: actions.onFeedback,
      ),
      SidebarRow(
        icon: Icons.share_outlined,
        label: 'Share with friends',
        onTap: actions.onShare,
      ),
      SidebarRow(
        icon: Icons.apps,
        label: 'More apps',
        onTap: actions.onMoreApps,
      ),
      SidebarRow(
        icon: Icons.system_update_outlined,
        label: 'Check for updates',
        onTap: actions.onCheckUpdates,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
        child: FilledButton.icon(
          onPressed: actions.onGoPro,
          icon: Icon(isPro ? Icons.workspace_premium : Icons.block),
          label: Text(isPro ? 'JS Lab Pro' : 'Remove ads'),
        ),
      ),
      Text(
        isPro ? 'Thank you for your support!' : 'One-time purchase',
        textAlign: TextAlign.center,
        style: textTheme.bodySmall?.copyWith(color: style.mutedText),
      ),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 28, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back to menu',
                onPressed: onBack,
                icon: Icon(Icons.arrow_back, color: style.text),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Support',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        color: style.text,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Help the app grow',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: style.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, row) in rows.indexed)
                  _Entrance(animation: entrance, index: index, child: row),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Lets rows arrive one after another while the page slides in.
class _Entrance extends AnimatedWidget {
  const _Entrance({
    required Animation<double> animation,
    required this.index,
    required this.child,
  }) : super(listenable: animation);

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Interval(
      (index * 0.09).clamp(0.0, 0.6),
      1,
    ).transform((listenable as Animation<double>).value);
    return Transform.translate(offset: Offset(28 * (1 - t), 0), child: child);
  }
}

/// One menu row. The selection pill is painted by [GlidingHighlight].
class SidebarRow extends StatefulWidget {
  const SidebarRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final Widget? trailing;

  @override
  State<SidebarRow> createState() => _SidebarRowState();
}

class _SidebarRowState extends State<SidebarRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final style = GlassStyle.of(context);
    final color = widget.selected ? style.selectedText : style.text;
    return Semantics(
      selected: widget.selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: widget.onTap,
        onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              const SizedBox(width: 14),
              AnimatedScale(
                scale: _pressed ? 1.2 : 1,
                duration: _motion(context, 160),
                curve: Curves.easeOut,
                child: Icon(widget.icon, size: 22, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AnimatedSlide(
                  offset: Offset(_pressed ? 0.02 : 0, 0),
                  duration: _motion(context, 160),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      widget.label,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: color,
                        fontWeight: widget.selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              ?widget.trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Unfolds and folds [child] vertically. Folded content is not built.
class SidebarFold extends StatefulWidget {
  const SidebarFold({super.key, required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  State<SidebarFold> createState() => _SidebarFoldState();
}

class _SidebarFoldState extends State<SidebarFold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.open ? 1 : 0,
  );

  @override
  void didUpdateWidget(SidebarFold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open == widget.open) return;
    _controller.animateTo(
      widget.open ? 1 : 0,
      duration: _motion(context, 300),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => _controller.value == 0
          ? const SizedBox.shrink()
          : ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: _controller.value,
                child: Opacity(opacity: _controller.value, child: child),
              ),
            ),
      child: widget.child,
    );
  }
}

class _LevelList extends StatelessWidget {
  const _LevelList({required this.onOpenLevel});

  final ValueChanged<CurriculumLevel> onOpenLevel;

  static final _levels = [
    for (final level in CurriculumLevel.values)
      if (modulesForLevel(level).isNotEmpty) level,
  ];

  /// Dark enough for the white level number on top.
  static const _colors = [
    Color(0xFF15803D),
    Color(0xFFB45309),
    Color(0xFF6D28D9),
    Color(0xFF1D4ED8),
    Color(0xFFBE123C),
    Color(0xFF0F766E),
  ];

  @override
  Widget build(BuildContext context) {
    final style = GlassStyle.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Column(
        children: [
          for (final (index, level) in _levels.indexed)
            CustomPaint(
              painter: _BranchPainter(
                color: style.mutedText.withValues(alpha: 0.5),
                isLast: index == _levels.length - 1,
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 18),
                child: Semantics(
                  button: true,
                  label: level.title,
                  excludeSemantics: true,
                  onTap: () => onOpenLevel(level),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => onOpenLevel(level),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          const SizedBox(width: 6),
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: _colors[index % _colors.length],
                            child: Text(
                              '${level.number}',
                              textScaler: TextScaler.noScaling,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                level.title.split(': ').last,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: style.text,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

/// The tree line joining the levels to Curriculum.
class _BranchPainter extends CustomPainter {
  const _BranchPainter({required this.color, required this.isLast});

  final Color color;
  final bool isLast;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 8.0;
    final middle = size.height / 2;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(
      Path()
        ..moveTo(1, 0)
        ..lineTo(1, middle - radius)
        ..quadraticBezierTo(1, middle, 1 + radius, middle)
        ..lineTo(18, middle),
      paint,
    );
    if (!isLast) {
      canvas.drawLine(
        Offset(1, middle - radius),
        Offset(1, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BranchPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isLast != isLast;
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = GlassStyle.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: style.divider,
              border: Border.all(color: style.divider),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Icon(Icons.search, size: 22, color: style.mutedText),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Search lessons',
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: style.mutedText),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: GlassStyle.of(context).mutedText,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final style = GlassStyle.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: style.divider,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$done/$total',
        semanticsLabel: '$done of $total lessons completed',
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: style.text, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ProBadge extends StatelessWidget {
  const _ProBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
    );
  }
}

class _ProgressFooter extends ConsumerWidget {
  const _ProgressFooter({required this.data});

  final SidebarData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = GlassStyle.of(context);
    final textTheme = Theme.of(context).textTheme;
    final today = ref.watch(clockProvider)();
    final streak = ref.watch(
      engagementProvider.select((s) => s.currentStreak(today)),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: LabColors.flame,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                streak == 1 ? '1 day' : '$streak days',
                style: textTheme.labelMedium?.copyWith(
                  color: style.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${data.completedCount} ${data.completedCount == 1 ? 'lesson' : 'lessons'} • ${(data.averageMastery * 100).round()}% mastery',
                  textAlign: TextAlign.end,
                  style: textTheme.labelMedium?.copyWith(color: style.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: data.averageMastery,
              minHeight: 5,
              backgroundColor: style.divider,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Lessons work offline • Progress stays on this device',
            style: textTheme.bodySmall?.copyWith(color: style.mutedText),
          ),
        ],
      ),
    );
  }
}
