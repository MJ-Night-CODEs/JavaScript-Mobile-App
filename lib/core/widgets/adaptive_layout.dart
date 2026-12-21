import 'package:material_ui/material_ui.dart';

/// True when the reader has asked for text at least 1.3 times the default
/// size. Rows that place text beside something else switch to stacking then,
/// so words are not broken in the middle.
bool usesLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(100) >= 130;

@immutable
class StatItem {
  const StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;
}

/// A few figures side by side, as equal tiles. When a label's words would not
/// fit a tile (large text, narrow screen), the figures stack as a list.
class StatGroup extends StatelessWidget {
  const StatGroup({
    super.key,
    required this.items,
    required this.iconColor,
    required this.valueStyle,
    required this.labelStyle,
    this.tileColor,
    this.spacing = 8,
  });

  final List<StatItem> items;
  final Color iconColor;
  final TextStyle? valueStyle;
  final TextStyle? labelStyle;
  final Color? tileColor;
  final double spacing;

  static const _padding = 12.0;

  double _widestWord(BuildContext context, String text, TextStyle? style) {
    final painter = TextPainter(
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    );
    var widest = 0.0;
    for (final word in text.split(' ')) {
      painter
        ..text = TextSpan(text: word, style: style)
        ..layout();
      if (painter.width > widest) widest = painter.width;
    }
    painter.dispose();
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final values = base.merge(valueStyle), labels = base.merge(labelStyle);
    return LayoutBuilder(
      builder: (context, constraints) {
        final tile =
            (constraints.maxWidth - spacing * (items.length - 1)) /
                items.length -
            _padding * 2;
        final fits = items.every(
          (item) =>
              _widestWord(context, item.label, labels) <= tile &&
              _widestWord(context, item.value, values) <= tile,
        );
        if (fits) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0) SizedBox(width: spacing),
                Expanded(child: _tile(item, values, labels, stacked: false)),
              ],
            ],
          );
        }
        return Column(
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) SizedBox(height: spacing),
              _tile(item, values, labels, stacked: true),
            ],
          ],
        );
      },
    );
  }

  Widget _tile(
    StatItem item,
    TextStyle values,
    TextStyle labels, {
    required bool stacked,
  }) {
    final icon = Icon(item.icon, size: 20, color: iconColor);
    final value = Text(item.value, style: values);
    final label = Text(
      item.label,
      style: labels,
      textAlign: stacked ? TextAlign.start : TextAlign.center,
    );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: _padding,
        vertical: stacked ? 8 : _padding,
      ),
      decoration: tileColor == null
          ? null
          : BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(12),
            ),
      child: stacked
          ? Row(
              children: [
                icon,
                const SizedBox(width: 12),
                Expanded(child: label),
                const SizedBox(width: 12),
                value,
              ],
            )
          : Column(children: [icon, const SizedBox(height: 4), value, label]),
    );
  }
}
