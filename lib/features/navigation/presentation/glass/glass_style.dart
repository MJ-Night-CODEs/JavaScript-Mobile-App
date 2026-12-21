import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// Colors and blur for the frosted glass sidebar.
///
/// The tints are strong enough that text keeps at least 4.5:1 contrast over
/// any page behind the glass (see `glass_style_test.dart`).
@immutable
class GlassStyle {
  const GlassStyle({
    required this.tint,
    required this.border,
    required this.text,
    required this.mutedText,
    required this.pill,
    required this.pillBorder,
    required this.selectedText,
    required this.divider,
    required this.scrim,
    required this.blurSigma,
  });

  factory GlassStyle.of(BuildContext context) => GlassStyle.from(
    Theme.of(context),
    highContrast: MediaQuery.highContrastOf(context),
  );

  factory GlassStyle.from(ThemeData theme, {bool highContrast = false}) {
    final colors = theme.colorScheme;
    final style = theme.brightness == Brightness.dark
        ? GlassStyle(
            tint: const [Color(0xC4163529), Color(0xCC0C1813)],
            border: const Color(0x4DFFFFFF),
            text: Colors.white,
            mutedText: const Color(0xFFDCEBE4),
            pill: const Color(0x24FFFFFF),
            pillBorder: const Color(0x66FFFFFF),
            selectedText: Colors.white,
            divider: const Color(0x26FFFFFF),
            scrim: const Color(0x66000000),
            blurSigma: 22,
          )
        : GlassStyle(
            tint: const [Color(0xCCFFFFFF), Color(0xC7EEF8F3)],
            border: const Color(0xB3FFFFFF),
            text: const Color(0xFF10201A),
            mutedText: const Color(0xFF36483F),
            pill: colors.primary.withValues(alpha: 0.14),
            pillBorder: colors.primary.withValues(alpha: 0.45),
            selectedText: const Color(0xFF06281D),
            divider: const Color(0x1F06281D),
            scrim: const Color(0x33000000),
            blurSigma: 22,
          );
    if (!highContrast) return style;
    return GlassStyle(
      tint: [colors.surface, colors.surface],
      border: colors.outline,
      text: colors.onSurface,
      mutedText: colors.onSurface,
      pill: style.pill,
      pillBorder: colors.primary,
      selectedText: colors.onSurface,
      divider: colors.outline,
      scrim: style.scrim,
      blurSigma: 0,
    );
  }

  /// Top-left to bottom-right glass gradient.
  final List<Color> tint;
  final Color border;
  final Color text;
  final Color mutedText;
  final Color pill;
  final Color pillBorder;
  final Color selectedText;
  final Color divider;

  /// Dims the page while the panel is open.
  final Color scrim;
  final double blurSigma;

  @override
  bool operator ==(Object other) =>
      other is GlassStyle &&
      listEquals(other.tint, tint) &&
      other.border == border &&
      other.text == text &&
      other.mutedText == mutedText &&
      other.pill == pill &&
      other.pillBorder == pillBorder &&
      other.selectedText == selectedText &&
      other.divider == divider &&
      other.scrim == scrim &&
      other.blurSigma == blurSigma;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(tint),
    border,
    text,
    mutedText,
    pill,
    pillBorder,
    selectedText,
    divider,
    scrim,
    blurSigma,
  );
}
