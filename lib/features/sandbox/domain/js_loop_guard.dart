/// Instruments JavaScript loops (`while`, `for`, `do..while`) with a non-intrusive
/// `__jsLabTick()` call while preserving original line numbers.
///
/// Serves as the primary infinite-loop protection on Android API 24-28 (where
/// `WebViewRenderProcess.terminate()` is unavailable) and as a fast diagnostic
/// guard on modern Android devices alongside OS renderer termination.
class JsLoopGuard {
  const JsLoopGuard({this.guardCall = '__jsLabTick();'});

  final String guardCall;

  /// Instruments [source] so every loop iteration invokes [guardCall].
  ///
  /// Preserves line numbers by avoiding extra newline insertions.
  String instrument(String source) {
    if (source.isEmpty) return source;

    final out = StringBuffer();
    final n = source.length;
    var i = 0;

    // Tracks whether a `/` at the current position starts a regex literal
    // rather than division.
    var canStartRegex = true;

    // Current block brace nesting depth outside template interpolations.
    var braceDepth = 0;

    // Brace depths awaiting the trailing `while (...)` of a `do { ... } while (...)`.
    final pendingDoWhileBraceDepths = <int>[];
    var expectImmediateDoWhile = false;

    // Stack for `${ ... }` expressions inside template literals.
    // Value is the brace nesting depth inside that interpolation.
    final templateExprBraceDepths = <int>[];

    while (i < n) {
      final ch = source.codeUnitAt(i);

      // 1. If we are closing a template expression `${ ... }`, resume template scanning.
      if (ch == 0x7D /* } */ &&
          templateExprBraceDepths.isNotEmpty &&
          templateExprBraceDepths.last == 0) {
        out.write('}');
        i++;
        templateExprBraceDepths.removeLast();
        i = _scanTemplateLiteralTail(source, i, out, templateExprBraceDepths);
        canStartRegex = false;
        continue;
      }

      // 2. Whitespace
      if (_isWhitespace(ch)) {
        out.writeCharCode(ch);
        i++;
        continue;
      }

      // 3. Comments
      if (ch == 0x2F /* / */ && i + 1 < n) {
        final next = source.codeUnitAt(i + 1);
        if (next == 0x2F /* // */ ) {
          i = _scanLineComment(source, i, out);
          continue;
        }
        if (next == 0x2A /* * */ ) {
          i = _scanBlockComment(source, i, out);
          continue;
        }
        if (canStartRegex) {
          i = _scanRegexLiteral(source, i, out);
          canStartRegex = false;
          continue;
        }
      }

      // 4. String literals
      if (ch == 0x27 /* ' */ || ch == 0x22 /* " */ ) {
        i = _scanQuotedString(source, i, ch, out);
        canStartRegex = false;
        continue;
      }

      // 5. Template literal
      if (ch == 0x60 /* ` */ ) {
        out.write('`');
        i++;
        i = _scanTemplateLiteralTail(source, i, out, templateExprBraceDepths);
        canStartRegex = false;
        continue;
      }

      // 6. Braces
      if (ch == 0x7B /* { */ ) {
        if (templateExprBraceDepths.isNotEmpty) {
          templateExprBraceDepths[templateExprBraceDepths.length - 1]++;
        } else {
          braceDepth++;
        }
        out.write('{');
        i++;
        canStartRegex = true;
        continue;
      }
      if (ch == 0x7D /* } */ ) {
        if (templateExprBraceDepths.isNotEmpty) {
          templateExprBraceDepths[templateExprBraceDepths.length - 1]--;
        } else {
          if (braceDepth > 0) braceDepth--;
          if (pendingDoWhileBraceDepths.isNotEmpty &&
              pendingDoWhileBraceDepths.last == braceDepth) {
            expectImmediateDoWhile = true;
          }
        }
        out.write('}');
        i++;
        canStartRegex = true;
        continue;
      }

      // 7. Identifiers & keywords (`while`, `for`, `do`)
      if (_isIdentStart(ch)) {
        final start = i;
        i++;
        while (i < n && _isIdentPart(source.codeUnitAt(i))) {
          i++;
        }
        final word = source.substring(start, i);
        final isPropertyAccess = _isPrecededByDot(source, start);

        if (!isPropertyAccess && word == 'while') {
          if (expectImmediateDoWhile &&
              pendingDoWhileBraceDepths.isNotEmpty &&
              pendingDoWhileBraceDepths.last == braceDepth) {
            expectImmediateDoWhile = false;
            pendingDoWhileBraceDepths.removeLast();
            out.write('while');
            var cursor = _copyTrivia(source, i, out);
            if (cursor < n && source.codeUnitAt(cursor) == 0x28 /* ( */ ) {
              cursor = _copyBalancedParens(source, cursor, out);
            }
            i = cursor;
            canStartRegex = true;
            continue;
          }

          out.write('while');
          var cursor = _copyTrivia(source, i, out);
          if (cursor < n && source.codeUnitAt(cursor) == 0x28 /* ( */ ) {
            final afterParen = _copyBalancedParens(source, cursor, out);
            cursor = _copyTrivia(source, afterParen, out);
            if (cursor < n && source.codeUnitAt(cursor) == 0x7B /* { */ ) {
              braceDepth++;
            }
            i = _injectIntoLoopBody(source, cursor, out);
            canStartRegex = true;
            continue;
          }
          i = cursor;
          canStartRegex = true;
          continue;
        }

        if (!isPropertyAccess && word == 'for') {
          out.write('for');
          var cursor = _copyTrivia(source, i, out);
          if (_matchesKeywordAt(source, cursor, 'await')) {
            out.write('await');
            cursor = _copyTrivia(source, cursor + 5, out);
          }

          if (cursor < n && source.codeUnitAt(cursor) == 0x28 /* ( */ ) {
            final afterParen = _copyBalancedParens(source, cursor, out);
            cursor = _copyTrivia(source, afterParen, out);
            if (cursor < n && source.codeUnitAt(cursor) == 0x7B /* { */ ) {
              braceDepth++;
            }
            i = _injectIntoLoopBody(source, cursor, out);
            canStartRegex = true;
            continue;
          }
          i = cursor;
          canStartRegex = true;
          continue;
        }

        if (!isPropertyAccess && word == 'do') {
          out.write('do');
          final cursor = _copyTrivia(source, i, out);
          if (cursor < n && source.codeUnitAt(cursor) == 0x7B /* { */ ) {
            pendingDoWhileBraceDepths.add(braceDepth);
            braceDepth++;
            out.write('{');
            out.write(guardCall);
            i = cursor + 1;
            canStartRegex = true;
            continue;
          } else if (cursor < n) {
            // `do stmt; while (cond);` without braces -> wrap single statement
            pendingDoWhileBraceDepths.add(braceDepth);
            i = _injectIntoSingleStatementBody(source, cursor, out);
            expectImmediateDoWhile = true;
            canStartRegex = true;
            continue;
          }
          i = cursor;
          canStartRegex = true;
          continue;
        }

        expectImmediateDoWhile = false;
        out.write(word);
        canStartRegex = _keywordAllowsRegexAfter(word);
        continue;
      }

      expectImmediateDoWhile = false;

      // 8. Numbers
      if (_isDigit(ch)) {
        final start = i;
        i++;
        while (i < n &&
            (_isIdentPart(source.codeUnitAt(i)) ||
                source.codeUnitAt(i) == 0x2E /* . */ )) {
          i++;
        }
        out.write(source.substring(start, i));
        canStartRegex = false;
        continue;
      }

      // 9. Punctuation & operators
      out.writeCharCode(ch);
      if (ch == 0x29 /* ) */ || ch == 0x5D /* ] */ ) {
        canStartRegex = false;
      } else if (ch == 0x2B /* + */ &&
          i + 1 < n &&
          source.codeUnitAt(i + 1) == 0x2B) {
        out.write('+');
        i += 2;
        canStartRegex = false;
        continue;
      } else if (ch == 0x2D /* - */ &&
          i + 1 < n &&
          source.codeUnitAt(i + 1) == 0x2D) {
        out.write('-');
        i += 2;
        canStartRegex = false;
        continue;
      } else {
        canStartRegex = true;
      }
      i++;
    }

    return out.toString();
  }

