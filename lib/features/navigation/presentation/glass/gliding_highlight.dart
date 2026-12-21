import 'package:material_ui/material_ui.dart';

import 'glass_style.dart';

/// Paints the selection pill behind the selected [GlidingTarget] in [child]
/// and glides it when the selection changes.
///
/// The pill reads the rows' positions while painting, so it follows rows that
/// move (an unfolding group) and rows of any height (large text).
class GlidingHighlight extends StatefulWidget {
  const GlidingHighlight({
    super.key,
    required this.selected,
    required this.child,
  });

  final Object selected;
  final Widget child;

  @override
  State<GlidingHighlight> createState() => _GlidingHighlightState();
}

class _GlidingHighlightState extends State<GlidingHighlight>
    with SingleTickerProviderStateMixin {
  final _areaKey = GlobalKey();
  final _targets = <Object, BuildContext>{};
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  Object? _previous;

  @override
  void didUpdateWidget(GlidingHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected == widget.selected) return;
    _previous = oldWidget.selected;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Rect? _rectOf(Object? id) {
    final area = _areaKey.currentContext?.findRenderObject();
    final target = _targets[id];
    if (area is! RenderBox || target == null || !target.mounted) return null;
    final box = target.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: area) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    return _GlidingScope(
      targets: _targets,
      child: CustomPaint(
        key: _areaKey,
        painter: _PillPainter(
          progress: _controller,
          style: GlassStyle.of(context),
          selected: widget.selected,
          rects: () => (_rectOf(_previous), _rectOf(widget.selected)),
        ),
        child: widget.child,
      ),
    );
  }
}

class _GlidingScope extends InheritedWidget {
  const _GlidingScope({required this.targets, required super.child});

  final Map<Object, BuildContext> targets;

  @override
  bool updateShouldNotify(_GlidingScope oldWidget) => false;
}

/// Marks a row the pill can sit behind.
class GlidingTarget extends StatefulWidget {
  const GlidingTarget({super.key, required this.id, required this.child});

  final Object id;
  final Widget child;

  @override
  State<GlidingTarget> createState() => _GlidingTargetState();
}

class _GlidingTargetState extends State<GlidingTarget> {
  Map<Object, BuildContext>? _targets;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _targets = context
        .dependOnInheritedWidgetOfExactType<_GlidingScope>()
        ?.targets;
    _targets?[widget.id] = context;
  }

  @override
  void dispose() {
    if (_targets?[widget.id] == context) _targets?.remove(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _PillPainter extends CustomPainter {
  _PillPainter({
    required this.progress,
    required this.style,
    required this.selected,
    required this.rects,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final GlassStyle style;
  final Object selected;
  final (Rect?, Rect?) Function() rects;

  @override
  void paint(Canvas canvas, Size size) {
    final (from, to) = rects();
    if (to == null) return;
    final t = Curves.easeOutCubic.transform(progress.value);
    final rect = from == null ? to : Rect.lerp(from, to, t)!;
    final pill = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(rect.shortestSide / 2),
    );
    canvas
      ..drawRRect(pill, Paint()..color = style.pill)
      ..drawRRect(
        pill,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = style.pillBorder,
      );
  }

  @override
  bool shouldRepaint(_PillPainter oldDelegate) =>
      oldDelegate.selected != selected || oldDelegate.style != style;
}
