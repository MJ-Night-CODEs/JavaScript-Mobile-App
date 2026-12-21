import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'glass_style.dart';

/// A rounded pane of frosted glass that blurs whatever is painted behind it.
class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.radius = 28});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final style = GlassStyle.of(context);
    final shape = BorderRadius.circular(radius);
    final pane = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style.tint,
        ),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
    return DecoratedBox(
      // An outer shadow only: a normal one would show through the glass.
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            blurStyle: BlurStyle.outer,
          ),
        ],
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: shape,
          border: Border.all(color: style.border),
        ),
        child: ClipRRect(
          borderRadius: shape,
          child: style.blurSigma == 0
              ? pane
              : BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: style.blurSigma,
                    sigmaY: style.blurSigma,
                  ),
                  child: pane,
                ),
        ),
      ),
    );
  }
}