  /// Injects [guardCall] at the start of a loop body starting at [cursor].
  int _injectIntoLoopBody(String source, int cursor, StringBuffer out) {
    final n = source.length;
    if (cursor >= n) return cursor;

    final ch = source.codeUnitAt(cursor);
    if (ch == 0x7B /* { */ ) {
      out.write('{');
      out.write(guardCall);
      // Note: `{` was not processed by main loop, so braceDepth doesn't change
      // for `while`/`for` because we only track braceDepth for `do` bodies in the
      // main loop when `{` is encountered inside the body!
      // Wait: since we consumed `{` here, `{` opened a block, and its matching `}`
      // WILL hit the main loop! So keep braceDepth balanced by scanning or not
      // consuming `{` here? Let's NOT consume `{` or handle it via main loop?
      // Actually: if we don't consume `{` here, main loop handles `{` (braceDepth++)
      // and we just write `{` + `guardCall`! Wait — if we return `cursor` and let
      // main loop handle `{`, main loop would write `{` again!
      // Instead, simply track pendingDoWhileBraceDepths only when `do` runs!
      // Wait: if `while` is INSIDE a `do { while (x) { ... } } while (y);`, the
      // `while`'s `{` consumed here wouldn't increment `braceDepth`, while its `}`
      // WOULD decrement `braceDepth`! GOOD CATCH!
      // Let's handle that by returning a record or simply NOT consuming `{` here?
      // Even cleaner: only decrement braceDepth if we didn't mismatch, OR pass
      // a `VoidCallback` / return `braceDelta`! Let's inspect below.
      return cursor + 1;
    }
    if (ch == 0x3B /* ; */ ) {
      out.write('{');
      out.write(guardCall);
      out.write('}');
      return cursor + 1;
    }
    return _injectIntoSingleStatementBody(source, cursor, out);
  }

