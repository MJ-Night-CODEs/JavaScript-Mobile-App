import 'package:material_ui/material_ui.dart';

import 'glass_backdrop.dart';
import 'glass_style.dart';

/// A rounded pane of frosted glass over the page in [GlassBackdropScope].
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    required this.offset,
    this.blurred = true,
    this.dim = 1,
    this.radius = 28,
  });

  final Widget child;

  /// Where the glass rests on the page.
  final Offset offset;

  /// Off while the glass lies on a plain background with nothing to blur.
  final bool blurred;

  /// How much of the page dimming shows through, from 0 to 1.
  final double dim;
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
          child: style.blurSigma == 0 || !blurred
              ? pane
              : GlassBackdrop(
                  sigma: style.blurSigma,
                  scrim: style.scrim.withValues(alpha: style.scrim.a * dim),
                  offset: offset,
                  child: pane,
                ),
        ),
      ),
    );
  }
}
