import 'package:flutter/foundation.dart';

enum ProgramLevel {
  beginner('Beginner'),
  intermediate('Intermediate');

  const ProgramLevel(this.label);
  final String label;
}

/// A complete, explained example program that runs in the JS Compiler.
@immutable
class ProgramExample {
  const ProgramExample({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.summary,
    required this.concepts,
    required this.js,
    required this.steps,
    this.html,
    this.css,
    this.expectedOutput,
  });

  final String id;
  final String title;
  final String category;
  final ProgramLevel level;

  /// What the program does, in one or two sentences.
  final String summary;

  /// The JavaScript ideas it practises, shown as chips.
  final List<String> concepts;

  /// main.js
  final String js;

  /// "How it works", one step per important part of the code.
  final List<String> steps;

  /// The page for interactive programs; null for console programs.
  final String? html;
  final String? css;

  /// The exact console output of a console program. Checked by the content
  /// verification script.
  final String? expectedOutput;

  bool get usesPage => html != null;
}
