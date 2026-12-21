import 'package:material_ui/material_ui.dart';

/// Reading text in which words written between backticks, such as `const`,
/// are shown as code instead of with the raw marks. Use it for any text that
/// comes from the lessons, challenges or other learning content.
class ProseText extends StatelessWidget {
  const ProseText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  // One or more backticks, the code, then the same number again. Two marks
  // wrap code that itself contains a backtick (a template literal).
  static final _code = RegExp(r'(`+)(.+?)(?<!`)\1(?!`)', dotAll: true);

  @override
  Widget build(BuildContext context) {
    final matches = _code.allMatches(text);
    if (matches.isEmpty) return Text(text, style: style, textAlign: textAlign);

    final base = DefaultTextStyle.of(context).style.merge(style);
    final ink = base.color ?? Theme.of(context).colorScheme.onSurface;
    final codeStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: (base.fontSize ?? 14) * 0.92,
      fontStyle: FontStyle.normal,
      letterSpacing: 0,
      backgroundColor: ink.withValues(alpha: 0.08),
    );

    final spans = <TextSpan>[];
    var end = 0;
    for (final match in matches) {
      if (match.start > end) {
        spans.add(TextSpan(text: text.substring(end, match.start)));
      }
      final marks = match.group(1)!;
      final code = match.group(2)!;
      spans.add(
        TextSpan(text: marks.length > 1 ? code.trim() : code, style: codeStyle),
      );
      end = match.end;
    }
    if (end < text.length) spans.add(TextSpan(text: text.substring(end)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      textAlign: textAlign,
    );
  }
}
