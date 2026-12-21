import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass/glass_style.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  // Whatever a page can put behind the panel.
  const behind = [
    Colors.black,
    Colors.white,
    AppTheme.brand,
    Color(0xFF0C4A38),
    CodePalette.background,
    Colors.amber,
  ];

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    test('$name glass text stays readable over any page', () {
      final style = GlassStyle.from(theme);
      for (final page in behind) {
        final dimmed = Color.alphaBlend(style.scrim, page);
        for (final backdrop in [page, dimmed]) {
          for (final tint in style.tint) {
            final glass = Color.alphaBlend(tint, backdrop);
            final pill = Color.alphaBlend(style.pill, glass);
            final reason = '$name over $page';
            expect(
              _contrast(style.text, glass),
              greaterThan(4.5),
              reason: reason,
            );
            expect(
              _contrast(style.mutedText, glass),
              greaterThan(4.5),
              reason: 'muted $reason',
            );
            expect(
              _contrast(style.selectedText, pill),
              greaterThan(4.5),
              reason: 'selected $reason',
            );
          }
        }
      }
    });
  }

  test('high contrast replaces the glass with a solid panel', () {
    final style = GlassStyle.from(AppTheme.light(), highContrast: true);
    expect(style.blurSigma, 0);
    expect(style.tint.every((c) => c.a == 1), isTrue);
  });

  test('two styles from the same theme are equal', () {
    // Otherwise the gliding highlight repaints on every rebuild.
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      expect(GlassStyle.from(theme), GlassStyle.from(theme));
      expect(GlassStyle.from(theme).hashCode, GlassStyle.from(theme).hashCode);
    }
    expect(
      GlassStyle.from(AppTheme.light()),
      isNot(GlassStyle.from(AppTheme.dark())),
    );
  });
}
