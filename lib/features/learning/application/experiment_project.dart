import '../../sandbox/domain/virtual_file.dart';
import '../domain/curriculum_models.dart';

/// The sandbox project for a lesson's experiment: its page, styles, script and
/// any extra files, with `main.js` loaded as a module only when the
/// experiment asks for it.
VirtualProject experimentProject(Lesson lesson) {
  final experiment = lesson.experiment;
  return VirtualProject(
    id: 'lesson_${lesson.id}',
    name: lesson.title,
    useEsModules: experiment.useModules,
    files: [
      VirtualFile(
        path: 'index.html',
        type: VirtualFileType.html,
        content: experiment.starterHtml,
      ),
      VirtualFile(
        path: 'styles.css',
        type: VirtualFileType.css,
        content: experiment.starterCss,
      ),
      VirtualFile(
        path: 'main.js',
        type: VirtualFileType.javascript,
        content: experiment.starterJs,
      ),
      for (final extra in experiment.extraFiles.entries)
        VirtualFile(
          path: extra.key,
          type:
              VirtualFileType.fromPath(extra.key) ?? VirtualFileType.javascript,
          content: extra.value,
        ),
    ],
  );
}
