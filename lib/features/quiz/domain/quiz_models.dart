import 'package:material_ui/material_ui.dart';

/// How a question's answer can be checked automatically.
enum QuizKind {
  /// A fact or idea; the answer is reviewed by hand.
  concept,

  /// "What does this print?": [QuizQuestion.code] runs in plain JavaScript
  /// and its console lines, joined with new lines, equal the right option.
  /// Checked by the content verification script.
  output,
}

@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
    this.code,
    this.kind = QuizKind.concept,
  });

  final String id;
  final String prompt;
  final String? code;

  /// Possible answers; shuffled when shown.
  final List<String> options;

  /// Index into [options] of the right answer.
  final int answer;
  final String explanation;
  final QuizKind kind;

  String get correctOption => options[answer];
}

@immutable
class QuizTopic {
  const QuizTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.questions,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final List<QuizQuestion> questions;
}