  /// Wraps a brace-less single-statement loop body in `{ __jsLabTick(); <stmt> }`.
  int _injectIntoSingleStatementBody(
    String source,
    int cursor,
    StringBuffer out,
  ) {
    final n = source.length;
    out.write('{');
    out.write(guardCall);

    var i = cursor;
    var parenDepth = 0;
    var bracketDepth = 0;
    var braceDepth = 0;
    var canStartRegex = true;

    while (i < n) {
      final ch = source.codeUnitAt(i);
      if (_isWhitespace(ch)) {
        if (ch == 0x0A /* \n */ &&
            parenDepth == 0 &&
            bracketDepth == 0 &&
            braceDepth == 0) {
          final nextNonWs = _peekNonSpaceSameLineOrNext(source, i);
          if (nextNonWs == -1 ||
              (nextNonWs < n &&
                  source.codeUnitAt(nextNonWs) != 0x2E /* . */ &&
                  source.codeUnitAt(nextNonWs) != 0x3B /* ; */ )) {
            out.write('}');
            return i;
          }
        }
        out.writeCharCode(ch);
        i++;
        continue;
      }

      if (ch == 0x2F && i + 1 < n) {
        final next = source.codeUnitAt(i + 1);
        if (next == 0x2F) {
          i = _scanLineComment(source, i, out);
          continue;
        }
        if (next == 0x2A) {
          i = _scanBlockComment(source, i, out);
          continue;
        }
        if (canStartRegex) {
          i = _scanRegexLiteral(source, i, out);
          canStartRegex = false;
          continue;
        }
      }

      if (ch == 0x27 || ch == 0x22) {
        i = _scanQuotedString(source, i, ch, out);
        canStartRegex = false;
        continue;
      }

      if (ch == 0x28 /* ( */ ) {
        parenDepth++;
        out.write('(');
        i++;
        canStartRegex = true;
        continue;
      }
      if (ch == 0x29 /* ) */ ) {
        if (parenDepth > 0) parenDepth--;
        out.write(')');
        i++;
        canStartRegex = false;
        continue;
      }
      if (ch == 0x5B /* [ */ ) {
        bracketDepth++;
        out.write('[');
        i++;
        canStartRegex = true;
        continue;
      }
      if (ch == 0x5D /* ] */ ) {
        if (bracketDepth > 0) bracketDepth--;
        out.write(']');
        i++;
        canStartRegex = false;
        continue;
      }
      if (ch == 0x7B /* { */ ) {
        braceDepth++;
        out.write('{');
        i++;
        canStartRegex = true;
        continue;
      }
      if (ch == 0x7D /* } */ ) {
        if (braceDepth == 0 && parenDepth == 0 && bracketDepth == 0) {
          out.write('}');
          return i;
        }
        braceDepth--;
        out.write('}');
        i++;
        if (braceDepth == 0 && parenDepth == 0 && bracketDepth == 0) {
          out.write('}');
          return i;
        }
        canStartRegex = true;
        continue;
      }

      if (ch == 0x3B /* ; */ &&
          parenDepth == 0 &&
          bracketDepth == 0 &&
          braceDepth == 0) {
        out.write(';}');
        return i + 1;
      }

      out.writeCharCode(ch);
      canStartRegex = !_isIdentPart(ch);
      i++;
    }

    out.write('}');
    return i;
  }

