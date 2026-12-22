import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/core/widgets/glass_panel.dart';
import 'package:js_first_principles_dom_lab/core/widgets/lab_ui.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/shell_test_app.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  setUpAll(loadRoboto);

  Future<void> pumpDashboard(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    useScreen(tester, const Size(412, 4000));
    await tester.pumpWidget(
      buildTestApp(
        settingsRepo: InMemorySettingsRepository(
          const AppSettings(onboardingCompleted: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Dashboard sections are soft cards on the shared background', (
    tester,
  ) async {
    await pumpDashboard(tester);
    for (final title in [
      find.text('JS First Principles & DOM Lab'),
      find.text('Your Starting Path'),
      find.textContaining('Daily Challenge •'),
      find.text('JS Compiler'),
    ]) {
      expect(
        find.ancestor(of: title.first, matching: find.byType(LabCard)),
        findsWidgets,
        reason: '$title',
      );
    }
    // The shell's page background, and the Dashboard's own with the navy
    // header fading in behind the hero.
    expect(
      find.byWidgetPredicate((w) => w is AmbientBackground && w.headerFade),
      findsOneWidget,
    );
    // A live blur redrew every frame and stuttered on a Pixel 3a.
    expect(find.byType(BackdropFilter), findsNothing);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    test('$name headings read straight on the page background', () {
      final colors = theme.colorScheme;
      for (final behind in AmbientBackground.paletteOf(theme)) {
        for (final (role, ink) in [
          ('text', colors.onSurface),
          ('muted text', colors.onSurfaceVariant),
          ('heading', colors.primary),
        ]) {
          expect(
            _contrast(ink, behind),
            greaterThan(4.5),
            reason: '$name $role over $behind',
          );
        }
      }
    });
  }

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    test(
      '$name glass keeps text readable over every part of the background',
      () {
        final glass = GlassStyleData.of(theme);
        final colors = theme.colorScheme;
        for (final behind in AmbientBackground.paletteOf(theme)) {
          for (final fill in glass.fill) {
            final surface = Color.alphaBlend(
              glass.highlight,
              Color.alphaBlend(fill, behind),
            );
            for (final (role, ink) in [
              ('text', colors.onSurface),
              ('muted text', colors.onSurfaceVariant),
              ('heading', colors.primary),
            ]) {
              expect(
                _contrast(ink, surface),
                greaterThan(4.5),
                reason: '$name $role over $behind',
              );
            }
          }
        }
      },
    );
  }

  test('high contrast gets solid panels', () {
    final glass = GlassStyleData.of(AppTheme.dark(), highContrast: true);
    expect(glass.fill.every((c) => c.a == 1), isTrue);
  });
}
