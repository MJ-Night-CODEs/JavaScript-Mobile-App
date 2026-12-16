import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../sandbox/domain/virtual_file.dart';
import 'playground_templates.dart';

/// The learner's editable project in the JS Compiler.
@immutable
class PlaygroundWorkspace {
  PlaygroundWorkspace({
    required this.templateId,
    required Map<String, String> files,
    required this.activeFile,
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

  String get activeContent => files[activeFile] ?? '';

  String encode() => jsonEncode({
    'templateId': templateId,
    'activeFile': activeFile,
    'files': files,
  });

  PlaygroundWorkspace copyWith({
    String? templateId,
    Map<String, String>? files,
    String? activeFile,
  }) {
    return PlaygroundWorkspace(
      templateId: templateId ?? this.templateId,
      files: files ?? this.files,
      activeFile: activeFile ?? this.activeFile,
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
        "// Export what other files need, then import it in main.js:\n"
            "// import { hello } from './${path.split('/').last}';\n"
            "export function hello() {\n  return 'hi';\n}\n",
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

  /// Builds the project to run, plus notes the console should show first.
  ///
  /// Browsers normally run inline `<script>` blocks, but the sandbox CSP only
  /// allows scripts served as files. Inline blocks are therefore moved into
  /// generated files so they still run. Inline event attributes such as
  /// `onclick="..."` cannot be moved safely, so they are reported instead.
  ({VirtualProject project, List<String> notes}) toProject() {
    final notes = <String>[];
    final runFiles = <String, String>{...files};
    var html = files['index.html'] ?? '';

    var counter = 0;
    html = html.replaceAllMapped(_inlineScript, (match) {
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
        .allMatches(html)
        .map((m) => m.group(1)!)
        .toSet();
    if (handlers.isNotEmpty) {
      notes.add(
        'Inline handlers (${handlers.join(', ')}) are blocked by the sandbox '
        'security policy. Use element.addEventListener(...) in main.js instead.',
      );
    }
    runFiles['index.html'] = html;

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
      ),
      notes: notes,
    );
  }

  static final _inlineScript = RegExp(
    r'<script\b([^>]*)>([\s\S]*?)</script\s*>',
    caseSensitive: false,
  );
  static final _srcAttr = RegExp(r'\bsrc\s*=', caseSensitive: false);
  static final _inlineHandler = RegExp(
    r'''\s(on[a-z]+)\s*=\s*["']''',
    caseSensitive: false,
  );
}
