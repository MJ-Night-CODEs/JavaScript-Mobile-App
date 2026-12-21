import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../sandbox/domain/virtual_file.dart';
import 'playground_templates.dart';

/// What tapping Run executes for the open file.
enum PlaygroundRunMode {
  /// The whole project, starting from `index.html` (and `main.js`).
  project,

  /// The open `.js` file on its own, because no other file loads it.
  script,

  /// The open extra `.html` file as the page.
  page,
}

/// The learner's editable project in the JS Compiler.
@immutable
class PlaygroundWorkspace {
  PlaygroundWorkspace({
    required this.templateId,
    required Map<String, String> files,
    required this.activeFile,
    this.title,
  }) : files = Map.unmodifiable(files);

  factory PlaygroundWorkspace.fromTemplate(
    PlaygroundTemplate template, {
    String? activeFile,
  }) {
    final first = template.files.containsKey(activeFile)
        ? activeFile!
        : 'main.js';
    return PlaygroundWorkspace(
      templateId: template.id,
      files: template.files,
      activeFile: first,
    );
  }

  /// Copies a project that ran elsewhere (for example a lesson experiment)
  /// into an editable workspace.
  factory PlaygroundWorkspace.fromProject(VirtualProject project) {
    final ordered = <String, String>{};
    final entry = project.fileAt(project.entryJsPath);
    if (entry != null) ordered['main.js'] = entry.content;
    for (final file in project.files.values) {
      if (file.path == project.entryJsPath) continue;
      final path = file.path == project.entryHtmlPath
          ? 'index.html'
          : file.path;
      ordered[path] = file.content;
    }
    ordered.putIfAbsent('main.js', () => '');
    ordered.putIfAbsent('index.html', () => '<main></main>');
    ordered.putIfAbsent('styles.css', () => '');
    return PlaygroundWorkspace(
      templateId: 'imported',
      files: ordered,
      activeFile: 'main.js',
    );
  }

