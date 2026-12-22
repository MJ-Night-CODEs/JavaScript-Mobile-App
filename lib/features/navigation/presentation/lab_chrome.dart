import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/lab_art.dart';
import '../../../core/widgets/lab_ui.dart';
import '../domain/app_destination.dart';

/// The square, glassy menu button at the start of the header.
class HeaderMenuButton extends StatelessWidget {
  const HeaderMenuButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: Colors.white.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
        ),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          icon: const Icon(Icons.menu_rounded, color: Colors.white),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// The header's title: the logo with the app's name on the Dashboard, or
/// with the page's name elsewhere.
class HeaderTitle extends StatelessWidget {
  const HeaderTitle({super.key, required this.destination});

  final AppDestination destination;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final home = destination == AppDestination.home;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LabLogo(size: 30),
        const SizedBox(width: 10),
        Flexible(
          child: home
              ? Semantics(
                  header: true,
                  label: 'JS First Principles & DOM Lab',
                  child: ExcludeSemantics(
                    // Shrinks to fit a narrow phone rather than cut the name.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'JS First Principles',
                            maxLines: 1,
                            style: text.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            '& DOM Lab',
                            maxLines: 1,
                            style: text.bodyMedium?.copyWith(
                              color: const Color(0xFFB8C6D6),
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
      ],
    );
  }
}

/// A sun and moon pill: the bright thumb slides to the theme in use.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, required this.onChanged});

  /// Called with true for the dark theme.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final duration = reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    Widget segment(bool night) {
      final selected = dark == night;
      final label = night ? 'Dark theme' : 'Light theme';
      return Semantics(
        container: true,
        button: true,
        selected: selected,
        label: label,
        onTap: () => onChanged(night),
        excludeSemantics: true,
        child: Tooltip(
          message: label,
          child: InkResponse(
            onTap: () => onChanged(night),
            radius: 24,
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: AnimatedSwitcher(
                  duration: duration,
                  child: Icon(
                    night ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    key: ValueKey(selected),
                    size: 22,
                    color: selected ? LabColors.ink : const Color(0xFF9FB0C2),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: SizedBox(
          width: 96,
          height: 48,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: Curves.easeOutBack,
                left: dark ? 48 : 0,
                top: 0,
                width: 48,
                height: 48,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF34D399), Color(0xFF6EE7B7)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: LabColors.emerald.withValues(alpha: 0.5),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [segment(false), segment(true)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The phone's bottom bar: Home, Lessons, Stats and Settings, with a pill
/// and underline that glide to the page in use.
class LabBottomNav extends StatelessWidget {
  const LabBottomNav({
    super.key,
    required this.current,
    required this.onSelect,
  });

  final AppDestination current;
  final ValueChanged<AppDestination> onSelect;

  static const items = [
    (AppDestination.home, 'Home', Icons.home_outlined, Icons.home_rounded),
    (
      AppDestination.learning,
      'Lessons',
      Icons.menu_book_outlined,
      Icons.menu_book_rounded,
    ),
    (
      AppDestination.stats,
      'Stats',
      Icons.bar_chart_outlined,
      Icons.bar_chart_rounded,
    ),
    (
      AppDestination.settings,
      'Settings',
      Icons.settings_outlined,
      Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final selectedIndex = items.indexWhere((i) => i.$1 == current);
    final duration = reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
    final active = theme.colorScheme.primary;
    final idle = theme.colorScheme.onSurfaceVariant;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 6, 12, 8 + bottom),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? const Color(0xF20F1F29) : Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: dark
                ? Colors.white.withValues(alpha: 0.08)
                : theme.colorScheme.outlineVariant,
          ),
          boxShadow: [
            BoxShadow(
              color: dark
                  ? Colors.black.withValues(alpha: 0.4)
                  : const Color(0xFF1E2A55).withValues(alpha: 0.1),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slot = constraints.maxWidth / items.length;
            return Stack(
              children: [
                if (selectedIndex >= 0)
                  AnimatedPositioned(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    left: slot * selectedIndex + slot * 0.28,
                    width: slot * 0.44,
                    bottom: 0,
                    height: 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: active,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    for (final (i, (destination, label, icon, filled))
                        in items.indexed)
                      Expanded(
                        child: _NavItem(
                          label: label,
                          icon: i == selectedIndex ? filled : icon,
                          selected: i == selectedIndex,
                          color: i == selectedIndex ? active : idle,
                          duration: duration,
                          onTap: () => onSelect(destination),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.12 : 1,
                duration: duration,
                curve: Curves.easeOutBack,
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
