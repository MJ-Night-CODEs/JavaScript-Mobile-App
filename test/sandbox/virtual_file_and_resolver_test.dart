import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/module_resolver.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/virtual_file.dart';

void main() {
  group('VirtualProject path normalization', () {
    test('normalizes relative POSIX paths and rejects traversal', () {
      expect(VirtualProject.normalizeVirtualPath('./math.js'), 'math.js');
      expect(
        VirtualProject.normalizeVirtualPath('sub/./helper.js'),
        'sub/helper.js',
      );
      expect(
        () => VirtualProject.normalizeVirtualPath('./utils/../math.js'),
        throwsA(isA<VirtualPathException>()),
      );
    });

    test(
      'rejects traversal, leading slash, backslash, and reserved prefix',
      () {
        expect(
          () => VirtualProject.normalizeVirtualPath('../secret.js'),
          throwsA(isA<VirtualPathException>()),
        );
        expect(
          () => VirtualProject.normalizeVirtualPath('/etc/passwd'),
          throwsA(isA<VirtualPathException>()),
        );
        expect(
          () => VirtualProject.normalizeVirtualPath(r'sub\file.js'),
          throwsA(isA<VirtualPathException>()),
        );
        expect(
          () => VirtualProject.normalizeVirtualPath('__jslab_runtime.js'),
          throwsA(isA<VirtualPathException>()),
        );
      },
    );

    test('enforces single-file and total-project size limits', () {
      final project = VirtualProject(
        id: 'p1',
        name: 'Size Limit Test',
        files: const [],
      );
      final oversized = 'a' * (VirtualProject.maxFileBytes + 1);
      expect(
        () => project.upsertFile(
          VirtualFile(
            path: 'big.js',
            content: oversized,
            type: VirtualFileType.javascript,
          ),
        ),
        throwsA(isA<VirtualPathException>()),
      );
    });
  });

  group('ModulePathResolver', () {
    const resolver = ModulePathResolver();
    final project = VirtualProject(
      id: 'mod_test',
      name: 'Modules',
      files: const [
        VirtualFile(
          path: 'main.js',
          content: "import { add } from './utils/math.js';",
          type: VirtualFileType.javascript,
        ),
        VirtualFile(
          path: 'utils/math.js',
          content: "import { fmt } from '../helpers.js'; export const add = (a,b)=>a+b;",
          type: VirtualFileType.javascript,
        ),
        VirtualFile(
          path: 'helpers.js',
          content: 'export const fmt = (v) => String(v);',
          type: VirtualFileType.javascript,
        ),
        VirtualFile(
          path: 'styles.css',
          content: 'body {}',
          type: VirtualFileType.css,
        ),
      ],
    );

    test('resolves nested relative imports with ./ and ../', () {
      final res1 = resolver.resolve(
        project: project,
        importerPath: 'main.js',
        specifier: './utils/math.js',
      );
      expect(res1, isA<ModuleResolved>());
      expect((res1 as ModuleResolved).resolvedPath, 'utils/math.js');

      final res2 = resolver.resolve(
        project: project,
        importerPath: 'utils/math.js',
        specifier: '../helpers.js',
      );
      expect(res2, isA<ModuleResolved>());
      expect((res2 as ModuleResolved).resolvedPath, 'helpers.js');
    });

    test('gives clear diagnostic for missing modules, bare specifiers, and non-JS files', () {
      final missing = resolver.resolve(
        project: project,
        importerPath: 'main.js',
        specifier: './missing.js',
      );
      expect(missing, isA<ModuleResolutionFailure>());
      expect(
        (missing as ModuleResolutionFailure).reason,
        contains('not found'),
      );
      expect(missing.reason, contains('helpers.js'));

      final bare = resolver.resolve(
        project: project,
        importerPath: 'main.js',
        specifier: 'lodash',
      );
      expect(bare, isA<ModuleResolutionFailure>());
      expect(
        (bare as ModuleResolutionFailure).reason,
        contains('Relative path required'),
      );

      final nonJs = resolver.resolve(
        project: project,
        importerPath: 'main.js',
        specifier: './styles.css',
      );
      expect(nonJs, isA<ModuleResolutionFailure>());
      expect(
        (nonJs as ModuleResolutionFailure).reason,
        contains('not a JavaScript module'),
      );
    });

    test('blocks external or file:// import specifiers', () {
      final ext = resolver.resolve(
        project: project,
        importerPath: 'main.js',
        specifier: 'https://evil.example/mod.js',
      );
      expect(ext, isA<ModuleResolutionFailure>());
      expect((ext as ModuleResolutionFailure).reason, contains('blocked'));
    });
  });
}