  static PlaygroundWorkspace? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return null;
      final files = json['files'];
      if (files is! Map<String, Object?> || files.isEmpty) return null;
      final decoded = <String, String>{
        for (final entry in files.entries)
          if (entry.value is String) entry.key: entry.value! as String,
      };
      if (decoded.isEmpty) return null;
      final active = json['activeFile'];
      return PlaygroundWorkspace(
        templateId: json['templateId'] as String? ?? 'blank',
        title: json['title'] as String?,
        files: decoded,
        activeFile: active is String && decoded.containsKey(active)
            ? active
            : decoded.keys.first,
      );
    } catch (_) {
      return null;
    }
  }

  /// Files a learner can never delete, because the compiler always serves them.
  static const coreFiles = {'main.js', 'index.html', 'styles.css'};

  final String templateId;
  final Map<String, String> files;
  final String activeFile;

  /// Shown in the toolbar for projects that are not a starter example, such
  /// as a program opened from the library.
  final String? title;

  /// The name to show for this project.
  String get displayTitle =>
      title ??
      playgroundTemplates
          .where((template) => template.id == templateId)
          .firstOrNull
          ?.title ??
      'My project';

  String get activeContent => files[activeFile] ?? '';

  String encode() => jsonEncode({
    'templateId': templateId,
    'title': ?title,
    'activeFile': activeFile,
    'files': files,
  });

  PlaygroundWorkspace copyWith({
    String? templateId,
    Map<String, String>? files,
    String? activeFile,
    String? title,
  }) {
    return PlaygroundWorkspace(
      templateId: templateId ?? this.templateId,
      files: files ?? this.files,
      activeFile: activeFile ?? this.activeFile,
      title: title ?? this.title,
    );
  }

  PlaygroundWorkspace withContent(String path, String content) {
    if (files[path] == content) return this;
    return copyWith(files: {...files, path: content});
  }

  /// Validates [rawName] for a new file and returns the normalized path, or
  /// throws [VirtualPathException] with a learner-friendly message.
  String validateNewFileName(String rawName) {
    final path = VirtualProject.normalizeVirtualPath(rawName);
    if (VirtualFileType.fromPath(path) == null) {
      throw const VirtualPathException(
        'Use a .js, .html, .css or .json file name.',
      );
    }
    if (files.containsKey(path)) {
      throw VirtualPathException('"$path" already exists.');
    }
    return path;
  }

  PlaygroundWorkspace addFile(String path) {
    final starter = switch (VirtualFileType.fromPath(path)) {
      VirtualFileType.javascript =>
        "// Tap Run while this file is open to run it on its own.\n"
            "// To use it from main.js instead, export something here and\n"
            "// import it there: import { greet } from './${path.split('/').last}';\n"
            "export function greet(name) {\n"
            "  return `Hello, \${name}!`;\n"
            "}\n"
            "\n"
            "console.log(greet('${path.split('/').last}'));\n",
      VirtualFileType.json => '{\n  \n}\n',
      _ => '',
    };
    return copyWith(files: {...files, path: starter}, activeFile: path);
  }

  PlaygroundWorkspace removeFile(String path) {
    if (coreFiles.contains(path) || !files.containsKey(path)) return this;
    final next = {...files}..remove(path);
    return copyWith(
      files: next,
      activeFile: activeFile == path ? 'main.js' : activeFile,
    );
  }

  /// What Run does when [path] is the open file.
  ///
  /// A `.js` file that the page already loads (from `index.html`, `main.js`
  /// or through `import`) runs as part of the whole project. A `.js` file that
  /// nothing loads runs on its own, so code typed into a new file is not
  /// silently ignored. An extra `.html` file is shown as the page.
  PlaygroundRunMode runModeFor(String path) {
    if (!files.containsKey(path)) return PlaygroundRunMode.project;
    final type = VirtualFileType.fromPath(path);
    if (type == VirtualFileType.javascript) {
      return loadedScripts().contains(path)
          ? PlaygroundRunMode.project
          : PlaygroundRunMode.script;
    }
    if (type == VirtualFileType.html && path != 'index.html') {
      return PlaygroundRunMode.page;
    }
    return PlaygroundRunMode.project;
  }

  /// The `.js` files a run of the whole project loads: the scripts that
  /// `index.html` includes (or `main.js`, which the sandbox adds to a page
  /// fragment), plus everything they import.
  Set<String> loadedScripts() {
    final html = files['index.html'] ?? '';
    final pending = <String>[];
    if (!_isFullDocument(html) && files.containsKey('main.js')) {
      pending.add('main.js');
    }
    for (final match in _inlineScript.allMatches(html)) {
      final attrs = match.group(1) ?? '';
      final src = _srcValue.firstMatch(attrs)?.group(1);
      if (src != null) {
        final resolved = _resolve('index.html', src);
        if (resolved != null) pending.add(resolved);
      } else {
        pending.addAll(_importsOf('index.html', match.group(2) ?? ''));
      }
    }
    final seen = <String>{};
    while (pending.isNotEmpty) {
      final path = pending.removeLast();
      if (!seen.add(path)) continue;
      pending.addAll(_importsOf(path, files[path] ?? ''));
    }
    return seen;
  }

  Iterable<String> _importsOf(String from, String source) sync* {
    final code = source
        .replaceAll(_blockComment, '')
        .replaceAll(_lineComment, '');
    for (final match in _importSpecifier.allMatches(code)) {
      final resolved = _resolve(from, match.group(1)!);
      if (resolved != null && resolved.endsWith('.js')) yield resolved;
    }
  }

  /// Resolves a relative URL such as `./state.js` against the file [from],
  /// returning a project path, or null for bare names and unknown files.
  String? _resolve(String from, String specifier) {
    if (!specifier.startsWith('./') &&
        !specifier.startsWith('../') &&
        !specifier.startsWith('/')) {
      return null;
    }
    final uri = Uri.parse('http://project/$from').resolve(specifier);
    final path = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
    return files.containsKey(path) ? path : null;
  }

  /// Builds the project to run, plus notes the console should show first.
  ///
  /// [runFile] is the open file; see [runModeFor]. Without it, the whole
  /// project runs.
  ///
  /// Browsers normally run inline `<script>` blocks, but the sandbox CSP only
  /// allows scripts served as files. Inline blocks are therefore moved into
  /// generated files so they still run. Inline event attributes such as
  /// `onclick="..."` cannot be moved safely, so they are reported instead.
  ({VirtualProject project, List<String> notes}) toProject({String? runFile}) {
    final mode = runFile == null
        ? PlaygroundRunMode.project
        : runModeFor(runFile);
    final notes = <String>[];
    final runFiles = <String, String>{...files};
    var entryHtml = 'index.html';
    var entryJs = 'main.js';

    switch (mode) {
      case PlaygroundRunMode.project:
        runFiles['index.html'] = _prepareHtml(
          files['index.html'] ?? '',
          runFiles,
          notes,
        );
      case PlaygroundRunMode.script:
        final script = runFile!;
        notes.add(
          'Ran $script on its own, because no other file loads it '
          '(main.js did not run). To use it together with main.js, export '
          "what you need and import it there: import { ... } from './$script';",
        );
        // Keep the page's elements so DOM code still works, but run only the
        // open file in it.
        var html = (files['index.html'] ?? '').replaceAll(_inlineScript, '');
        if (_isFullDocument(html)) {
          final tag = '<script type="module" src="./$script"></script>';
          final close = html.toLowerCase().lastIndexOf('</body');
          html = close < 0
              ? '$html\n$tag'
              : html.replaceRange(close, close, '$tag\n');
        }
        runFiles['index.html'] = html;
        entryJs = script;
      case PlaygroundRunMode.page:
        final page = runFile!;
        entryHtml = page;
        notes.add(
          'Showing $page. Only the scripts this page includes with '
          '<script src="./file.js"></script> run on it.',
        );
        var html = _prepareHtml(files[page] ?? '', runFiles, notes);
        if (!_isFullDocument(html)) html = _wrapFragment(html);
        runFiles[page] = html;
    }

    final virtualFiles = <VirtualFile>[
      for (final entry in runFiles.entries)
        if (VirtualFileType.fromPath(entry.key) case final type?)
          VirtualFile(path: entry.key, content: entry.value, type: type),
    ];
    return (
      project: VirtualProject(
        id: 'compiler_$templateId',
        name: 'JS Compiler',
        files: virtualFiles,
        entryHtmlPath: entryHtml,
        entryJsPath: entryJs,
      ),
      notes: notes,
    );
  }

  /// Moves inline scripts out of [html] into [runFiles] and notes inline
  /// event handlers. Returns the rewritten HTML.
  String _prepareHtml(
    String html,
    Map<String, String> runFiles,
    List<String> notes,
  ) {
    var counter = 0;
    final rewritten = html.replaceAllMapped(_inlineScript, (match) {
      final attrs = match.group(1) ?? '';
      final body = match.group(2) ?? '';
      if (_srcAttr.hasMatch(attrs) || body.trim().isEmpty) {
        return match.group(0)!;
      }
      counter++;
      final name = 'inline-script-$counter.js';
      runFiles[name] = body;
      return '<script$attrs src="./$name"></script>';
    });
    if (counter > 0) {
      notes.add(
        'Moved $counter inline <script> block${counter == 1 ? '' : 's'} '
        'into separate files so the sandbox can run them. Errors in them '
        'are reported as inline-script-N.js.',
      );
    }
    final handlers = _inlineHandler
        .allMatches(rewritten)
        .map((m) => m.group(1)!)
        .toSet();
    if (handlers.isNotEmpty) {
      notes.add(
        'Inline handlers (${handlers.join(', ')}) are blocked by the sandbox '
        'security policy. Use element.addEventListener(...) in main.js instead.',
      );
    }
    return rewritten;
  }

  /// Turns a page fragment into a document that links the project's CSS,
  /// as the sandbox does for `index.html`.
  String _wrapFragment(String fragment) {
    final links = files.keys
        .where((path) => path.endsWith('.css'))
        .map((path) => '  <link rel="stylesheet" href="./$path">')
        .join('\n');
    return '<!doctype html>\n<html lang="en">\n<head>\n'
        '  <meta charset="utf-8">\n'
        '  <meta name="viewport" content="width=device-width, initial-scale=1.0">\n'
        '$links\n</head>\n<body>\n$fragment\n</body>\n</html>';
  }

  static bool _isFullDocument(String html) {
    final lower = html.toLowerCase();
    return lower.contains('<html') || lower.contains('<!doctype');
  }

  static final _inlineScript = RegExp(
    r'<script\b([^>]*)>([\s\S]*?)</script\s*>',
    caseSensitive: false,
  );
  static final _srcAttr = RegExp(r'\bsrc\s*=', caseSensitive: false);
  static final _srcValue = RegExp(
    r'''\bsrc\s*=\s*["']([^"']+)["']''',
    caseSensitive: false,
  );
  static final _importSpecifier = RegExp(
    r'''(?:\bimport|\bexport)\s*(?:[\w*{}\s,$]*?\bfrom\s*)?\(?\s*["']([^"']+)["']''',
  );
  static final _blockComment = RegExp(r'/\*[\s\S]*?\*/');
  static final _lineComment = RegExp(r'^\s*//.*$', multiLine: true);
  static final _inlineHandler = RegExp(
    r'''\s(on[a-z]+)\s*=\s*["']''',
    caseSensitive: false,
  );
}
