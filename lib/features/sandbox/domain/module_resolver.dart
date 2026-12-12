import 'virtual_file.dart';

/// Result of resolving an ES module specifier from an importing module.
sealed class ModuleResolutionResult {
  const ModuleResolutionResult();
}

class ModuleResolved extends ModuleResolutionResult {
  const ModuleResolved({required this.resolvedPath, required this.file});

  final String resolvedPath;
  final VirtualFile file;
}

class ModuleResolutionFailure extends ModuleResolutionResult {
  const ModuleResolutionFailure({
    required this.specifier,
    required this.importerPath,
    required this.reason,
  });

  final String specifier;
  final String importerPath;
  final String reason;
}

/// Resolves relative ES module paths inside a [VirtualProject] without regex rewriting.
class ModulePathResolver {
  const ModulePathResolver();

  /// Resolves [specifier] relative to [importerPath] inside [project].
  ///
  /// Only relative specifiers (`./...` and `../...`) are resolved against the
  /// virtual filesystem. Bare specifiers (e.g. `lodash`) are rejected unless
  /// explicitly mapped by the bundled library registry in later phases.
  ModuleResolutionResult resolve({
    required VirtualProject project,
    required String importerPath,
    required String specifier,
  }) {
    final trimmed = specifier.trim();
    if (trimmed.isEmpty) {
      return ModuleResolutionFailure(
        specifier: specifier,
        importerPath: importerPath,
        reason: 'Import specifier cannot be empty.',
      );
    }

    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('file://')) {
      return ModuleResolutionFailure(
        specifier: specifier,
        importerPath: importerPath,
        reason: 'External or file:// module URLs are blocked in the offline sandbox.',
      );
    }

    if (!trimmed.startsWith('./') && !trimmed.startsWith('../')) {
      return ModuleResolutionFailure(
        specifier: specifier,
        importerPath: importerPath,
        reason:
            'Relative path required (start with "./" or "../"). Bare specifier "$trimmed" is not a local module.',
      );
    }

    final normalizedImporter = VirtualProject.normalizeVirtualPath(
      importerPath,
    );
    final importerParts = normalizedImporter.split('/')..removeLast();
    final specifierParts = trimmed.split('/');

    final resolvedParts = List<String>.from(importerParts);
    for (final part in specifierParts) {
      if (part.isEmpty || part == '.') {
        continue;
      }
      if (part == '..') {
        if (resolvedParts.isEmpty) {
          return ModuleResolutionFailure(
            specifier: specifier,
            importerPath: importerPath,
            reason: 'Import "$trimmed" escapes the project root.',
          );
        }
        resolvedParts.removeLast();
        continue;
      }
      resolvedParts.add(part);
    }

    if (resolvedParts.isEmpty) {
      return ModuleResolutionFailure(
        specifier: specifier,
        importerPath: importerPath,
        reason: 'Import "$trimmed" did not resolve to a file.',
      );
    }

    final candidatePath = resolvedParts.join('/');
    final directMatch = project.files[candidatePath];
    if (directMatch != null) {
      if (directMatch.type != VirtualFileType.javascript) {
        return ModuleResolutionFailure(
          specifier: specifier,
          importerPath: importerPath,
          reason:
              '"$candidatePath" is ${directMatch.type.name}, not a JavaScript module.',
        );
      }
      return ModuleResolved(resolvedPath: candidatePath, file: directMatch);
    }

    final availableJs =
        project.files.values
            .where((f) => f.type == VirtualFileType.javascript)
            .map((f) => f.path)
            .toList()
          ..sort();

    return ModuleResolutionFailure(
      specifier: specifier,
      importerPath: importerPath,
      reason:
          'Module "$candidatePath" not found (imported from "$normalizedImporter"). '
          'Available JS modules: ${availableJs.isEmpty ? "none" : availableJs.join(", ")}.',
    );
  }
}
