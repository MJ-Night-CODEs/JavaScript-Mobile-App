import '../domain/guided_project.dart';
import 'flashcards.dart';
import 'little_bookshop.dart';
import 'race_to_20.dart';

/// Guided projects in learning order.
final List<GuidedProject> guidedProjects = List.unmodifiable([
  raceTo20,
  flashcards,
  littleBookshop,
]);

GuidedProject? guidedProjectById(String id) {
  for (final project in guidedProjects) {
    if (project.id == id) return project;
  }
  return null;
}
