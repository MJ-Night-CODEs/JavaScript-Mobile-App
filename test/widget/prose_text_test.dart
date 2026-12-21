import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/widgets/prose_text.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<TextSpan>> spansOf(WidgetTester tester, String text) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ProseText(text))));
    final widget = tester.widget<Text>(
      find.descendant(of: find.byType(ProseText), matching: find.byType(Text)),
    );
    return [
      if (widget.textSpan case TextSpan(:final children?))
        ...children.cast<TextSpan>()
      else
        TextSpan(text: widget.data),
    ];
  }

  testWidgets('words between backticks look like code, without the marks', (
    tester,
  ) async {
    final spans = await spansOf(tester, 'Use `document` or `fs`.');
    expect(spans.map((s) => s.text), ['Use ', 'document', ' or ', 'fs', '.']);
    expect(spans[1].style?.fontFamily, 'monospace');
    expect(spans[0].style?.fontFamily, isNull);
    expect(find.text('Use document or fs.'), findsOneWidget);
  });

  testWidgets('double marks keep a template literal whole', (tester) async {
    final spans = await spansOf(tester, r'Or `` `Hello, ${name}!` ``.');
    expect(spans.map((s) => s.text), ['Or ', r'`Hello, ${name}!`', '.']);
  });

  testWidgets('plain text and a lone mark are left as written', (tester) async {
    await spansOf(tester, 'Nothing special');
    expect(find.text('Nothing special'), findsOneWidget);
    await spansOf(tester, 'A lone ` mark');
    expect(find.text('A lone ` mark'), findsOneWidget);
  });
}
