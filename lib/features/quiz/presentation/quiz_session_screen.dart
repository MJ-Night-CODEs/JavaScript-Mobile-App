import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../app_actions/data/app_actions.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../monetization/application/ads_controller.dart';
import '../domain/quiz_models.dart';

/// One quiz run: questions in random order with shuffled options, instant
/// feedback with an explanation, then a score and a review of mistakes.
class QuizSessionScreen extends ConsumerStatefulWidget {
  const QuizSessionScreen({
    super.key,
    required this.topicId,
    required this.title,
    required this.questions,
    this.random,
  });

  final String topicId;
  final String title;
  final List<QuizQuestion> questions;

  /// Fixed in tests to make the order predictable.
  final Random? random;

  @override
  ConsumerState<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _Round {
  _Round(this.question, this.order);

  final QuizQuestion question;

  /// Display position → index into [QuizQuestion.options].
  final List<int> order;
  int? chosen; // index into question.options

  bool get answered => chosen != null;
  bool get correct => chosen == question.answer;
}

class _QuizSessionScreenState extends ConsumerState<QuizSessionScreen> {
  late List<_Round> _rounds;
  int _index = 0;
  QuizRecord? _result;

  @override
  void initState() {
    super.initState();
    _deal();
  }

  void _deal() {
    final random = widget.random ?? Random();
    final questions = [...widget.questions]..shuffle(random);
    _rounds = [
      for (final question in questions)
        _Round(
          question,
          List.generate(question.options.length, (i) => i)..shuffle(random),
        ),
    ];
    _index = 0;
    _result = null;
  }

  void _choose(int optionIndex) {
    final round = _rounds[_index];
    if (round.answered) return;
    setState(() => round.chosen = optionIndex);
  }

  void _next() {
    if (_index < _rounds.length - 1) {
      setState(() => _index++);
      return;
    }
    _finish();
  }

