import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/data/loopback_sandbox_server.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/virtual_file.dart';

// No test binding here: it would replace real HTTP with a fake.
void main() {
  Future<({int status, String type, String body})> get(String url) async {
    final client = HttpClient();
    try {
      final res = await (await client.getUrl(Uri.parse(url))).close();
      final body = await res.transform(const SystemEncoding().decoder).join();
      return (
        status: res.statusCode,
        type: res.headers.value('content-type') ?? '',
        body: body,
      );
    } finally {
      client.close();
    }
  }

  group('the sandbox server', () {
    late LoopbackSandboxServer server;
    late String prefix;

    setUp(() async {
      server = LoopbackSandboxServer(
        vendorFile: (path) async =>
            path == 'vendor/d3.js' ? 'for (;;) {} // d3' : null,
      );
      await server.start();
      prefix = server
          .mountRun(
            MountedSandboxRun(
              runId: 'r1',
              project: VirtualProject(
                id: 'p',
                name: 'p',
                files: const [
                  VirtualFile(
                    path: 'index.html',
                    content: '<script src="vendor/d3.js"></script>',
                    type: VirtualFileType.html,
                  ),
                  VirtualFile(
                    path: 'vendor/mine.js',
                    content: 'export const mine = 1;',
                    type: VirtualFileType.javascript,
                  ),
                ],
              ),
              loopGuardEnabled: true,
              loopTimeoutMs: 2500,
              allowExternalNetwork: false,
              maxConsoleMessages: 100,
            ),
          )
          .allowedOriginPrefix;
    });

    tearDown(() => server.stop());

    test('serves a bundled library as it is, without the loop guard', () async {
      final res = await get('${prefix}vendor/d3.js');
      expect(res.status, 200);
      expect(res.type, contains('application/javascript'));
      expect(res.body, 'for (;;) {} // d3');
    });

    test('a project file wins, and unknown libraries are not found', () async {
      expect((await get('${prefix}vendor/mine.js')).body, contains('mine'));
      expect((await get('${prefix}vendor/other.js')).status, 404);
    });
  });
}
