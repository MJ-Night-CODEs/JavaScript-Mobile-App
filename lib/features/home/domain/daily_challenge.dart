import 'package:flutter/foundation.dart';

/// Offline bundled daily predict-before-run challenge.
@immutable
class DailyChallenge {
  const DailyChallenge({
    required this.id,
    required this.topic,
    required this.levelLabel,
    required this.prompt,
    required this.codeSnippet,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String topic;
  final String levelLabel;
  final String prompt;
  final String codeSnippet;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Bundled offline daily challenges verified against V8 / ECMAScript rules.
class DailyChallengeBank {
  const DailyChallengeBank._();

  static const List<DailyChallenge> challenges = [
    DailyChallenge(
      id: 'dc_reference_vs_value',
      topic: 'Primitives vs References',
      levelLabel: 'Level 1 • Foundations',
      prompt: 'What do you expect JavaScript to log on the last line?',
      codeSnippet: '''
const a = { count: 1 };
const b = a;
b.count = 5;
console.log(a.count);''',
      options: ['1', '5', 'undefined', 'TypeError'],
      correctIndex: 1,
      explanation: 'Objects are assigned by sharing a reference. Both `a` and `b` point to the same object in memory, so mutating `b.count` mutates the single shared object seen through `a.count` (5).',
    ),
    DailyChallenge(
      id: 'dc_let_tdz',
      topic: 'Temporal Dead Zone',
      levelLabel: 'Level 2 • Internal Mechanics',
      prompt: 'What happens when this code runs?',
      codeSnippet: '''
console.log(value);
let value = 10;''',
      options: [
        'Logs undefined',
        'Logs 10',
        'Throws ReferenceError',
        'Throws SyntaxError',
      ],
      correctIndex: 2,
      explanation: '`let` bindings are allocated when entering the scope, but remain uninitialized in the Temporal Dead Zone (TDZ) until the `let value = 10` statement executes—reading early throws a ReferenceError.',
    ),
    DailyChallenge(
      id: 'dc_event_loop_order',
      topic: 'Event Loop & Microtasks',
      levelLabel: 'Level 3 • Async JS',
      prompt: 'In what order do the numbers log?',
      codeSnippet: '''
console.log(1);
setTimeout(() => console.log(2), 0);
Promise.resolve().then(() => console.log(3));
console.log(4);''',
      options: ['1, 2, 3, 4', '1, 4, 3, 2', '1, 3, 4, 2', '1, 4, 2, 3'],
      correctIndex: 1,
      explanation: 'Synchronous code runs first (1, 4). When the call stack empties, the microtask queue drains completely before the next macrotask—so the Promise callback (3) runs before setTimeout (2).',
    ),
    DailyChallenge(
      id: 'dc_closure_counter',
      topic: 'Closures',
      levelLabel: 'Level 2 • Internal Mechanics',
      prompt: 'What does the second call log?',
      codeSnippet: '''
function makeCounter() {
  let n = 0;
  return () => ++n;
}
const inc = makeCounter();
inc();
console.log(inc());''',
      options: ['0', '1', '2', 'undefined'],
      correctIndex: 2,
      explanation: 'The returned arrow function retains a live lexical environment reference to `n` even after `makeCounter()` finishes. The first call increments `n` to 1; the second increments it to 2.',
    ),
    DailyChallenge(
      id: 'dc_type_coercion',
      topic: 'Type Coercion',
      levelLabel: 'Level 1 • Foundations',
      prompt: 'What does JavaScript evaluate this expression to?',
      codeSnippet: "console.log('5' - 2, '5' + 2);",
      options: ['3, 7', "3, '52'", "'52', 3", 'NaN, 7'],
      correctIndex: 1,
      explanation: 'The `-` operator always converts operands to numbers (`5 - 2 = 3`), whereas `+` performs string concatenation if either operand is a string (`"5" + "2" = "52"`).',
    ),
  ];

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DailyChallenge forDate(DateTime date) {
    final daysSinceEpoch = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(2026, 1, 1)).inDays.abs();
    return challenges[daysSinceEpoch % challenges.length];
  }
}
