import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/virtual_file.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/domain/playground_templates.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/domain/playground_workspace.dart';

PlaygroundWorkspace _ws(Map<String, String> files) => PlaygroundWorkspace(
  templateId: 'blank',
  files: {'main.js': '', 'index.html': '', 'styles.css': '', ...files},
  activeFile: 'main.js',
);

void main() {
  test('every template has the core files and a unique id', () {
    final ids = <String>{};
    for (final t in playgroundTemplates) {
      expect(ids.add(t.id), isTrue, reason: t.id);
      for (final core in PlaygroundWorkspace.coreFiles) {
        expect(t.files.containsKey(core), isTrue, reason: '${t.id}: $core');
      }
      for (final path in t.files.keys) {
        expect(VirtualFileType.fromPath(path), isNotNull, reason: path);
      }
      // Scripts must come from files: the sandbox CSP blocks inline code.
      final html = t.files['index.html']!;
      expect(html.contains('<script'), isFalse, reason: t.id);
      expect(RegExp(r'\son[a-z]+\s*=').hasMatch(html), isFalse, reason: t.id);
    }
  });

  test('inline <script> blocks are moved into served files', () {
    final ws = _ws({
      'index.html':
          '<p id="x"></p>\n<script>\nconsole.log("hi");\n</script>\n'
          '<script type="module">import "./a.js";</script>\n'
          '<script src="./keep.js"></script>',
    });
    final (:project, :notes) = ws.toProject();
    final html = project.fileAt('index.html')!.content;
    expect(html, contains('<script src="./inline-script-1.js"></script>'));
    expect(
      html,
      contains('<script type="module" src="./inline-script-2.js"></script>'),
    );
    expect(html, contains('<script src="./keep.js"></script>'));
    expect(
      project.fileAt('inline-script-1.js')!.content,
      '\nconsole.log("hi");\n',
    );
    expect(
      project.fileAt('inline-script-2.js')!.type,
      VirtualFileType.javascript,
    );
    expect(notes.single, contains('Moved 2 inline <script> blocks'));
  });

  test(
    'inline event handlers produce a warning instead of failing silently',
    () {
      final ws = _ws({
        'index.html': '<button onclick="go()">Go</button><img onerror=\'x\'>',
      });
      final notes = ws.toProject().notes;
      expect(notes.single, contains('onclick'));
      expect(notes.single, contains('onerror'));
      expect(notes.single, contains('addEventListener'));
    },
  );

  test('templates run as projects without notes', () {
    for (final t in playgroundTemplates) {
      final (:project, :notes) = PlaygroundWorkspace.fromTemplate(t)
          .toProject();
      expect(notes, isEmpty, reason: t.id);
      expect(project.fileAt('main.js'), isNotNull);
      expect(project.id, startsWith('compiler_'));
    }
  });

  test('new file names are validated', () {
    final ws = _ws({});
    expect(ws.validateNewFileName('utils.js'), 'utils.js');
    expect(ws.validateNewFileName(' lib/math.js '), 'lib/math.js');
    expect(
      () => ws.validateNewFileName('main.js'),
      throwsA(isA<VirtualPathException>()),
    );
    expect(
      () => ws.validateNewFileName('notes.txt'),
      throwsA(isA<VirtualPathException>()),
    );
    expect(
      () => ws.validateNewFileName('../x.js'),
      throwsA(isA<VirtualPathException>()),
    );
    expect(
      () => ws.validateNewFileName('__jslab_x.js'),
      throwsA(isA<VirtualPathException>()),
    );
  });

  test('added files open, core files cannot be removed', () {
    final added = _ws({}).addFile('utils.js');
    expect(added.activeFile, 'utils.js');
    expect(added.files['utils.js'], contains('export function'));
    expect(added.removeFile('main.js').files.containsKey('main.js'), isTrue);
    final removed = added.removeFile('utils.js');
    expect(removed.files.containsKey('utils.js'), isFalse);
    expect(removed.activeFile, 'main.js');
  });

  test('workspace survives encode and decode', () {
    final ws = PlaygroundWorkspace.fromTemplate(
      playgroundTemplateById('dom_counter'),
    ).withContent('main.js', 'console.log(1)');
    final back = PlaygroundWorkspace.tryDecode(ws.encode())!;
    expect(back.templateId, 'dom_counter');
    expect(back.files, ws.files);
    expect(back.files.keys.toList(), ws.files.keys.toList());
    expect(PlaygroundWorkspace.tryDecode('not json'), isNull);
    expect(PlaygroundWorkspace.tryDecode('{"files":{}}'), isNull);
  });

  test('a lesson project can be copied into the editor', () {
    final project = VirtualProject(
      id: 'lesson_x',
      name: 'Lesson experiment',
      files: const [
        VirtualFile(
          path: 'main.js',
          content: 'go()',
          type: VirtualFileType.javascript,
        ),
        VirtualFile(
          path: 'index.html',
          content: '<b>',
          type: VirtualFileType.html,
        ),
        VirtualFile(
          path: 'worker.js',
          content: 'w',
          type: VirtualFileType.javascript,
        ),
      ],
    );
    final ws = PlaygroundWorkspace.fromProject(project);
    expect(ws.files.keys.first, 'main.js');
    expect(ws.files['worker.js'], 'w');
    expect(ws.files['styles.css'], '');
    expect(ws.templateId, 'imported');
  });

  group('Run follows the open file', () {
    test('a new file that nothing imports runs on its own', () {
      final counter = PlaygroundWorkspace.fromTemplate(
        playgroundTemplateById('dom_counter'),
      ).addFile('test.js');
      expect(counter.runModeFor('test.js'), PlaygroundRunMode.script);

      final (:project, :notes) = counter.toProject(runFile: 'test.js');
      expect(project.entryJsPath, 'test.js');
      expect(project.entryHtmlPath, 'index.html');
      expect(notes.single, contains('Ran test.js on its own'));
    });

    test('files the page already loads run the whole project', () {
      final counter = PlaygroundWorkspace.fromTemplate(
        playgroundTemplateById('dom_counter'),
      );
      expect(counter.loadedScripts(), {'main.js', 'state.js', 'dom.js'});
      for (final path in ['main.js', 'state.js', 'dom.js', 'index.html']) {
        expect(counter.runModeFor(path), PlaygroundRunMode.project);
        expect(counter.toProject(runFile: path).project.entryJsPath, 'main.js');
      }
    });

    test('importing a file from main.js joins it to the project', () {
      final ws = _ws({
        'main.js':
            "// import { x } from './old.js';\n"
            "import { greet } from './lib/a.js';\nimport('./c.js');",
        'lib/a.js': "export * from '../b.js';",
        'b.js': 'export const greet = 1;',
        'c.js': '',
        'old.js': '',
      });
      expect(ws.loadedScripts(), {'main.js', 'lib/a.js', 'b.js', 'c.js'});
      expect(ws.runModeFor('b.js'), PlaygroundRunMode.project);
      expect(ws.runModeFor('old.js'), PlaygroundRunMode.script);
    });

    test('scripts named by a full index.html document are loaded', () {
      final ws = _ws({
        'index.html':
            '<!doctype html><html><body>'
            '<script type="module" src="./app.js"></script></body></html>',
        'app.js': '',
        'extra.js': 'console.log(1);',
      });
      expect(ws.loadedScripts(), {'app.js'});
      expect(ws.runModeFor('main.js'), PlaygroundRunMode.script);

      final html = ws
          .toProject(runFile: 'extra.js')
          .project
          .fileAt('index.html')!
          .content;
      expect(html, isNot(contains('app.js')));
      expect(
        html,
        contains('<script type="module" src="./extra.js"></script>\n</body>'),
      );
    });

    test('an extra HTML file is shown as the page', () {
      final ws = _ws({'about.html': '<h1>About</h1>'});
      expect(ws.runModeFor('about.html'), PlaygroundRunMode.page);
      final project = ws.toProject(runFile: 'about.html').project;
      expect(project.entryHtmlPath, 'about.html');
      final page = project.fileAt('about.html')!.content;
      expect(page, startsWith('<!doctype html>'));
      expect(page, contains('href="./styles.css"'));
      expect(page, contains('<h1>About</h1>'));
    });

    test('every example file runs as part of its project', () {
      for (final template in playgroundTemplates) {
        final ws = PlaygroundWorkspace.fromTemplate(template);
        for (final path in ws.files.keys) {
          expect(
            ws.runModeFor(path),
            PlaygroundRunMode.project,
            reason: '${template.id}/$path',
          );
        }
      }
    });

    test('the new-file starter logs something when run alone', () {
      final added = _ws({}).addFile('tools.js');
      expect(
        added.files['tools.js'],
        contains("console.log(greet('tools.js'))"),
      );
      expect(added.files['tools.js'], contains(r'`Hello, ${name}!`'));
    });
  });

  group('untouched templates', () {
    test('the current template text is untouched', () {
      for (final t in playgroundTemplates) {
        expect(t.isUntouched(t.files), isTrue, reason: t.id);
      }
    });

    test('text saved before the emerald colours is still untouched', () {
      // Before the palette change these templates used #ad1457.
      for (final t in playgroundTemplates) {
        final earlier = {
          for (final e in t.files.entries)
            e.key: e.value.replaceAll('#0f5c45', '#ad1457'),
        };
        expect(t.isUntouched(earlier), isTrue, reason: t.id);
      }
    });

    test('a real edit is not untouched', () {
      final t = playgroundTemplates.first;
      expect(
        t.isUntouched({
          ...t.files,
          'main.js': '${t.files['main.js']}\n// mine',
        }),
        isFalse,
      );
      expect(t.isUntouched({...t.files, 'extra.js': ''}), isFalse);
    });
  });
}
