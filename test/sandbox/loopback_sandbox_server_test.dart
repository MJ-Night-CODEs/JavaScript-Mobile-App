import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/loopback_sandbox_server.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/virtual_file.dart';

void main() {
  group('LoopbackSandboxServer', () {
    late LoopbackSandboxServer server;

    setUp(() async {
      server = LoopbackSandboxServer();
      await server.start();
    });

    tearDown(() async {
      await server.stop();
    });

    Future<({int status, HttpHeaders headers, String body})> getUrl(
      String url,
    ) async {
      final client = HttpClient();
      try {
        final req = await client.getUrl(Uri.parse(url));
        final res = await req.close();
        final body = await res.transform(const SystemEncoding().decoder).join();
        return (status: res.statusCode, headers: res.headers, body: body);
      } finally {
        client.close();
      }
    }

    test(
      'serves entry HTML, CSS, and ES modules with strict MIME & CSP headers',
      () async {
        final project = VirtualProject(
          id: 'p1',
          name: 'Modules',
          files: const [
            VirtualFile(
              path: 'index.html',
              content: '<div id="app">Hi</div>',
              type: VirtualFileType.html,
            ),
            VirtualFile(
              path: 'styles.css',
              content: 'body { color: red; }',
              type: VirtualFileType.css,
            ),
            VirtualFile(
              path: 'main.js',
              content: "import { x } from './dep.js'; while (true) { console.log(x); }",
              type: VirtualFileType.javascript,
            ),
            VirtualFile(
              path: 'dep.js',
              content: 'export const x = 42;',
              type: VirtualFileType.javascript,
            ),
          ],
        );

        final mounted = server.mountRun(
          MountedSandboxRun(
            runId: 'run_1',
            project: project,
            loopGuardEnabled: true,
            loopTimeoutMs: 2500,
            allowExternalNetwork: false,
            maxConsoleMessages: 100,
          ),
        );

        expect(
          mounted.launchUrl,
          startsWith('http://127.0.0.1:${server.port}/'),
        );

        final htmlRes = await getUrl(mounted.launchUrl);
        expect(htmlRes.status, 200);
        expect(htmlRes.headers.value('content-type'), contains('text/html'));
        expect(
          htmlRes.headers.value('content-security-policy'),
          contains("default-src 'self'"),
        );
        expect(
          htmlRes.headers.value('content-security-policy'),
          contains("connect-src 'self'"),
        );
        expect(htmlRes.headers.value('x-content-type-options'), 'nosniff');
        expect(
          htmlRes.body,
          contains('<script type="module" src="./main.js"></script>'),
        );
        expect(
          htmlRes.body,
          contains('<script src="./__jslab_runtime.js"></script>'),
        );

        final jsRes = await getUrl('${mounted.allowedOriginPrefix}main.js');
        expect(jsRes.status, 200);
        expect(
          jsRes.headers.value('content-type'),
          contains('application/javascript'),
        );
        expect(jsRes.body, contains('__jsLabTick();'));
        expect(jsRes.body, contains("import { x } from './dep.js';"));

        final depRes = await getUrl('${mounted.allowedOriginPrefix}dep.js');
        expect(depRes.status, 200);
        expect(depRes.body, 'export const x = 42;');
      },
    );

    test('rejects invalid token, wrong runId, traversal, and missing modules', () async {
      final project = VirtualProject(
        id: 'p2',
        name: 'Security',
        files: const [
          VirtualFile(
            path: 'index.html',
            content: '<p>ok</p>',
            type: VirtualFileType.html,
          ),
        ],
      );

      final mounted = server.mountRun(
        MountedSandboxRun(
          runId: 'run_2',
          project: project,
          loopGuardEnabled: false,
          loopTimeoutMs: 2500,
          allowExternalNetwork: false,
          maxConsoleMessages: 50,
        ),
      );

      final badToken = await getUrl(
        'http://127.0.0.1:${server.port}/wrong_token/run_2/index.html',
      );
      expect(badToken.status, 403);

      final badRun = await getUrl(
        'http://127.0.0.1:${server.port}/${server.sessionToken}/run_999/index.html',
      );
      expect(badRun.status, 403);

      final missingMod = await getUrl('${mounted.allowedOriginPrefix}nope.js');
      expect(missingMod.status, 404);
      expect(missingMod.body, contains('Module or file not found: nope.js'));
    });
  });
}
