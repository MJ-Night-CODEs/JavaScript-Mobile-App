import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'prose_text.dart';

/// A dark, syntax-colored JavaScript panel with line numbers, used by lessons,
/// the quiz, Q&A and the program library. Words in [tokenDefinitions] are
/// underlined and explain themselves when tapped. With [isOutput] the text is
/// shown plain, like a console.
class CodeBlock extends StatefulWidget {
  const CodeBlock({
    super.key,
    required this.code,
    this.tokenDefinitions = const {},
    this.allowTokenTaps = true,
    this.isOutput = false,
  });

  final String code;
  final Map<String, String> tokenDefinitions;
  final bool allowTokenTaps;

  /// Program output: shown plain, without syntax colors or line numbers.
  final bool isOutput;

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<CodeBlock> {
  // Compiled once per app run. Previously a fresh keyword RegExp was compiled
  // for every token on every rebuild, which made long lessons stutter on
  // low-end phones while scrolling or switching stages.
  static final _tokenPattern = RegExp(
    r'''//[^\n]*|/\*[\s\S]*?\*/|'[^']*'|"[^"]*"|`[^`]*`|===|!==|=>|\b(?:const|let|var|function|return|if|else|typeof|new|true|false|null|undefined|async|await|class|try|catch|finally|throw)\b|\b\d+(?:\.\d+)?\b|[A-Za-z_\$][\w\$]*|[+*/=<>!&|%-]''',
  );
  static final _wordStart = RegExp(r'^[A-Za-z_$]');
  static const _keywords = {
    'const', 'let', 'var', 'function', 'return', 'if', 'else', 'typeof', //
    'new', 'true', 'false', 'null', 'undefined', 'async', 'await', 'class',
    'try', 'catch', 'finally', 'throw',
  };
  static const _codeStyle = TextStyle(
    fontFamily: 'monospace',
    height: 1.5,
    fontSize: 14,
    color: CodePalette.text,
  );

  final _recognizers = <TapGestureRecognizer>[];

  /// One span per source line, built once per code string so scrolling and
  /// theme changes do not re-tokenize.
  List<TextSpan>? _cachedLines;

  @override
  void didUpdateWidget(covariant CodeBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code != widget.code ||
        oldWidget.allowTokenTaps != widget.allowTokenTaps ||
        oldWidget.isOutput != widget.isOutput ||
        !identical(oldWidget.tokenDefinitions, widget.tokenDefinitions)) {
      _cachedLines = null;
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  Color _colorFor(String token, int end) {
    if (token.startsWith('//') || token.startsWith('/*')) {
      return CodePalette.comment;
    }
    if (token.startsWith("'") ||
        token.startsWith('"') ||
        token.startsWith('`')) {
      return CodePalette.string;
    }
    if (_keywords.contains(token)) return CodePalette.keyword;
    final first = token.codeUnitAt(0);
    if (first >= 0x30 && first <= 0x39) return CodePalette.number;
    if (!_wordStart.hasMatch(token)) return CodePalette.operator;
    // Function and method calls read like an editor: a name followed by "(".
    final code = widget.code;
    if (end < code.length && code.codeUnitAt(end) == 0x28) {
      return CodePalette.identifier;
    }
    return CodePalette.text;
  }

  List<TextSpan> _buildLines(BuildContext context) {
    _disposeRecognizers();
    final lines = <List<InlineSpan>>[<InlineSpan>[]];

    void add(String text, [TextStyle? style, TapGestureRecognizer? tap]) {
      final parts = text.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (i > 0) lines.add(<InlineSpan>[]);
        if (parts[i].isNotEmpty) {
          lines.last.add(
            TextSpan(text: parts[i], style: style, recognizer: tap),
          );
        }
      }
    }

    if (widget.isOutput) {
      add(widget.code);
    } else {
      var offset = 0;
      for (final match in _tokenPattern.allMatches(widget.code)) {
        if (match.start > offset) {
          add(widget.code.substring(offset, match.start));
        }
        final token = match.group(0)!;
        final definition = widget.tokenDefinitions[token];
        final tappable = widget.allowTokenTaps && definition != null;
        TapGestureRecognizer? recognizer;
        if (tappable) {
          recognizer = TapGestureRecognizer()
            ..onTap = () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(token),
                content: ProseText(definition),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          _recognizers.add(recognizer);
        }
        final isComment = token.startsWith('//') || token.startsWith('/*');
        add(
          token,
          TextStyle(
            color: _colorFor(token, match.end),
            fontStyle: isComment ? FontStyle.italic : null,
            decoration: tappable ? TextDecoration.underline : null,
            decorationColor: CodePalette.keyword,
          ),
          recognizer,
        );
        offset = match.end;
      }
      if (offset < widget.code.length) add(widget.code.substring(offset));
    }
    // A final newline should not produce an extra numbered blank line.
    if (lines.length > 1 && lines.last.isEmpty) lines.removeLast();
    return [
      for (final line in lines)
        line.isEmpty
            ? const TextSpan(text: ' ', style: _codeStyle)
            : TextSpan(style: _codeStyle, children: line),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final lines = _cachedLines ??= _buildLines(context);
    final showNumbers = !widget.isOutput;
    final gutterWidth = 9.0 * '${lines.length}'.length + 10;
    final gutterStyle = _codeStyle.copyWith(color: CodePalette.gutter);
    final textScaler = MediaQuery.textScalerOf(context);
    return Container(
      key: PageStorageKey<String>('lesson-code-text-${widget.code.hashCode}'),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: EdgeInsets.fromLTRB(showNumbers ? 6 : 14, 12, 14, 12),
      decoration: BoxDecoration(
        color: widget.isOutput
            ? const Color(0xFF1E1F1C)
            : CodePalette.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < lines.length; i++)
              if (showNumbers)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SelectionContainer.disabled(
                        child: SizedBox(
                          width: gutterWidth,
                          // Decorative: painted directly and hidden from
                          // screen readers so they read only the code.
                          child: ExcludeSemantics(
                            child: RichText(
                              textAlign: TextAlign.right,
                              textScaler: textScaler,
                              text: TextSpan(
                                text: '${i + 1}',
                                style: gutterStyle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        color: CodePalette.gutterLine,
                      ),
                      Expanded(child: Text.rich(lines[i])),
                    ],
                  ),
                )
              else
                Text.rich(lines[i]),
          ],
        ),
      ),
    );
  }
}
