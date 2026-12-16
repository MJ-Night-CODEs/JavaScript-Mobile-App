import '../../sandbox_prototype/domain/playground_workspace.dart';
import '../data/program_library.dart';
import 'program_models.dart';

/// The JS Compiler project for [program].
PlaygroundWorkspace workspaceForProgram(ProgramExample program) {
  return PlaygroundWorkspace(
    templateId: 'program_${program.id}',
    title: program.title,
    activeFile: 'main.js',
    files: {
      'main.js': program.js,
      'index.html':
          program.html ??
          '<main>\n  <h1>${program.title}</h1>\n'
              '  <p>This program prints to the Console tab.</p>\n</main>',
      'styles.css': program.usesPage ? '$programPageCss\n${program.css ?? ''}' : 'body {\n  font-family: system-ui, sans-serif;\n  margin: 16px;\n}\n',
    },
  );
}
