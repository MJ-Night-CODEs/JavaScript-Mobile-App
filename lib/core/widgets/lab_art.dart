import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'lab_ui.dart';

/// The app's mark: an emerald-to-mint `</>`.
class LabLogo extends StatelessWidget {
  const LabLogo({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ShaderMask(
        shaderCallback: (rect) =>
            const LinearGradient(colors: [Color(0xFF34D399), Color(0xFFBEF264)])
                .createShader(rect),
        child: Icon(Icons.code_rounded, size: size, color: Colors.white),
      ),
    );
  }
}

/// Plays a 0–1 cycle a few times when it appears, then rests, so the motion
/// draws the eye without running (and using the battery) forever. It holds
/// still when the reader asks for less motion.
class _Loop extends StatefulWidget {
  const _Loop({required this.period, required this.builder, this.cycles = 2});

  final Duration period;
  final int cycles;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<_Loop> createState() => _LoopState();
}

class _LoopState extends State<_Loop> with SingleTickerProviderStateMixin {
  bool _played = false;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating && !_played) {
      _played = true;
      _controller.repeat(count: widget.cycles);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return widget.builder(context, 0.25);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, _controller.value),
    );
  }
}

/// The hero's picture: a tilted editor window with `</>` that floats gently,
/// with orbit lines and two twinkling sparkles behind it.
class CodeWindowArt extends StatelessWidget {
  const CodeWindowArt({super.key, this.size = 150});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: size,
          child: _Loop(
            period: const Duration(seconds: 6),
            builder: (context, t) {
              final wave = math.sin(t * 2 * math.pi);
              return CustomPaint(
                painter: _OrbitPainter(t),
                child: Center(
                  child: Transform.translate(
                    offset: Offset(0, wave * size * 0.03),
                    child: Transform.rotate(
                      angle: 0.16 + wave * 0.015,
                      child: _EditorWindow(width: size * 0.74),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EditorWindow extends StatelessWidget {
  const _EditorWindow({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final r = width * 0.12;
    return Container(
      width: width,
      height: width * 0.8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16324A), Color(0xFF0B1B2A)],
        ),
        border: Border.all(
          color: LabColors.mint.withValues(alpha: 0.7),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: LabColors.emerald.withValues(alpha: 0.45),
            blurRadius: 24,
          ),
        ],
      ),
      padding: EdgeInsets.all(width * 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final c in const [
                Color(0xFFFF6B5E),
                Color(0xFFFFC145),
                Color(0xFF34D399),
              ]) ...[
                Container(
                  width: width * 0.075,
                  height: width * 0.075,
                  decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                ),
                SizedBox(width: width * 0.04),
              ],
            ],
          ),
          Expanded(
            child: Center(child: LabLogo(size: width * 0.46)),
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = LabColors.mint.withValues(alpha: 0.28);
    canvas.drawOval(
      Rect.fromCenter(
        center: centre,
        width: size.width * 1.05,
        height: size.height * 0.62,
      ),
      ring,
    );
    canvas.drawCircle(
      centre,
      size.width * 0.5,
      ring..color = ring.color.withValues(alpha: 0.14),
    );
    for (final (dx, dy, phase) in const [
      (0.82, 0.12, 0.0),
      (0.92, 0.82, 0.5),
    ]) {
      final glow = 0.5 + 0.5 * math.sin((t + phase) * 2 * math.pi);
      _sparkle(
        canvas,
        Offset(size.width * dx, size.height * dy),
        size.width * (0.035 + 0.015 * glow),
        Colors.white.withValues(alpha: 0.45 + 0.4 * glow),
      );
    }
  }

  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.t != t;
}

/// A laptop showing `</>` on a soft mint hill, for the Continue Learning card.
class LaptopArt extends StatelessWidget {
  const LaptopArt({super.key, this.width = 120});

  final double width;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 0.78,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              bottom: 0,
              left: -width * 0.1,
              right: -width * 0.1,
              child: Container(
                height: width * 0.42,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      LabColors.mint.withValues(alpha: dark ? 0.25 : 0.45),
                      LabColors.mint.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: width * 0.1,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002)
                  ..rotateY(-0.35),
                child: Column(
                  children: [
                    Container(
                      width: width * 0.66,
                      height: width * 0.44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D2A44),
                        borderRadius: BorderRadius.circular(width * 0.05),
                        border: Border.all(
                          color: const Color(0xFF94A3C7),
                          width: width * 0.02,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.code_rounded,
                          color: const Color(0xFFB7C7F0),
                          size: width * 0.22,
                        ),
                      ),
                    ),
                    Container(
                      width: width * 0.84,
                      height: width * 0.05,
                      decoration: BoxDecoration(
                        color: const Color(0xFFA9B6D6),
                        borderRadius: BorderRadius.circular(width * 0.03),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A flame that flickers softly while a streak is alive, grey when it is not.
class FlameArt extends StatelessWidget {
  const FlameArt({super.key, this.size = 52, this.lit = true});

  final double size;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    Widget flame(double t) {
      final flicker = math.sin(t * 2 * math.pi);
      return Transform.scale(
        scaleY: 1 + flicker * 0.04,
        scaleX: 1 - flicker * 0.02,
        alignment: Alignment.bottomCenter,
        child: ShaderMask(
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: lit
                ? const [
                    Color(0xFFFFD23F),
                    Color(0xFFFF8A3D),
                    Color(0xFFFF5A36),
                  ]
                : const [Color(0xFF9AA3B5), Color(0xFF6B7488)],
          ).createShader(rect),
          child: Icon(
            Icons.local_fire_department_rounded,
            size: size,
            color: Colors.white,
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: lit
          ? _Loop(
              period: const Duration(milliseconds: 1600),
              cycles: 3,
              builder: (_, t) => flame(t),
            )
          : flame(0),
    );
  }
}

/// A soft wave across the bottom of a stat card, in the card's colour.
class StatWave extends StatelessWidget {
  const StatWave({super.key, required this.color, this.height = 34});

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _WavePainter(color)),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Path wave(double lift, double shift) => Path()
      ..moveTo(0, h * (0.55 - lift))
      ..cubicTo(
        w * (0.3 + shift),
        h * (0.05 - lift),
        w * (0.6 + shift),
        h * (1.0 - lift),
        w,
        h * (0.35 - lift),
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas
      ..drawPath(
        wave(0.2, 0.08),
        Paint()..color = color.withValues(alpha: color.a * 0.5),
      )
      ..drawPath(wave(0, 0), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}
