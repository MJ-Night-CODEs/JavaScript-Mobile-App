import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/theme/app_theme.dart';
import 'package:js_first_principles_dom_lab/features/navigation/presentation/glass_sidebar_panel.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/shell_test_app.dart';

/// Text pressed so narrow that a word breaks in the middle ("Accurac/y"),
/// or into a column a letter or two wide.
List<String> brokenText(WidgetTester tester) {
  final problems = <String>[];
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph || !paragraph.hasSize) continue;
    final text = paragraph.text.toPlainText().trim();
    if (text.isEmpty || paragraph.maxLines == 1) continue;
    // Tests cannot load the serif reading font and draw it with wide square
    // stand-in letters, so only Roboto text is measured.
    if (paragraph.text.style?.fontFamily == AppTheme.readingFont) continue;
    for (final word in text.split(RegExp(r'[\s\-/]+'))) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: paragraph.text.style),
        textScaler: paragraph.textScaler,
        textDirection: TextDirection.ltr,
      )..layout();
      if (painter.width > paragraph.size.width + 1) {
        problems.add('"$word" in "$text"');
        break;
      }
    }
  }
  return problems;
}

void main() {
  setUpAll(loadRoboto);

  const screens = [
    'Dashboard',
    'Curriculum',
    'Stats',
    'Quiz',
    'Q&A',
    'Programs',
    'Settings',
    'About & Privacy',
  ];

  for (final scale in [1.5, 2.0]) {
    for (final screen in screens) {
      testWidgets('$screen fits a small phone at ${scale}x text', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({});
        // Very tall, so whole pages are laid out without scrolling.
        useScreen(tester, const Size(360, 6000));
        await tester.pumpWidget(
          buildTestApp(
            settingsRepo: InMemorySettingsRepository(
              const AppSettings(onboardingCompleted: true),
            ),
            textScale: scale,
          ),
        );
        await tester.pumpAndSettle();
        if (screen != 'Dashboard') {
          await tester.tap(find.byTooltip('Open navigation menu'));
          await tester.pumpAndSettle();
          final item = find.descendant(
            of: find.byType(GlassSidebarPanel),
            matching: find.text(screen),
          );
          await tester.ensureVisible(item);
          await tester.pumpAndSettle();
          await tester.tap(item);
          await tester.pumpAndSettle();
        }
        expect(brokenText(tester), isEmpty);
      });
    }
  }
}
