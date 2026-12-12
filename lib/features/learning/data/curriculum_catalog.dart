import '../domain/curriculum_models.dart';
import 'level1/module1_runtime_and_syntax.dart';
import 'level1/module2_bindings_and_types.dart';
import 'level1/module3_logic_and_problem_solving.dart';

/// Locally bundled curriculum currently available in the learning flow.
final level1Modules = <CurriculumModule>[
  level1Module1,
  level1Module2,
  level1Module3,
  level1Module4,
  level1Module5,
];

List<Lesson> get availableLessons =>
    [for (final module in level1Modules) ...module.lessons]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

Lesson? lessonById(String id) {
  for (final lesson in availableLessons) {
    if (lesson.id == id) return lesson;
  }
  return null;
}