  void _finish() {
    final correct = _rounds.where((r) => r.correct).length;
    final engagement = ref.read(engagementProvider.notifier);
    final record = engagement.recordQuiz(
      topicId: widget.topicId,
      correct: correct,
      total: _rounds.length,
    );
    setState(() => _result = record);
    // A natural break: the only place a full-screen ad may appear.
    ref.read(adsProvider.notifier).onQuizFinished();
    if (engagement.shouldAskForReview(percent: record.percent)) {
      engagement.markReviewAsked();
      ref.read(appActionsProvider).requestReview();
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: LabColors.headerGradient),
        ),
        actions: [
          if (result == null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: LabPill(
                  label: '${_index + 1} / ${_rounds.length}',
                  background: Colors.white.withValues(alpha: 0.1),
                  foreground: LabColors.mint,
                ),
              ),
            ),
        ],
      ),
      body: AmbientBackground(
        child: result == null ? _buildQuestion(context) : _buildResults(result),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final round = _rounds[_index];
    final question = round.question;
    final theme = Theme.of(context);
    final monospace =
        question.kind == QuizKind.output ||
        question.options.any((o) => o.contains('\n'));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: LinearProgressIndicator(
            value: (_index + (round.answered ? 1 : 0)) / _rounds.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            semanticsLabel: 'Quiz progress',
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey('quiz-question-$_index'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                question.prompt,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (question.code != null) ...[
                const SizedBox(height: 8),
                CodeBlock(code: question.code!, allowTokenTaps: false),
              ],
              const SizedBox(height: 12),
              for (final optionIndex in round.order)
                _OptionTile(
                  text: question.options[optionIndex],
                  monospace: monospace,
                  state: !round.answered
                      ? _OptionState.idle
                      : optionIndex == question.answer
                      ? _OptionState.correct
                      : optionIndex == round.chosen
                      ? _OptionState.wrong
                      : _OptionState.dimmed,
                  onTap: () => _choose(optionIndex),
                ),
              if (round.answered) ...[
                const SizedBox(height: 8),
                _Explanation(
                  correct: round.correct,
                  text: question.explanation,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: _next,
                  icon: Icon(
                    _index < _rounds.length - 1
                        ? Icons.arrow_forward
                        : Icons.flag_outlined,
                  ),
                  label: Text(
                    _index < _rounds.length - 1
                        ? 'Next question'
                        : 'See results',
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResults(QuizRecord result) {
    final theme = Theme.of(context);
    final correct = _rounds.where((r) => r.correct).length;
    final mistakes = _rounds.where((r) => !r.correct).toList();
    final (headline, icon) = switch (result.percent) {
      >= 90 => ('Outstanding!', Icons.emoji_events),
      >= 70 => ('Great work!', Icons.thumb_up_alt_outlined),
      >= 50 => ('Good effort', Icons.trending_up),
      _ => ('Keep practising', Icons.school_outlined),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      children: [
        LabCard(
          gradient: LabColors.heroGradient,
          borderColor: LabColors.mint.withValues(alpha: 0.4),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
          child: Column(
            children: [
              ProgressRing(
                value: result.percent / 100,
                size: 132,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 26, color: LabColors.lime),
                    CountUpText(
                      value: result.percent,
                      suffix: '%',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                headline,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$correct of ${_rounds.length} correct',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFE3ECF2),
                ),
              ),
            ],
          ),
        ),
        if (result.newBest && result.previousBest != null) ...[
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: const Icon(Icons.star),
              label: Text('New best! Previous: ${result.previousBest}%'),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => setState(_deal),
                icon: const Icon(Icons.replay),
                label: const Text('Try again'),
              ),
            ),
          ],
        ),
        if (mistakes.isNotEmpty) ...[
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Review your mistakes',
            icon: Icons.rule_rounded,
          ),
          for (final round in mistakes) _MistakeCard(round: round),
        ],
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.text,
    required this.monospace,
    required this.state,
    required this.onTap,
  });

  final String text;
  final bool monospace;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (border, fill, icon) = switch (state) {
      _OptionState.idle => (
        colors.outlineVariant,
        colors.surfaceContainerLow,
        null,
      ),
      _OptionState.correct => (
        Colors.green.shade600,
        Colors.green.withValues(alpha: 0.12),
        Icons.check_circle,
      ),
      _OptionState.wrong => (
        Colors.red.shade600,
        Colors.red.withValues(alpha: 0.10),
        Icons.cancel,
      ),
      _OptionState.dimmed => (colors.outlineVariant, null, null),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        enabled: state == _OptionState.idle,
        child: Material(
          color: fill ?? Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: border,
              width: state == _OptionState.idle ? 1 : 2,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: state == _OptionState.idle ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontFamily: monospace ? 'monospace' : null,
                        fontSize: 16,
                        color: state == _OptionState.dimmed
                            ? colors.onSurfaceVariant
                            : null,
                      ),
                    ),
                  ),
                  if (icon != null) Icon(icon, color: border),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.correct, required this.text});

  final bool correct;
  final String text;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = correct
        ? (dark ? Colors.green.shade400 : Colors.green.shade700)
        : (dark ? Colors.red.shade300 : Colors.red.shade700);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct
                      ? Icons.check_circle_outline
                      : Icons.lightbulb_outline,
                  color: color,
                ),
                const SizedBox(width: 8),
                Text(
                  correct ? 'Correct' : 'Not quite',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _MistakeCard extends StatelessWidget {
  const _MistakeCard({required this.round});

  final _Round round;

  @override
  Widget build(BuildContext context) {
    final question = round.question;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question.prompt, style: theme.textTheme.titleSmall),
            if (question.code != null)
              CodeBlock(code: question.code!, allowTokenTaps: false),
            const SizedBox(height: 4),
            Text(
              'Your answer: ${question.options[round.chosen!]}',
              style: TextStyle(
                color: dark ? Colors.red.shade300 : Colors.red.shade700,
              ),
            ),
            Text(
              'Correct: ${question.correctOption}',
              style: TextStyle(
                color: dark ? Colors.green.shade300 : Colors.green.shade700,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(question.explanation),
          ],
        ),
      ),
    );
  }
}
