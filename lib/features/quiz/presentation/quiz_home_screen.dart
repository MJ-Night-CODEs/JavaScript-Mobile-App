import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/adaptive_layout.dart';
import '../../engagement/application/engagement_controller.dart';
import '../data/quiz_bank.dart';
import '../domain/quiz_models.dart';
import 'quiz_session_screen.dart';

/// Quiz topics, the mixed challenge, and the learner's quiz statistics.
class QuizHomeScreen extends ConsumerWidget {
  const QuizHomeScreen({super.key});

  static const mixedTopicId = 'mixed';
  static const mixedLength = 10;

  void _start(BuildContext context, QuizTopic topic) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuizSessionScreen(
          topicId: topic.id,
          title: topic.title,
          questions: topic.questions,
        ),
      ),
    );
  }

  void _startMixed(BuildContext context) {
    final all = allQuizQuestions..shuffle(Random());
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuizSessionScreen(
          topicId: mixedTopicId,
          title: 'Mixed challenge',
          questions: all.take(mixedLength).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(engagementProvider);
    final today = ref.watch(clockProvider)();
    final theme = Theme.of(context);
    final brand = theme.colorScheme.primary;
    final accuracy = stats.questionsAnswered == 0
        ? null
        : (stats.questionsCorrect * 100 / stats.questionsAnswered).round();
    final largeText = usesLargeText(context);
    final start = FilledButton(
      onPressed: () => _startMixed(context),
      child: const Text('Start'),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Card(
          // The toolbar's deep emerald keeps white text readable in dark
          // mode, where the primary colour is a light green.
          color: theme.appBarTheme.backgroundColor ?? brand,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: StatGroup(
              spacing: 0,
              iconColor: Colors.white,
              valueStyle: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
              labelStyle: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white70,
              ),
              items: [
                StatItem(
                  value: '${stats.quizzesCompleted}',
                  label: 'Quizzes',
                  icon: Icons.task_alt,
                ),
                StatItem(
                  value: accuracy == null ? '–' : '$accuracy%',
                  label: 'Accuracy',
                  icon: Icons.track_changes,
                ),
                StatItem(
                  value: '${stats.currentStreak(today)}',
                  label: 'Day streak',
                  icon: Icons.local_fire_department,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(Icons.shuffle, color: brand),
            ),
            title: const Text(
              'Mixed challenge',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$mixedLength random questions from all '
                  '${allQuizQuestions.length}'
                  '${stats.quizBest[mixedTopicId] == null ? '' : ' • Best ${stats.quizBest[mixedTopicId]}%'}',
                ),
                // Below the text when large text leaves no room beside it.
                if (largeText) ...[const SizedBox(height: 8), start],
              ],
            ),
            trailing: largeText ? null : start,
          ),
        ),
        const SizedBox(height: 16),
        Text('Topics', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final topic in quizTopics)
          _TopicCard(
            topic: topic,
            best: stats.quizBest[topic.id],
            onTap: () => _start(context, topic),
          ),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.best,
    required this.onTap,
  });

  final QuizTopic topic;
  final int? best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(topic.icon, color: colors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(topic.description),
                    const SizedBox(height: 8),
                    // Wraps onto two lines when large text needs the room.
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${topic.questions.length} questions',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        if (best != null) ...[
                          SizedBox(
                            width: 96,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: best! / 100,
                                minHeight: 6,
                              ),
                            ),
                          ),
                          Text(
                            'Best $best%',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ] else
                          Text(
                            'Not taken yet',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
