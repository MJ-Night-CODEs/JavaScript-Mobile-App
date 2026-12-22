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

/// A still backdrop for the app's pages: soft lavender in light mode, deep
/// navy at night, with pools of mint, blue and violet light. With
/// [headerFade], the navy header runs down behind the first card and fades
/// out. It does not scroll and is painted once.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    this.headerFade = false,
  });

  final Widget child;
  final bool headerFade;

  /// How far the header's navy reaches down the page.
  static const double headerFadeHeight = 260;

  static const _darkBase = [Color(0xFF0A1A22), Color(0xFF07121A)];
  static const _lightBase = [Color(0xFFEDF0FA), Color(0xFFF7F8FC)];

  /// Pools of light: colour at the centre, position and size as fractions.
  static List<(Color, Alignment, double)> _glows(bool dark) => [
    (
      dark ? const Color(0x4010B981) : const Color(0x3334D399),
      const Alignment(0.95, -0.55),
      0.9,
    ),
    (
      dark ? const Color(0x1F3B82F6) : const Color(0x1F3B82F6),
      const Alignment(-1, 0.25),
      0.75,
    ),
    (
      dark ? const Color(0x1F7C5CFC) : const Color(0x1F7C5CFC),
      const Alignment(0.6, 1),
      0.85,
    ),
  ];

  /// Every colour the background reaches below the header fade: both ends of
  /// the base and each pool of light at its brightest over them.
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
            child: CustomPaint(painter: _AmbientPainter(dark, headerFade)),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.dark, this.headerFade);

  final bool dark;
  final bool headerFade;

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
    if (headerFade) {
      final band = Rect.fromLTWH(
        0,
        0,
        size.width,
        AmbientBackground.headerFadeHeight,
      );
      canvas.drawRect(
        band,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1622), Color(0xCC0B2A2C), Color(0x000B2A2C)],
            stops: [0, 0.55, 1],
          ).createShader(band),
      );
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter old) =>
      old.dark != dark || old.headerFade != headerFade;
}
