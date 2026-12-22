import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/learning/application/exercise_evaluator.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';

/// Bundled libraries that also run in Node, and the global each defines.
const nodeLibraryGlobals = {
  'lodash.js': '_',
  'dayjs.js': 'dayjs',
  'dayjs-relative-time.js': 'dayjs_plugin_relativeTime',
  'd3.js': 'd3',
};

final _fileMarker = RegExp(r'^// file: (\S+)$');
final _vendorScript = RegExp(r'vendor/([\w.-]+\.js)');

/// Lines that load [libraries] as globals in a CommonJS script.
String libraryPreamble(Iterable<String> libraries) => [
  for (final file in libraries)
    'globalThis.${nodeLibraryGlobals[file]} = require(${jsonEncode(File('assets/vendor/$file').absolute.path)});',
].join('\n');

/// Splits code written as several files, each starting with a
/// `// file: name.js` line. Code with no marker is one file, main.js.
/// The entry file is the last one.
(Map<String, String>, String) splitFiles(String code) {
  final files = <String, List<String>>{};
  var current = 'main.js';
  for (final line in code.split('\n')) {
    final marker = _fileMarker.firstMatch(line);
    if (marker != null) {
      current = marker.group(1)!;
      files[current] = [];
    } else {
      (files[current] ??= []).add(line);
    }
  }
  return ({for (final e in files.entries) e.key: e.value.join('\n')}, current);
}

/// Runs [code] in Node, as real files. Files are ES modules unless [module]
/// is false, or, when it is not given, the code uses require or
/// module.exports. Null when Node is not installed.
Future<({String out, int exitCode})?> runInNode(
  String code, {
  Iterable<String> libraries = const [],
  Map<String, String> extraFiles = const {},
  bool? module,
}) async {
  final (files, entry) = splitFiles(code);
  final commonJs =
      !(module ??
          !(code.contains('require(') || code.contains('module.exports')));
  final dir = await Directory.systemTemp.createTemp('jslab_node');
  try {
    if (!commonJs) {
      File('${dir.path}/package.json').writeAsStringSync('{"type":"module"}');
    }
    for (final MapEntry(key: name, value: content) in {
      ...extraFiles,
      ...files,
    }.entries) {
      File('${dir.path}/$name')
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
    }
    var entryPath = '${dir.path}/$entry';
    if (libraries.isNotEmpty) {
      // A CommonJS starter defines the globals, then runs the entry file.
      final start = File('${dir.path}/start.cjs')
        ..writeAsStringSync(
          '${libraryPreamble(libraries)}\n'
          'require(${jsonEncode(entryPath)});',
        );
      entryPath = start.path;
    }
    final result = await Process.run('node', [
      entryPath,
    ], workingDirectory: dir.path);
    return (out: '${result.stdout}'.trimRight(), exitCode: result.exitCode);
  } on ProcessException {
    return null;
  } finally {
    await dir.delete(recursive: true);
  }
}

/// Runs [code] and expects it to finish without an error.
Future<String?> nodeOutput(
  String code, {
  Iterable<String> libraries = const [],
}) async {
  final result = await runInNode(code, libraries: libraries);
  if (result == null) return null;
  expect(result.exitCode, 0, reason: result.out);
  return result.out;
}

/// The libraries an exercise's page loads, if all of them run in Node;
/// null if one of them needs a real browser.
List<String>? nodeLibrariesFor(ExercisePage page) {
  final files = [
    for (final m in _vendorScript.allMatches(page.html)) m.group(1)!,
    for (final content in page.files.values)
      for (final m in _vendorScript.allMatches(content)) m.group(1)!,
  ];
  if (files.any((f) => !nodeLibraryGlobals.containsKey(f))) return null;
  return files;
}

/// Runs an exercise's checks after [learnerCode] in Node, in the same kind
/// of page the app uses. Each check's result, or a single false when the
/// code could not run at all. Null when Node is not installed.
Future<List<bool>?> harnessInNode(
  LessonExercise exercise,
  String learnerCode,
) async {
  final script = SandboxBehavioralCodeRunner.buildBehavioralHarnessScript(
    learnerCode: learnerCode,
    tests: exercise.behavioralTests,
  );
  final page = exercise.page;
  final result = await runInNode(
    page.useModules ? '// file: main.js\n$script' : script,
    libraries: nodeLibrariesFor(page) ?? const [],
    extraFiles: page.files,
    module: page.useModules,
  );
  if (result == null) return null;
  final line = result.out
      .split('\n')
      .where((l) => l.startsWith('__JSLAB_ASSESSMENT__:'))
      .firstOrNull;
  if (line == null) return [false];
  final results = jsonDecode(line.substring('__JSLAB_ASSESSMENT__:'.length));
  return [for (final r in results as List) (r as Map)['passed'] as bool];
}
