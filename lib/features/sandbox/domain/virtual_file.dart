import 'package:flutter/foundation.dart';

/// Supported virtual file types inside a sandbox project.
enum VirtualFileType {
  html,
  css,
  javascript,
  json;

  String get mimeType => switch (this) {
    VirtualFileType.html => 'text/html; charset=utf-8',
    VirtualFileType.css => 'text/css; charset=utf-8',
    VirtualFileType.javascript => 'application/javascript; charset=utf-8',
    VirtualFileType.json => 'application/json; charset=utf-8',
  };

  static VirtualFileType? fromPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.html') || lower.endsWith('.htm')) {
      return VirtualFileType.html;
    }
    if (lower.endsWith('.css')) return VirtualFileType.css;
    if (lower.endsWith('.js') || lower.endsWith('.mjs')) {
      return VirtualFileType.javascript;
    }
    if (lower.endsWith('.json')) return VirtualFileType.json;
    return null;
  }
}

/// A single virtual file inside an offline learning workspace/project.
@immutable
class VirtualFile {
  const VirtualFile({
    required this.path,
    required this.content,
    required this.type,
  });

  final String path;
  final String content;
  final VirtualFileType type;

  VirtualFile copyWith({String? path, String? content, VirtualFileType? type}) {
    return VirtualFile(
      path: path ?? this.path,
      content: content ?? this.content,
      type: type ?? this.type,
    );
  }
}

/// Result of validating or normalizing a virtual file path.
class VirtualPathException implements Exception {
  const VirtualPathException(this.message);
  final String message;

  @override
  String toString() => 'VirtualPathException: $message';
}

/// Collection of virtual files representing an isolated HTML/CSS/JS project.
@immutable
class VirtualProject {
  VirtualProject({
    required this.id,
    required this.name,
    required List<VirtualFile> files,
    this.entryHtmlPath = 'index.html',
    this.entryJsPath = 'main.js',
    this.useEsModules = true,
  }) : files = Map.unmodifiable({
         for (final file in files)
           normalizeVirtualPath(file.path): file.copyWith(
             path: normalizeVirtualPath(file.path),
           ),
       });

  /// Maximum allowed single file size (256 KB) to protect WebView memory.
  static const int maxFileBytes = 256 * 1024;

  /// Maximum allowed total project source size (1 MB).
  static const int maxTotalProjectBytes = 1024 * 1024;

  final String id;
  final String name;
  final Map<String, VirtualFile> files;
  final String entryHtmlPath;
  final String entryJsPath;
  final bool useEsModules;

  VirtualFile? fileAt(String path) => files[normalizeVirtualPath(path)];

  int get totalBytes =>
      files.values.fold<int>(0, (sum, file) => sum + file.content.length);

  /// Normalizes a relative POSIX virtual path and rejects traversal or invalid characters.
  static String normalizeVirtualPath(String rawPath) {
    final trimmed = rawPath.trim();
    if (trimmed.isEmpty) {
      throw const VirtualPathException('File path cannot be empty.');
    }
    if (trimmed.contains('\\')) {
      throw const VirtualPathException(
        'Use forward slashes (/) in virtual paths.',
      );
    }
    if (trimmed.startsWith('/')) {
      throw const VirtualPathException(
        'Virtual paths must be relative, without leading "/".',
      );
    }
    if (trimmed.contains('\x00')) {
      throw const VirtualPathException(
        'Virtual path contains invalid null byte.',
      );
    }

    final segments = trimmed.split('/');
    final normalized = <String>[];
    for (final segment in segments) {
      if (segment.isEmpty || segment == '.') {
        continue;
      }
      if (segment == '..') {
        throw const VirtualPathException(
          'Parent directory traversal ("..") is not allowed.',
        );
      }
      if (segment.startsWith('__jslab_')) {
        throw const VirtualPathException(
          'Prefix "__jslab_" is reserved for the sandbox runtime.',
        );
      }
      normalized.add(segment);
    }

    if (normalized.isEmpty) {
      throw const VirtualPathException('File path cannot resolve to empty.');
    }
    return normalized.join('/');
  }

  VirtualProject upsertFile(VirtualFile file) {
    final norm = normalizeVirtualPath(file.path);
    if (file.content.length > maxFileBytes) {
      throw VirtualPathException(
        'File "$norm" exceeds the ${maxFileBytes ~/ 1024} KB limit.',
      );
    }
    final nextFiles = Map<String, VirtualFile>.from(files)
      ..[norm] = file.copyWith(path: norm);
    final nextTotal = nextFiles.values.fold<int>(
      0,
      (s, f) => s + f.content.length,
    );
    if (nextTotal > maxTotalProjectBytes) {
      throw VirtualPathException(
        'Project exceeds the ${maxTotalProjectBytes ~/ 1024} KB total size limit.',
      );
    }
    return VirtualProject(
      id: id,
      name: name,
      files: nextFiles.values.toList(),
      entryHtmlPath: entryHtmlPath,
      entryJsPath: entryJsPath,
      useEsModules: useEsModules,
    );
  }
}
