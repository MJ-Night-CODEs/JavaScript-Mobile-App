import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The magenta-to-rose hues of the app's former palette.
bool _isPink(Color color) {
  final hsv = HSVColor.fromColor(color);
  return hsv.hue >= 270 && hsv.hue <= 352 && hsv.saturation > 0.03;
}

void main() {
  test('a navy header, emerald and mint actions, a lavender page', () {
    expect(AppTheme.light().appBarTheme.backgroundColor, LabColors.navy);
    expect(AppTheme.dark().appBarTheme.backgroundColor, LabColors.navy);
    expect(AppTheme.accent, LabColors.emerald);
    expect(AppTheme.light().colorScheme.primary, AppTheme.brand);
    expect(AppTheme.light().colorScheme.surface, LabColors.lavender);
    expect(AppTheme.dark().colorScheme.surface, LabColors.nightPage);
  });

  test('dark ink reads on every stop of the main-action gradient', () {
    for (final stop in LabColors.actionGradient.colors) {
      expect(_contrast(LabColors.ink, stop), greaterThan(4.5), reason: '$stop');
    }
  });

  test('white text reads on the hero, header and streak gradients', () {
    for (final stop in [
      ...LabColors.heroGradient.colors,
      ...LabColors.streakGradient.colors,
      LabColors.navy,
    ]) {
      expect(_contrast(Colors.white, stop), greaterThan(4.5), reason: '$stop');
    }
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
    ('light high contrast', AppTheme.light(highContrast: true)),
    ('dark high contrast', AppTheme.dark(highContrast: true)),
  ]) {
    final colors = theme.colorScheme;

    test('$name text is readable on every brand colour', () {
      final button = theme.filledButtonTheme.style!;
      final pairs = {
        'main button': (
          button.foregroundColor!.resolve({})!,
          button.backgroundColor!.resolve({})!,
        ),
        'app bar': (Colors.white, theme.appBarTheme.backgroundColor!),
        'heading on page': (colors.primary, colors.surface),
        'heading on card': (colors.primary, colors.surfaceContainerLow),
        'text on card': (colors.onSurface, colors.surfaceContainerLow),
        'muted on card': (colors.onSurfaceVariant, colors.surfaceContainerLow),
        'on primary': (colors.onPrimary, colors.primary),
        'selected chip': (
          colors.onSecondaryContainer,
          colors.secondaryContainer,
        ),
        'numbered circle': (Colors.white, AppTheme.badge),
      };
      for (final MapEntry(:key, value: (ink, paper)) in pairs.entries) {
        expect(_contrast(ink, paper), greaterThan(4.5), reason: key);
      }
    });

    test('$name has no pink left', () {
      final used = {
        'primary': colors.primary,
        'onPrimary': colors.onPrimary,
        'primaryContainer': colors.primaryContainer,
        'secondary': colors.secondary,
        'secondaryContainer': colors.secondaryContainer,
        'onSecondaryContainer': colors.onSecondaryContainer,
        'tertiary': colors.tertiary,
        'tertiaryContainer': colors.tertiaryContainer,
        'surface': colors.surface,
        'surfaceContainerLow': colors.surfaceContainerLow,
        'surfaceContainerHighest': colors.surfaceContainerHighest,
        'onSurface': colors.onSurface,
        'onSurfaceVariant': colors.onSurfaceVariant,
        'outline': colors.outline,
        'outlineVariant': colors.outlineVariant,
      };
      expect([
        for (final MapEntry(:key, :value) in used.entries)
          if (_isPink(value)) key,
      ], isEmpty);
    });
  }

  test('no pink is written into the source, example programs included', () {
    final hex = RegExp(r'(?:0x[0-9A-Fa-f]{2}|#)([0-9A-Fa-f]{6})\b');
    // Editor syntax colour (Monokai), and the red that marks level 5.
    const allowed = {'f92672', 'be123c'};
    final found = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          for (final match in hex.allMatches(file.readAsStringSync()))
            if (!allowed.contains(match.group(1)!.toLowerCase()) &&
                // The old raspberry, kept only to recognise templates saved
                // before the change; it is never shown.
                !(file.path.endsWith('playground_templates.dart') &&
                    match.group(1)!.toLowerCase() == 'ad1457') &&
                _isPink(
                  Color(0xFF000000 | int.parse(match.group(1)!, radix: 16)),
                ))
              '${file.path}: ${match.group(0)}',
    ];
    expect(found, isEmpty);
  });
}
