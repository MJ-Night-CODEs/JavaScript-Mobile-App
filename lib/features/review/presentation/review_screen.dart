import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../../core/widgets/prose_text.dart';
import '../../engagement/application/engagement_controller.dart';
import '../domain/review_schedule.dart';

/// Asks the due review questions one at a time. Each answer is saved like a
/// lesson answer, so the schedule moves on: right comes back later, wrong
/// comes back tomorrow.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.questions});

  final List<ReviewQuestion> questions;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  var _index = 0;
  int? _selected;
  var _checked = false;
  var _right = 0;
  var _saving = false;
  String? _error;

  ReviewQuestion get _question => widget.questions[_index];
  bool get _finished => _index >= widget.questions.length;

  Future<void> _check() async {
    final selected = _selected;
    if (selected == null || _saving) return;
    final q = _question;
    final correct = selected == q.correctIndex;
    setState(() => _saving = true);
    final now = ref.read(clockProvider)();
    try {
      await ref
          .read(learningRepositoryProvider)
          .saveAssessmentAttempt(
            AssessmentAttemptRecord(
              id: '${q.assessmentId}_review_${now.microsecondsSinceEpoch}',
              assessmentId: q.assessmentId,
              lessonId: q.lessonId,
              conceptTag: q.conceptTag,
              attemptType: 'review',
              passed: correct,
              score: correct ? 1 : 0,
              hintsUsed: 0,
              submittedAnswer: '$selected',
              createdAt: now,
            ),
          );
      ref.read(engagementProvider.notifier).recordActivity();
      if (!mounted) return;
      setState(() {
        _checked = true;
        _saving = false;
        _error = null;
        if (correct) _right++;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Your answer could not be saved: $e';
        });
      }
    }
  }

  Future<void> _next() async {
    final last = _index == widget.questions.length - 1;
    if (last) {
      final now = ref.read(clockProvider)();
      try {
        await ref
            .read(learningRepositoryProvider)
            .logActivity(
              ActivityLogRecord(
                id: 'review_${now.microsecondsSinceEpoch}',
                activityType: 'review',
                targetId: 'review',
                title: 'Review: $_right of ${widget.questions.length} right',
                detail: _right == widget.questions.length
                    ? 'Every missed question answered right.'
                    : 'Missed questions come back tomorrow.',
                createdAt: now,
              ),
            );
      } catch (_) {
        // The answers are saved; a missing log line is not worth an error.
      }
    }
    if (!mounted) return;
    setState(() {
      _index++;
      _selected = null;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.questions.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review'),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: LabColors.headerGradient),
        ),
        actions: [
          if (!_finished)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: LabPill(
                  label: '${_index + 1} of $total',
                  background: Colors.white.withValues(alpha: 0.1),
                  foreground: LabColors.mint,
                ),
              ),
            ),
        ],
      ),
      body: AmbientBackground(
        child: SafeArea(
          child: _finished ? _summary(context) : _questionView(context),
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = widget.questions.length;
    final all = _right == total;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              all ? Icons.emoji_events_outlined : Icons.replay,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              '$_right of $total right',
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              all
                  ? 'Each one comes back once more after a longer gap, '
                        'until it sticks.'
                  : 'The ones you missed come back tomorrow. The rest come '
                        'back after a longer gap.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: 'Done',
              icon: Icons.check_rounded,
              trailing: false,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _questionView(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = AppTheme.semanticsOf(context);
    final q = _question;
    final last = _index == widget.questions.length - 1;
    final correct = _selected == q.correctIndex;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        LinearProgressIndicator(
          value: (_index + (_checked ? 1 : 0)) / widget.questions.length,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
        const SizedBox(height: 16),
        Text(
          'From “${q.lessonTitle}”',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        ProseText(q.prompt, style: theme.textTheme.titleMedium),
        if (q.code.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: semantics.codeSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: semantics.codeBorder),
            ),
            child: SelectableText(
              q.code,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: semantics.codeText,
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        RadioGroup<int>(
          groupValue: _selected,
          onChanged: (v) {
            if (!_checked) setState(() => _selected = v);
          },
          child: Column(
            children: [
              for (var i = 0; i < q.options.length; i++)
                ChoiceTile<int>(
                  value: i,
                  enabled: !_checked,
                  title: ProseText(q.options[i]),
                ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 8),
        if (!_checked)
          Align(
            alignment: Alignment.centerLeft,
            child: GradientButton(
              onPressed: _selected == null || _saving ? null : _check,
              icon: Icons.check_rounded,
              trailing: false,
              label: 'Check',
            ),
          )
        else ...[
          _Feedback(question: q, selected: _selected!, correct: correct),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: GradientButton(
              onPressed: _next,
              icon: last ? Icons.flag_outlined : null,
              trailing: !last,
              label: last ? 'Finish' : 'Next',
            ),
          ),
        ],
      ],
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({
    required this.question,
    required this.selected,
    required this.correct,
  });

  final ReviewQuestion question;
  final int selected;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = AppTheme.semanticsOf(context);
    final accent = correct ? semantics.success : theme.colorScheme.error;
    final wrongNote = question.wrongOptionFeedback[selected];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle_outline : Icons.info_outline,
                color: accent,
              ),
              const SizedBox(width: 8),
              Text(
                correct ? 'Correct' : 'Not quite',
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
          if (!correct) ...[
            const SizedBox(height: 8),
            ProseText(
              'Answer: ${question.options[question.correctIndex]}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (wrongNote != null && wrongNote.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              ProseText(wrongNote),
            ],
          ],
          if (question.explanation.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            ProseText(question.explanation),
          ],
        ],
      ),
    );
  }
}
