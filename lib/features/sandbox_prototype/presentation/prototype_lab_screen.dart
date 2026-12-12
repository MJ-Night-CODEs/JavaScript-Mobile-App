import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../sandbox/application/sandbox_watchdog_controller.dart';
import '../../sandbox/domain/virtual_file.dart';
import '../../sandbox/presentation/sandbox_webview_widget.dart';

/// Phase 1 interactive verification harness for sandbox recovery and ES module loading.
class PrototypeLabScreen extends ConsumerStatefulWidget {
  const PrototypeLabScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<PrototypeLabScreen> createState() => _PrototypeLabScreenState();
}

class _PrototypeLabScreenState extends ConsumerState<PrototypeLabScreen> {
  late VirtualProject _activeProject;

  @override
  void initState() {
    super.initState();
    _activeProject = _esModulesProject();
    Future.microtask(
      () => ref.read(sandboxWatchdogProvider.notifier).initialize(),
    );
  }

  static VirtualProject _esModulesProject() {
    return VirtualProject(
      id: 'proto_es_modules',
      name: 'ES Modules + DOM Prototype',
      files: const [
        VirtualFile(
          path: 'index.html',
          type: VirtualFileType.html,
          content: '''
<main class="card">
  <h1>ES Module DOM Counter</h1>
  <p id="status">Waiting for interaction...</p>
  <button id="inc-btn" type="button">Increment State</button>
</main>''',
        ),
        VirtualFile(
          path: 'styles.css',
          type: VirtualFileType.css,
          content: '''
body { font-family: sans-serif; padding: 16px; margin: 0; background: #f5f7fb; color: #1a1f2c; }
.card { background: #ffffff; border-radius: 12px; padding: 16px; border: 1px solid #d7dfec; }
button { min-height: 44px; padding: 10px 16px; border-radius: 8px; border: none; background: #1d4ed8; color: #fff; font-weight: 600; }''',
        ),
        VirtualFile(
          path: 'state.js',
          type: VirtualFileType.javascript,
          content: '''
let count = 0;
export function increment() {
  count += 1;
  return count;
}
export default function getCount() {
  return count;
}''',
        ),
        VirtualFile(
          path: 'domUtils.js',
          type: VirtualFileType.javascript,
          content: '''
export function setText(selector, text) {
  const el = document.querySelector(selector);
  if (el) el.textContent = text;
}''',
        ),
        VirtualFile(
          path: 'main.js',
          type: VirtualFileType.javascript,
          content: '''
import getCount, { increment } from './state.js';
import { setText } from './domUtils.js';

console.log('ES modules loaded! Initial count:', getCount());
setText('#status', 'Ready (count = ' + getCount() + ')');

document.querySelector('#inc-btn')?.addEventListener('click', () => {
  const next = increment();
  setText('#status', 'Updated via ES module (count = ' + next + ')');
  console.log('Button clicked -> count:', next);
});''',
        ),
      ],
    );
  }

  static VirtualProject _infiniteLoopProject() {
    return VirtualProject(
      id: 'proto_infinite_loop',
      name: 'Infinite Loop Recovery Test',
      files: const [
        VirtualFile(
          path: 'index.html',
          type: VirtualFileType.html,
          content: '<p id="msg">Running infinite loop test... tap Stop if needed.</p>',
        ),
        VirtualFile(
          path: 'main.js',
          type: VirtualFileType.javascript,
          content: '''
console.log('Starting while (true) {} test...');
let ticks = 0;
while (true) {
  ticks++;
}''',
        ),
      ],
    );
  }

  static VirtualProject _blockedNetworkProject() {
    return VirtualProject(
      id: 'proto_network_firewall',
      name: 'Offline Firewall Test',
      files: const [
        VirtualFile(
          path: 'index.html',
          type: VirtualFileType.html,
          content:
              '<p id="net">Testing offline sandbox network isolation...</p>',
        ),
        VirtualFile(
          path: 'main.js',
          type: VirtualFileType.javascript,
          content: '''
fetch('https://example.com/data.json')
  .then((r) => console.log('Unexpected response:', r.status))
  .catch((err) => console.error('Blocked as expected:', err.message));''',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sandboxState = ref.watch(sandboxWatchdogProvider);
    final controller = ref.read(sandboxWatchdogProvider.notifier);
    final caps = sandboxState.capabilities;
    final colorScheme = Theme.of(context).colorScheme;

    final body = SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WebView & Recovery Status (Gen #${sandboxState.sandboxGeneration}, Recoveries: ${sandboxState.recoveryCount})',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      caps == null
                          ? 'Inspecting Android WebView capabilities...'
                          : 'API ${caps.sdkInt} (Android ${caps.release}) • WebView ${caps.webViewVersionName.isEmpty ? "unavailable" : caps.webViewVersionName} • '
                                'OS Terminate: ${caps.supportsRendererTerminate ? "Yes" : "No (Loop Guard fallback)"}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      sandboxState.statusMessage,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colorScheme.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () => controller.runProject(_activeProject),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Run'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => controller.stopExecution(),
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop / Recover'),
                ),
                OutlinedButton.icon(
                  onPressed: controller.clearLogs,
                  icon: const Icon(Icons.clear_all),
                  label: const Text('Clear Console'),
                ),
                FilterChip(
                  label: Text(
                    'Loop Guard: ${sandboxState.effectiveLoopGuardEnabled ? "ON" : "OFF"}',
                  ),
                  selected: sandboxState.effectiveLoopGuardEnabled,
                  onSelected: (val) => controller.setLoopGuardOverride(val),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('ES Modules + DOM'),
                    selected: _activeProject.id == 'proto_es_modules',
                    onSelected: (_) =>
                        setState(() => _activeProject = _esModulesProject()),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('while (true) {}'),
                    selected: _activeProject.id == 'proto_infinite_loop',
                    onSelected: (_) =>
                        setState(() => _activeProject = _infiniteLoopProject()),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Network Firewall'),
                    selected: _activeProject.id == 'proto_network_firewall',
                    onSelected: (_) => setState(
                      () => _activeProject = _blockedNetworkProject(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Expanded(
              flex: 3,
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: SandboxWebViewWidget(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              flex: 2,
              child: Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Text(
                        'Console & Watchdog Log (${sandboxState.logs.length})',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: sandboxState.logs.isEmpty
                          ? const Center(
                              child: Text('Tap Run to execute prototype.'),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(8),
                              itemCount: sandboxState.logs.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final entry = sandboxState.logs[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    '[${entry.severity.name.toUpperCase()}] ${entry.message}',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      color:
                                          entry.severity ==
                                              SandboxLogSeverity.error
                                          ? colorScheme.error
                                          : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(title: const Text('Phase 1: Sandbox & Module Prototype')),
      body: body,
    );
  }
}
