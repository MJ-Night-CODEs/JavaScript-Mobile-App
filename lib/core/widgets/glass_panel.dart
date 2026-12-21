import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Colours for a frosted glass panel in the current theme.
///
/// The panel sits on [AmbientBackground], which is already soft, so a
/// translucent fill reads as frosted glass without a live blur (a live blur
/// redrew every frame and stuttered on a Pixel 3a). Text contrast over every
/// part of the background is checked in `dashboard_glass_test.dart`.
@immutable
class GlassStyleData {
  const GlassStyleData({
    required this.fill,
    required this.highlight,
    required this.edge,
    required this.shadow,
  });

  factory GlassStyleData.of(ThemeData theme, {bool highContrast = false}) {
    final colors = theme.colorScheme;
    if (highContrast) {
      return GlassStyleData(
        fill: [colors.surfaceContainerLow, colors.surfaceContainerLow],
        highlight: Colors.transparent,
        edge: [colors.outline, colors.outline],
        shadow: Colors.transparent,
      );
    }
    return theme.brightness == Brightness.dark
        ? const GlassStyleData(
            // Top-left to bottom-right.
            // A smoky emerald film: the pools of light glow through, dimmed
            // enough that grey text stays readable over the brightest one.
            fill: [Color(0x9E0B2C22), Color(0xB3081F18)],
            highlight: Color(0x0FFFFFFF),
            edge: [Color(0x73FFFFFF), Color(0x1AFFFFFF)],
            shadow: Color(0x40000000),
          )
        : const GlassStyleData(
            fill: [Color(0xC7FFFFFF), Color(0xA6FFFFFF)],
            highlight: Color(0x33FFFFFF),
            edge: [Color(0xFFFFFFFF), Color(0x400F5C45)],
            shadow: Color(0x140F5C45),
          );
  }

  factory GlassStyleData.ofContext(BuildContext context) => GlassStyleData.of(
    Theme.of(context),
    highContrast: MediaQuery.highContrastOf(context),
  );

  /// Translucent body, top-left to bottom-right.
  final List<Color> fill;

  /// Specular sheen across the top of the panel.
  final Color highlight;

  /// Light-catching rim, bright top-left fading bottom-right.
  final List<Color> edge;
  final Color shadow;
}

/// A frosted glass card: translucent body, a soft sheen along the top, a thin
/// rim that catches the light, and a gentle shadow for depth.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final style = GlassStyleData.ofContext(context);
    final shape = BorderRadius.circular(radius);
    return CustomPaint(
      foregroundPainter: _RimPainter(style.edge, radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: style.fill,
          ),
          boxShadow: [
            if (style.shadow.a > 0)
              BoxShadow(
                color: style.shadow,
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.center,
              colors: [style.highlight, style.highlight.withValues(alpha: 0)],
            ),
          ),
          // Material so list tiles and radio buttons draw their ink here.
          child: Material(
            type: MaterialType.transparency,
            borderRadius: shape,
            clipBehavior: Clip.antiAlias,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class _RimPainter extends CustomPainter {
  _RimPainter(this.colors, this.radius);

  final List<Color> colors;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(0.5), Radius.circular(radius)),
      paint,
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.radius != radius || !listEquals(old.colors, colors);
}

/// A still backdrop of deep emerald (pale mint in light mode) with soft pools
/// of light, for glass panels to sit on. It does not scroll, so the light
/// drifts behind the panels as the page moves, and it is painted once.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  static const _darkBase = [Color(0xFF0D3F30), Color(0xFF07201A)];
  static const _lightBase = [Color(0xFFE3F1EA), Color(0xFFF6FBF8)];

  /// Pools of light: colour at the centre, position and size as fractions.
  static List<(Color, Alignment, double)> _glows(bool dark) => [
    (
      dark ? const Color(0x661A8F68) : const Color(0x552FA57C),
      const Alignment(0.9, -0.75),
      0.9,
    ),
    (
      dark ? const Color(0x24F28C28) : const Color(0x29F28C28),
      const Alignment(-1, 0.1),
      0.7,
    ),
    (
      dark ? const Color(0x4D1A8F68) : const Color(0x3D2FA57C),
      const Alignment(0.4, 1),
      0.8,
    ),
  ];

  /// Every colour the background reaches: both ends of the base and each
  /// pool of light at its brightest over them.
  static List<Color> paletteOf(ThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    final base = dark ? _darkBase : _lightBase;
    return [
      ...base,
      for (final (glow, _, _) in _glows(dark))
        for (final b in base) Color.alphaBlend(glow, b),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (MediaQuery.highContrastOf(context)) {
      return ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: child,
      );
    }
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _AmbientPainter(dark)),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? AmbientBackground._darkBase
              : AmbientBackground._lightBase,
        ).createShader(rect),
    );
    for (final (color, at, reach) in AmbientBackground._glows(dark)) {
      final centre = at.withinRect(rect);
      final r = size.shortestSide * reach;
      canvas.drawCircle(
        centre,
        r,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: centre, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter old) => old.dark != dark;
}