  int _peekNonSpaceSameLineOrNext(String source, int index) {
    var i = index;
    while (i < source.length) {
      final ch = source.codeUnitAt(i);
      if (!_isWhitespace(ch)) return i;
      i++;
    }
    return -1;
  }

  int _copyBalancedParens(String source, int start, StringBuffer out) {
    final n = source.length;
    var i = start;
    var depth = 0;
    var canStartRegex = true;
    final templateDepths = <int>[];

    while (i < n) {
      final ch = source.codeUnitAt(i);

      if (ch == 0x7D && templateDepths.isNotEmpty && templateDepths.last == 0) {
        out.write('}');
        i++;
        templateDepths.removeLast();
        i = _scanTemplateLiteralTail(source, i, out, templateDepths);
        canStartRegex = false;
        continue;
      }

      if (ch == 0x2F && i + 1 < n) {
        final next = source.codeUnitAt(i + 1);
        if (next == 0x2F) {
          i = _scanLineComment(source, i, out);
          continue;
        }
        if (next == 0x2A) {
          i = _scanBlockComment(source, i, out);
          continue;
        }
        if (canStartRegex) {
          i = _scanRegexLiteral(source, i, out);
          canStartRegex = false;
          continue;
        }
      }

      if (ch == 0x27 || ch == 0x22) {
        i = _scanQuotedString(source, i, ch, out);
        canStartRegex = false;
        continue;
      }

      if (ch == 0x60) {
        out.write('`');
        i++;
        i = _scanTemplateLiteralTail(source, i, out, templateDepths);
        canStartRegex = false;
        continue;
      }

      if (ch == 0x7B && templateDepths.isNotEmpty) {
        templateDepths[templateDepths.length - 1]++;
      } else if (ch == 0x7D && templateDepths.isNotEmpty) {
        templateDepths[templateDepths.length - 1]--;
      }

      out.writeCharCode(ch);
      if (ch == 0x28 /* ( */ ) {
        depth++;
        canStartRegex = true;
      } else if (ch == 0x29 /* ) */ ) {
        depth--;
        canStartRegex = false;
        if (depth == 0) return i + 1;
      } else if (!_isWhitespace(ch)) {
        canStartRegex = !_isIdentPart(ch) && ch != 0x5D;
      }
      i++;
    }
    return i;
  }

  int _copyTrivia(String source, int start, StringBuffer out) {
    var i = start;
    final n = source.length;
    while (i < n) {
      final ch = source.codeUnitAt(i);
      if (_isWhitespace(ch)) {
        out.writeCharCode(ch);
        i++;
        continue;
      }
      if (ch == 0x2F && i + 1 < n) {
        final next = source.codeUnitAt(i + 1);
        if (next == 0x2F) {
          i = _scanLineComment(source, i, out);
          continue;
        }
        if (next == 0x2A) {
          i = _scanBlockComment(source, i, out);
          continue;
        }
      }
      break;
    }
    return i;
  }

  int _scanLineComment(String source, int start, StringBuffer out) {
    var i = start;
    while (i < source.length) {
      final ch = source.codeUnitAt(i);
      out.writeCharCode(ch);
      i++;
      if (ch == 0x0A /* \n */ ) break;
    }
    return i;
  }

