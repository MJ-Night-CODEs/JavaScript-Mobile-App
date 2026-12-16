import 'curriculum_models.dart';

/// Offline, in-memory lesson search over titles, module names, key terms and
/// tappable code words.
///
/// Every word in the query must appear somewhere in a lesson. Results are
/// ranked so title matches come before matches found only in definitions,
/// then by curriculum order.
class LessonSearchIndex {
  LessonSearchIndex(List<Lesson> lessons)
    : _entries = [
        for (final lesson in lessons)
          _Entry(
            lesson: lesson,
            title: _normalize('${lesson.title} ${lesson.subtitle}'),
            body: _normalize(
              [
                lesson.moduleTitle,
                lesson.level.title,
                ...lesson.keyTerms.keys,
                ...lesson.tokenDefinitions.keys,
                lesson.legacyComparison?.bookChapter ?? '',
              ].join(' '),
            ),
          ),
      ];

  final List<_Entry> _entries;

  static String _normalize(String text) => text.toLowerCase();

  List<Lesson> search(String query) {
    final words = _normalize(query)
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return const [];

    final scored = <(Lesson, int)>[];
    for (final entry in _entries) {
      var score = 0;
      var allMatch = true;
      for (final word in words) {
        if (entry.title.contains(word)) {
          score += 3;
        } else if (entry.body.contains(word)) {
          score += 1;
        } else {
          allMatch = false;
          break;
        }
      }
      if (allMatch) scored.add((entry.lesson, score));
    }
    scored.sort((a, b) {
      final byScore = b.$2.compareTo(a.$2);
      return byScore != 0
          ? byScore
          : a.$1.orderIndex.compareTo(b.$1.orderIndex);
    });
    return [for (final item in scored) item.$1];
  }
}

class _Entry {
  const _Entry({required this.lesson, required this.title, required this.body});

  final Lesson lesson;
  final String title;
  final String body;
}
