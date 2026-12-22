import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../engagement/application/engagement_controller.dart';
import '../domain/app_destination.dart';
import 'glass/glass_style.dart';
import 'glass/glass_surface.dart';
import 'glass/gliding_highlight.dart';
import 'glass_sidebar_panel.dart';

/// Wide screens: a glass icon bar beside the page that stretches into the full
/// [GlassSidebarPanel] over it.
class GlassSidebarRail extends StatefulWidget {
  const GlassSidebarRail({
    super.key,
    required this.data,
    required this.actions,
    required this.expanded,
    required this.onExpandedChanged,
    required this.pageOffset,
  });

  final SidebarData data;
  final SidebarActions actions;
  final bool expanded;
  final ValueChanged<bool> onExpandedChanged;

  /// Where the bar's area starts on the page behind it.
  final Offset pageOffset;

  static const double _margin = 8;
  static const double _barWidth = 64;
  static const double _panelWidth = 304;

  /// Space the page leaves for the collapsed bar and its round button.
  static const double reservedWidth =
      _margin + _barWidth + sidebarHandleOverhang;

  @override
  State<GlassSidebarRail> createState() => _GlassSidebarRailState();
}

class _GlassSidebarRailState extends State<GlassSidebarRail>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.expanded ? 1 : 0,
  );
  SidebarPage _openingPage = SidebarPage.menu;

  void _expandTo(SidebarPage page) {
    setState(() => _openingPage = page);
    widget.onExpandedChanged(true);
  }

  @override
  void didUpdateWidget(GlassSidebarRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded == widget.expanded) return;
    _controller.animateTo(
      widget.expanded ? 1 : 0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 360),
      curve: Curves.easeInOutCubicEmphasized,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bar = _IconBar(
      data: widget.data,
      actions: widget.actions,
      onSupport: () => _expandTo(SidebarPage.support),
    );
    final panel = GlassSidebarPanel(
      data: widget.data,
      actions: widget.actions,
      initialPage: _openingPage,
    );
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final glassWidth =
            GlassSidebarRail._barWidth +
            (GlassSidebarRail._panelWidth - GlassSidebarRail._barWidth) * t;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            GlassSidebarRail._margin,
            GlassSidebarRail._margin,
            0,
            GlassSidebarRail._margin,
          ),
          child: SizedBox(
            width: glassWidth + sidebarHandleOverhang,
            child: Stack(
              children: [
                Positioned.fill(
                  right: sidebarHandleOverhang,
                  child: GlassSurface(
                    blurred: t > 0,
                    dim: t,
                    offset:
                        widget.pageOffset +
                        const Offset(
                          GlassSidebarRail._margin,
                          GlassSidebarRail._margin,
                        ),
                    child: Stack(
                      children: [
                        if (t < 1)
                          _layer(
                            width: GlassSidebarRail._barWidth,
                            opacity: 1 - t / 0.4,
                            active: t < 0.5,
                            child: bar,
                          ),
                        if (t > 0)
                          _layer(
                            width: GlassSidebarRail._panelWidth,
                            opacity: (t - 0.3) / 0.7,
                            active: t >= 0.5,
                            child: panel,
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 18,
                  right: 0,
                  child: SidebarHandle(
                    tooltip: widget.expanded ? 'Collapse menu' : 'Expand menu',
                    pointsLeft: widget.expanded,
                    onPressed: () => widget.expanded
                        ? widget.onExpandedChanged(false)
                        : _expandTo(SidebarPage.menu),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Keeps [child] at its final width while the glass stretches around it.
  Widget _layer({
    required double width,
    required double opacity,
    required bool active,
    required Widget child,
  }) {
    return Positioned.fill(
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: width,
        maxWidth: width,
        child: IgnorePointer(
          ignoring: !active,
          child: ExcludeFocus(
            excluding: !active,
            child: ExcludeSemantics(
              excluding: !active,
              child: Opacity(opacity: opacity.clamp(0.0, 1.0), child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Soft brand glow behind the icon bar, so the glass has something to blur.
class GlassRailBackdrop extends StatelessWidget {
  const GlassRailBackdrop({super.key});

  /// The glow has fully faded by here.
  static const double width = 140;

  @override
  Widget build(BuildContext context) {
    final strength = Theme.of(context).brightness == Brightness.dark
        ? 0.55
        : 0.3;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.brand.withValues(alpha: strength),
              AppTheme.brand.withValues(alpha: strength * 0.35),
              AppTheme.brand.withValues(alpha: 0),
            ],
            stops: const [0, 0.5, 1],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _IconBar extends ConsumerWidget {
  const _IconBar({
    required this.data,
    required this.actions,
    required this.onSupport,
  });

  final SidebarData data;
  final SidebarActions actions;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = GlassStyle.of(context);
    final night = sidebarNightMode(context, ref);
    final today = ref.watch(clockProvider)();
    final streak = ref.watch(
      engagementProvider.select((s) => s.currentStreak(today)),
    );

    Widget button(
      IconData icon,
      String label,
      VoidCallback onPressed, {
      bool selected = false,
    }) => IconButton(
      tooltip: label,
      isSelected: selected,
      onPressed: onPressed,
      icon: Icon(
        icon,
        size: 22,
        color: selected ? style.selectedText : style.text,
      ),
    );
    Widget destination(AppDestination d) {
      final selected = d == data.current;
      return GlidingTarget(
        id: d,
        child: button(
          selected ? d.selectedIcon : d.icon,
          d.label,
          () => actions.onSelect(d),
          selected: selected,
        ),
      );
    }

    final divider = Divider(
      height: 13,
      indent: 20,
      endIndent: 20,
      color: style.mutedText.withValues(alpha: 0.4),
    );

    // On a phone held sideways the icons need the height more.
    final showStreak = MediaQuery.sizeOf(context).height >= 480;

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 20, bottom: 8),
          child: SidebarLogo(size: 42),
        ),
        Expanded(
          child: SingleChildScrollView(
            // The bar leaves the tree while the menu is fully open; this
            // brings it back where it was.
            key: const PageStorageKey('glass-icon-bar'),
            child: GlidingHighlight(
              selected: data.current,
              child: Column(
                children: [
                  button(Icons.search, 'Search lessons', actions.onSearch),
                  divider,
                  destination(AppDestination.home),
                  destination(AppDestination.learning),
                  destination(AppDestination.stats),
                  destination(AppDestination.insideJs),
                  destination(AppDestination.sandboxPrototype),
                  divider,
                  destination(AppDestination.quiz),
                  destination(AppDestination.qa),
                  destination(AppDestination.programs),
                  destination(AppDestination.projects),
                  divider,
                  button(Icons.favorite_outline, 'Support the app', onSupport),
                  destination(AppDestination.settings),
                  destination(AppDestination.aboutPrivacy),
                  button(
                    night
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    night ? 'Turn off night mode' : 'Turn on night mode',
                    () => actions.onNightMode(!night),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showStreak)
          Semantics(
            label: '$streak day streak',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    size: 18,
                    color: LabColors.flame,
                  ),
                  Text(
                    '$streak',
                    textScaler: TextScaler.noScaling,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: style.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
