import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Shared building blocks for the redesign: soft cards, the emerald-to-lime
/// main button, numbers and bars that animate to their value, and entrances
/// that fade cards in. Every animation is skipped when the reader asks the
/// system for less motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Shrinks slightly while pressed, so a tap is felt before anything happens.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || reduceMotion(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// A rounded card with a soft shadow. Give it [gradient] for a coloured
/// card, and [onTap] to make the whole card a button.
class LabCard extends StatelessWidget {
  const LabCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.gradient,
    this.color,
    this.onTap,
    this.semanticLabel,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? color;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppTheme.cardRadius);
    final highContrast = MediaQuery.highContrastOf(context);
    final fill = highContrast
        ? theme.colorScheme.surfaceContainerLow
        : (color ?? theme.colorScheme.surfaceContainerLow);
    Widget body = Padding(padding: padding, child: child);
    if (onTap != null) {
      body = InkWell(onTap: onTap, borderRadius: radius, child: body);
    }
    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: gradient == null || highContrast ? fill : null,
        gradient: highContrast ? null : gradient,
        border: Border.all(
          color: highContrast
              ? theme.colorScheme.outline
              : borderColor ??
                    (dark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.white.withValues(alpha: 0.9)),
        ),
        boxShadow: highContrast
            ? null
            : [
                BoxShadow(
                  color: dark
                      ? Colors.black.withValues(alpha: 0.35)
                      : const Color(0xFF1E2A55).withValues(alpha: 0.08),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: body,
      ),
    );
    if (onTap != null) {
      card = Semantics(
        button: true,
        label: semanticLabel,
        child: Pressable(child: card),
      );
    }
    return card;
  }
}

/// The main action on a screen: a pill with the emerald-to-lime gradient and
/// dark text.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.play_arrow_rounded,
    this.trailing = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool trailing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final textStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: LabColors.ink,
      fontWeight: FontWeight.w800,
      fontSize: compact ? 14 : 15,
    );
    final radius = BorderRadius.circular(999);
    // Its own node, so a screen reader finds and presses it on its own
    // rather than as part of the card around it.
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      child: Pressable(
        enabled: enabled,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LabColors.actionGradient,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: LabColors.emerald.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 14 : 20,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(
                            icon,
                            color: LabColors.ink,
                            size: compact ? 20 : 22,
                          ),
                          SizedBox(width: compact ? 6 : 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            style: textStyle,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (trailing) ...[
                          SizedBox(width: compact ? 2 : 6),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: LabColors.ink,
                            size: compact ? 20 : 22,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A whole number that counts up to [value] (and from the old value to the
/// new one when it changes), like React Bits' Count Up.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    this.suffix = '',
    this.style,
    this.semanticsLabel,
  });

  final int value;
  final String suffix;
  final TextStyle? style;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final label = semanticsLabel ?? '$value$suffix';
    if (reduceMotion(context)) {
      return Text('$value$suffix', style: style, semanticsLabel: label);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text('${v.round()}$suffix', style: style, semanticsLabel: label),
    );
  }
}

/// A rounded progress bar that fills to [value] (0–1) with a gradient.
class AnimatedBar extends StatelessWidget {
  const AnimatedBar({
    super.key,
    required this.value,
    this.height = 10,
    this.gradient = const LinearGradient(
      colors: [Color(0xFF10B981), Color(0xFF34D399)],
    ),
    this.track,
    this.semanticsLabel,
  });

  final double value;
  final double height;
  final Gradient gradient;
  final Color? track;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = value.clamp(0.0, 1.0);
    final trackColor =
        track ??
        (theme.brightness == Brightness.dark
            ? Colors.white.withValues(alpha: 0.1)
            : const Color(0xFFE1E5F0));
    Widget bar(double v) => ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: trackColor)),
            FractionallySizedBox(
              widthFactor: v,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      label: semanticsLabel,
      value: '${(target * 100).round()}%',
      child: ExcludeSemantics(
        child: reduceMotion(context)
            ? bar(target)
            : TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: target),
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => bar(v),
              ),
      ),
    );
  }
}

/// Fades and slides its child up into place once, [index] steps after the
/// screen appears, so cards arrive in reading order (like Animated Content).
class Entrance extends StatefulWidget {
  const Entrance({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  static const _step = 70;
  static const _length = 520;

  /// When the first card of the latest page appeared.
  static DateTime _pageOpened = DateTime(0);

  /// The delay is part of the animation (no timers), capped, and dropped for
  /// cards built later by scrolling, which should appear at once.
  late final int _delay = () {
    final now = DateTime.now();
    if (widget.index == 0) _pageOpened = now;
    final late = now.difference(_pageOpened).inMilliseconds > 600;
    return late ? 0 : _step * widget.index.clamp(0, 6);
  }();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _delay + _length),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(_delay / (_delay + _length), 1, curve: Curves.easeOutCubic),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - _curve.value)),
          child: child,
        ),
      ),
    );
  }
}

/// A heading for a group of cards, with an optional note at the end.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heading = Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: theme.colorScheme.primary, size: 26),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
            ),
          ),
        ),
      ],
    );
    // With large text the note goes underneath, so the title keeps its room.
    final stacked =
        trailing != null && MediaQuery.textScalerOf(context).scale(100) >= 130;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [heading, trailing!],
            )
          : Row(
              children: [
                Expanded(child: heading),
                ?trailing,
              ],
            ),
    );
  }
}

/// An icon on a soft rounded tile, tinted with [color].
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: dark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

/// A small rounded label, such as "Mastery • 15%".
class LabPill extends StatelessWidget {
  const LabPill({
    super.key,
    required this.label,
    this.icon,
    this.background,
    this.foreground,
  });

  final String label;
  final IconData? icon;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = foreground ?? theme.colorScheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background ?? theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A ring that sweeps round to [value] (0–1), with [child] in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 120,
    this.stroke = 12,
    this.child,
    this.track,
  });

  final double value;
  final double size;
  final double stroke;
  final Widget? child;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    final trackColor = track ?? Colors.white.withValues(alpha: 0.14);
    Widget ring(double v) => CustomPaint(
      painter: _RingPainter(v, stroke, trackColor),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    );
    if (reduceMotion(context)) return ring(target);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => ring(v),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.track);

  final double value;
  final double stroke;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 6.2832, false, base..color = track);
    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -1.5708,
      6.2832 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          colors: [Color(0xFF34D399), Color(0xFFBEF264), Color(0xFF34D399)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.stroke != stroke || old.track != track;
}

/// One answer in a list of choices: a rounded tile that turns emerald when
/// chosen. It reads the choice from the [RadioGroup] around it, so the
/// group's logic stays where it was.
class ChoiceTile<T> extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.value,
    required this.title,
    this.enabled = true,
  });

  final T value;
  final Widget title;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = RadioGroup.maybeOf<T>(context)?.groupValue == value;
    final radius = BorderRadius.circular(16);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AnimatedContainer(
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected
              ? colors.primary.withValues(alpha: 0.1)
              : colors.surfaceContainerLow,
          borderRadius: radius,
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.6 : 1,
          ),
        ),
        // Its own surface, so the press ripple shows above the colour.
        child: Material(
          type: MaterialType.transparency,
          child: RadioListTile<T>(
            value: value,
            enabled: enabled,
            title: title,
            shape: RoundedRectangleBorder(borderRadius: radius),
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
      ),
    );
  }
}

/// The header's navy-to-teal sheen, for an [AppBar]'s flexibleSpace.
const labHeaderBackground = DecoratedBox(
  decoration: BoxDecoration(gradient: LabColors.headerGradient),
);
