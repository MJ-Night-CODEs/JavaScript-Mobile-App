import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Marks the page the glass can blur and lets [GlassBackdrop] find it.
///
/// Blurring live costs about 13 ms of every frame on a Pixel 3a, which makes
/// the sidebar stutter. The page stands still while the menu is open, so the
/// glass blurs one small snapshot of it instead.
class GlassBackdropScope extends InheritedWidget {
  const GlassBackdropScope({
    super.key,
    required this.sourceKey,
    required super.child,
  });

  /// Key of the [GlassBackdropSource] around the page.
  final GlobalKey sourceKey;

  static RenderGlassBackdropSource? sourceOf(BuildContext context) {
    final source = context
        .dependOnInheritedWidgetOfExactType<GlassBackdropScope>()
        ?.sourceKey
        .currentContext
        ?.findRenderObject();
    return source is RenderGlassBackdropSource ? source : null;
  }

  @override
  bool updateShouldNotify(GlassBackdropScope oldWidget) =>
      oldWidget.sourceKey != sourceKey;
}

class GlassBackdropSource extends SingleChildRenderObjectWidget {
  const GlassBackdropSource({super.key, super.child});

  @override
  RenderGlassBackdropSource createRenderObject(BuildContext context) =>
      RenderGlassBackdropSource();
}

class RenderGlassBackdropSource extends RenderRepaintBoundary {
  /// The blur hides the detail, so a small snapshot is enough.
  static const double _scale = 0.25;

  /// The page as last painted, blurred by [sigma] logical pixels. The caller
  /// disposes it. Null before the first paint.
  ui.Image? captureBlurred(double sigma) {
    final page = layer;
    if (page is! OffsetLayer || !hasSize || size.isEmpty) return null;
    final sharp = page.toImageSync(Offset.zero & size, pixelRatio: _scale);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImage(
      sharp,
      Offset.zero,
      Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: sigma * _scale,
          sigmaY: sigma * _scale,
          tileMode: TileMode.clamp,
        ),
    );
    final picture = recorder.endRecording();
    final blurred = picture.toImageSync(sharp.width, sharp.height);
    picture.dispose();
    sharp.dispose();
    return blurred;
  }
}

/// Paints the blurred page behind [child], dimmed by [scrim].
class GlassBackdrop extends StatefulWidget {
  const GlassBackdrop({
    super.key,
    required this.sigma,
    required this.scrim,
    required this.offset,
    required this.child,
    this.enabled = true,
  });

  /// Off paints [child] alone. The widget stays in place either way, so
  /// turning the blur on or off does not rebuild what is inside the glass.
  final bool enabled;

  final double sigma;
  final Color scrim;

  /// Where the glass rests on the page, so the blur lines up with it.
  final Offset offset;
  final Widget child;

  /// How many blurred snapshots have been taken, for tests.
  @visibleForTesting
  static int debugCaptures = 0;

  @override
  State<GlassBackdrop> createState() => _GlassBackdropState();
}

class _GlassBackdropState extends State<GlassBackdrop> {
  ui.Image? _image;
  Size _pageSize = Size.zero;
  Timer? _settle;

  /// Night mode fades the theme over 450ms and changes it every frame. A new
  /// snapshot each frame would stutter, so it waits until the page is still.
  static const _settleTime = Duration(milliseconds: 120);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A new theme or screen size changes the page behind the glass.
    Theme.of(context);
    MediaQuery.sizeOf(context);
    _refresh();
  }

  @override
  void didUpdateWidget(GlassBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      if (widget.enabled) {
        _capture();
      } else {
        _settle?.cancel();
        _image?.dispose();
        _image = null;
      }
    }
  }

  void _refresh() {
    if (!widget.enabled) return;
    if (_image == null) return _capture();
    _settle?.cancel();
    _settle = Timer(_settleTime, () {
      if (mounted) setState(_capture);
    });
  }

  void _capture() {
    if (!widget.enabled) return;
    final source = GlassBackdropScope.sourceOf(context);
    final image = source?.captureBlurred(widget.sigma);
    if (source == null || image == null) return;
    GlassBackdrop.debugCaptures++;
    _image?.dispose();
    _image = image;
    _pageSize = source.size;
  }

  @override
  void dispose() {
    _settle?.cancel();
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    // Always a CustomPaint, so the child keeps its place in the tree.
    return CustomPaint(
      painter: image == null
          ? null
          : _BackdropPainter(
              image: image,
              pageSize: _pageSize,
              offset: widget.offset,
              scrim: widget.scrim,
            ),
      child: widget.child,
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter({
    required this.image,
    required this.pageSize,
    required this.offset,
    required this.scrim,
  });

  final ui.Image image;
  final Size pageSize;
  final Offset offset;
  final Color scrim;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        -offset & pageSize,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..drawRect(Offset.zero & size, Paint()..color = scrim);
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.pageSize != pageSize ||
      oldDelegate.offset != offset ||
      oldDelegate.scrim != scrim;
}
