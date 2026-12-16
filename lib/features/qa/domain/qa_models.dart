import 'package:flutter/foundation.dart';

/// A common learner or interview question with a short, complete answer.
@immutable
class QaEntry {
  const QaEntry({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
    this.code,
    this.output,
    this.keywords = const [],
  });

  final String id;
  final String category;
  final String question;

  /// Paragraphs separated by blank lines.
  final String answer;
  final String? code;

  /// What [code] prints. Only console examples have one; they can be opened
  /// in the JS Compiler. Checked by the content verification script.
  final String? output;

  /// Extra search words that do not appear in the text.
  final List<String> keywords;

  bool get runnable => code != null && output != null;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return question.toLowerCase().contains(q) ||
        answer.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        (code?.toLowerCase().contains(q) ?? false) ||
        keywords.any((k) => k.toLowerCase().contains(q));
  }
}