  int _scanBlockComment(String source, int start, StringBuffer out) {
    var i = start + 2;
    out.write('/*');
    while (i < source.length) {
      final ch = source.codeUnitAt(i);
      out.writeCharCode(ch);
      if (ch == 0x2A /* * */ &&
          i + 1 < source.length &&
          source.codeUnitAt(i + 1) == 0x2F /* / */ ) {
        out.write('/');
        return i + 2;
      }
      i++;
    }
    return i;
  }

  int _scanQuotedString(String source, int start, int quote, StringBuffer out) {
    var i = start + 1;
    out.writeCharCode(quote);
    while (i < source.length) {
      final ch = source.codeUnitAt(i);
      out.writeCharCode(ch);
      if (ch == 0x5C /* \ */ && i + 1 < source.length) {
        out.writeCharCode(source.codeUnitAt(i + 1));
        i += 2;
        continue;
      }
      i++;
      if (ch == quote) break;
    }
    return i;
  }

  int _scanTemplateLiteralTail(
    String source,
    int start,
    StringBuffer out,
    List<int> templateDepths,
  ) {
    var i = start;
    while (i < source.length) {
      final ch = source.codeUnitAt(i);
      if (ch == 0x5C /* \ */ && i + 1 < source.length) {
        out.writeCharCode(ch);
        out.writeCharCode(source.codeUnitAt(i + 1));
        i += 2;
        continue;
      }
      if (ch == 0x24 /* $ */ &&
          i + 1 < source.length &&
          source.codeUnitAt(i + 1) == 0x7B /* { */ ) {
        out.write(r'${');
        templateDepths.add(0);
        return i + 2;
      }
      out.writeCharCode(ch);
      i++;
      if (ch == 0x60 /* ` */ ) break;
    }
    return i;
  }

  int _scanRegexLiteral(String source, int start, StringBuffer out) {
    var i = start + 1;
    var inCharClass = false;
    out.write('/');
    while (i < source.length) {
      final ch = source.codeUnitAt(i);
      out.writeCharCode(ch);
      if (ch == 0x5C /* \ */ && i + 1 < source.length) {
        out.writeCharCode(source.codeUnitAt(i + 1));
        i += 2;
        continue;
      }
      if (ch == 0x5B /* [ */ ) {
        inCharClass = true;
      } else if (ch == 0x5D /* ] */ ) {
        inCharClass = false;
      } else if (ch == 0x2F /* / */ && !inCharClass) {
        i++;
        while (i < source.length && _isIdentPart(source.codeUnitAt(i))) {
          out.writeCharCode(source.codeUnitAt(i));
          i++;
        }
        return i;
      } else if (ch == 0x0A /* \n */ ) {
        return i + 1;
      }
      i++;
    }
    return i;
  }

  bool _isPrecededByDot(String source, int identStart) {
    var j = identStart - 1;
    while (j >= 0 && _isWhitespace(source.codeUnitAt(j))) {
      j--;
    }
    return j >= 0 && source.codeUnitAt(j) == 0x2E /* . */;
  }

  bool _matchesKeywordAt(String source, int index, String keyword) {
    if (index + keyword.length > source.length) return false;
    if (source.substring(index, index + keyword.length) != keyword) {
      return false;
    }
    final after = index + keyword.length;
    return after >= source.length || !_isIdentPart(source.codeUnitAt(after));
  }

  bool _keywordAllowsRegexAfter(String word) => const {
    'return',
    'throw',
    'case',
    'else',
    'do',
    'yield',
    'await',
    'typeof',
    'void',
    'delete',
    'in',
    'of',
    'instanceof',
    'new',
  }.contains(word);

  bool _isWhitespace(int ch) =>
      ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x0D;

  bool _isDigit(int ch) => ch >= 0x30 && ch <= 0x39;

  bool _isIdentStart(int ch) =>
      (ch >= 0x41 && ch <= 0x5A) ||
      (ch >= 0x61 && ch <= 0x7A) ||
      ch == 0x5F /* _ */ ||
      ch == 0x24 /* $ */;

  bool _isIdentPart(int ch) => _isIdentStart(ch) || _isDigit(ch);
}
