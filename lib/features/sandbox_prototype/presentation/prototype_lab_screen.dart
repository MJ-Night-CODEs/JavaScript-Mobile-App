import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../guided_projects/data/guided_project_library.dart';
import '../../guided_projects/domain/guided_project.dart';
import '../../guided_projects/domain/guided_workspace.dart';
import '../../guided_projects/presentation/guided_step_bar.dart';
import '../../sandbox/application/sandbox_watchdog_controller.dart';
import '../../sandbox/domain/virtual_file.dart';
import '../../sandbox/presentation/sandbox_webview_widget.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../application/compiler_launch.dart';
import '../data/playground_store.dart';
import '../domain/playground_templates.dart';
import '../domain/playground_workspace.dart';
import 'code_editor_support.dart';
import 're_editor_api.dart';

/// The JS Compiler: an offline editor for JavaScript, HTML and CSS that runs
/// the project in the isolated WebView sandbox and shows its console output
/// and live page.
///
/// This screen also hosts the app's single sandbox WebView, which lessons
/// reuse, so the Preview tab is always laid out (inside an [IndexedStack])
/// even while another tab is showing.
class PrototypeLabScreen extends ConsumerStatefulWidget {
  const PrototypeLabScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<PrototypeLabScreen> createState() => _PrototypeLabScreenState();
}

enum _Tab { code, console, preview }

class _PrototypeLabScreenState extends ConsumerState<PrototypeLabScreen> {
  PlaygroundWorkspace? _workspace;
  final _controllers = <String, CodeLineEditingController>{};
  final _editorFocus = FocusNode();
  final _consoleInput = TextEditingController();
  final _consoleScroll = ScrollController();
  _Tab _tab = _Tab.code;
  Timer? _saveTimer;
  int? _highlightLine;

  // Cached so dispose() never touches providers after unmount.
  late final PlaygroundStore _store;
  bool _autoSave = true;

  @override
  void initState() {
    super.initState();
    _store = ref.read(playgroundStoreProvider);
    _autoSave = ref.read(settingsControllerProvider).settings.autoSave;
    Future.microtask(() async {
      await ref.read(sandboxWatchdogProvider.notifier).initialize();
      await _loadWorkspace();
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    final workspace = _workspace;
    if (workspace != null && _autoSave) {
      unawaited(_store.save(_synced(workspace)));
    }
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _editorFocus.dispose();
    _consoleInput.dispose();
    _consoleScroll.dispose();
    super.dispose();
  }

  AppSettings get _settings => ref.read(settingsControllerProvider).settings;

  Future<void> _loadWorkspace() async {
    final saved = await _store.load();
    if (!mounted) return;
    final initialFile = switch (_settings.defaultEditorTab) {
      DefaultEditorTab.html => 'index.html',
      DefaultEditorTab.css => 'styles.css',
      DefaultEditorTab.js => 'main.js',
    };
    _replaceWorkspace(
      saved ??
          PlaygroundWorkspace.fromTemplate(
            playgroundTemplates.first,
            activeFile: initialFile,
          ),
    );
    // A program may have been opened before this screen was first built.
    final pending = ref.read(compilerLaunchProvider);
    if (pending != null) _applyLaunch(pending);
  }

  /// Opens code sent from Programs or Q&A, keeping the learner's previous
  /// project one tap away.
  void _applyLaunch(CompilerLaunchRequest request) {
    // Cleared after the current notification so every listener sees it.
    final launches = ref.read(compilerLaunchProvider.notifier);
    Future.microtask(() => launches.consumed(request.serial));
    final previous = _workspace == null ? null : _synced(_workspace!);
    _replaceWorkspace(request.workspace);
    _scheduleSave();
    setState(() => _tab = _Tab.code);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Opened "${request.workspace.displayTitle}"'),
          // Snackbars with an action stay until dismissed by default; this
          // one must not follow the learner to other screens.
          persist: false,
          duration: const Duration(seconds: 6),
          action: previous == null
              ? null
              : SnackBarAction(
                  label: 'Undo',
                  onPressed: () {
                    if (!mounted) return;
                    _replaceWorkspace(previous);
                    _scheduleSave();
                  },
                ),
        ),
      );
    if (request.run) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _run();
      });
    }
  }

  /// What Reset goes back to: a guided step's starting code, or the
  /// workspace's template.
  PlaygroundWorkspace _resetOf(PlaygroundWorkspace workspace) {
    final step = GuidedStepRef.parse(workspace.templateId);
    final project = step == null ? null : guidedProjectById(step.projectId);
    if (step != null && project != null && step.step < project.steps.length) {
      return workspaceForStep(project, step.step);
    }
    return PlaygroundWorkspace.fromTemplate(
      playgroundTemplateById(workspace.templateId),
    );
  }

  void _replaceWorkspace(PlaygroundWorkspace workspace) {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    setState(() {
      _workspace = workspace;
      _highlightLine = null;
    });
  }

  CodeLineEditingController _controllerFor(String path) {
    return _controllers.putIfAbsent(path, () {
      final controller = CodeLineEditingController.fromText(
        _workspace?.files[path] ?? '',
      );
      controller.addListener(_scheduleSave);
      return controller;
    });
  }

  /// The workspace with every open editor's current text.
  PlaygroundWorkspace _synced(PlaygroundWorkspace workspace) {
    var next = workspace;
    for (final entry in _controllers.entries) {
      if (next.files.containsKey(entry.key)) {
        next = next.withContent(entry.key, entry.value.text);
      }
    }
    return next;
  }

  void _scheduleSave() {
    if (!_autoSave) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), () {
      final workspace = _workspace;
      if (workspace == null || !mounted) return;
      _workspace = _synced(workspace);
      unawaited(_store.save(_workspace!));
    });
  }

  void _openFile(String path) {
    final workspace = _workspace;
    if (workspace == null) return;
    setState(() {
      _workspace = _synced(workspace).copyWith(activeFile: path);
      _highlightLine = null;
      _tab = _Tab.code;
    });
  }

  // ---------------------------------------------------------------- running

  Future<void> _run() async {
    final workspace = _workspace;
    if (workspace == null) return;
    FocusScope.of(context).unfocus();
    final synced = _synced(workspace);
    _workspace = synced;
    if (_autoSave) unawaited(_store.save(synced));

    final sandbox = ref.read(sandboxWatchdogProvider.notifier);
    final runFile = synced.activeFile;
    final (:project, :notes) = synced.toProject(runFile: runFile);
    setState(() {
      _highlightLine = null;
      _tab = _prefersPreview(synced, runFile) ? _Tab.preview : _Tab.console;
    });
    if (!await sandbox.waitUntilAttached()) {
      sandbox.appendNote(
        'The sandbox is still starting. Wait a moment and tap Run again.',
      );
      return;
    }
    await sandbox.runProject(
      project,
      clearConsoleBeforeRun: _settings.autoClearConsole,
    );
    for (final note in notes) {
      sandbox.appendNote(note);
    }
  }

  bool _prefersPreview(PlaygroundWorkspace workspace, String runFile) {
    switch (workspace.runModeFor(runFile)) {
      case PlaygroundRunMode.page:
        return true;
      case PlaygroundRunMode.script:
        return _touchesPage(workspace.files[runFile] ?? '');
      case PlaygroundRunMode.project:
        break;
    }
    final template = playgroundTemplates
        .where((t) => t.id == workspace.templateId)
        .firstOrNull;
    if (template != null && workspace.templateId != 'blank') {
      return template.output == PlaygroundOutput.preview;
    }
    final js = workspace.files.entries
        .where((e) => e.key.endsWith('.js'))
        .map((e) => e.value)
        .join('\n');
    return _touchesPage(js);
  }

  static bool _touchesPage(String js) =>
      js.contains('document.') || js.contains('querySelector');

  Future<void> _stop() => ref
      .read(sandboxWatchdogProvider.notifier)
      .stopExecution(reason: 'Stopped from the compiler.');

  /// Opens [line] (1-based) of [path] in the editor, highlighted.
  void _jumpTo(String path, int? line) {
    final workspace = _workspace;
    if (workspace == null || !workspace.files.containsKey(path)) return;
    _openFile(path);
    if (line == null || line < 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = _controllerFor(path);
      final index = (line - 1).clamp(0, controller.lineCount - 1);
      controller.selectLine(index);
      controller.makeCursorCenterIfInvisible();
      setState(() => _highlightLine = index + 1);
    });
  }

  // ----------------------------------------------------------- file actions

  Future<void> _addFile() async {
    final workspace = _workspace;
    if (workspace == null) return;
    final name = TextEditingController();
    String? error;
    final path = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New file'),
          content: TextField(
            controller: name,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'File name',
              hintText: 'utils.js',
              errorText: error,
              helperText: '.js, .html, .css or .json',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                try {
                  Navigator.pop(
                    context,
                    workspace.validateNewFileName(name.text),
                  );
                } on VirtualPathException catch (e) {
                  setDialogState(() => error = e.message);
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    if (path == null || !mounted) return;
    setState(() {
      _workspace = _synced(workspace).addFile(path);
      _tab = _Tab.code;
    });
    _scheduleSave();
  }

  Future<void> _deleteFile(String path) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $path?'),
        content: const Text('This removes the file from your project.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final workspace = _workspace;
    if (workspace == null) return;
    _controllers.remove(path)?.dispose();
    setState(() => _workspace = _synced(workspace).removeFile(path));
    _scheduleSave();
  }

  Future<void> _pickTemplate() async {
    final template = await showModalBottomSheet<PlaygroundTemplate>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (context, scroll) => ListView(
          controller: scroll,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Start from an example',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final t in playgroundTemplates)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.badge,
                  foregroundColor: Colors.white,
                  child: Icon(t.icon, size: 20),
                ),
                title: Text(t.title),
                subtitle: Text(t.description),
                onTap: () => Navigator.pop(context, t),
              ),
          ],
        ),
      ),
    );
    if (template == null || !mounted) return;
    final current = _workspace;
    if (current != null && _hasEdits(current)) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Open "${template.title}"?'),
          content: const Text(
            'Your current code will be replaced. Copy it first if you want to keep it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    _replaceWorkspace(PlaygroundWorkspace.fromTemplate(template));
    _scheduleSave();
  }

  bool _hasEdits(PlaygroundWorkspace workspace) {
    final synced = _synced(workspace);
    final template = playgroundTemplates
        .where((t) => t.id == synced.templateId)
        .firstOrNull;
    return template == null || !template.isUntouched(synced.files);
  }

  Future<void> _copyActiveFile() async {
    final workspace = _workspace;
    if (workspace == null) return;
    await Clipboard.setData(
      ClipboardData(text: _controllerFor(workspace.activeFile).text),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Copied ${workspace.activeFile}')));
  }

  void _importProject(VirtualProject project) {
    _replaceWorkspace(PlaygroundWorkspace.fromProject(project));
    _scheduleSave();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${project.name}" copied into the editor')),
    );
  }

  void _showEngineInfo(SandboxState sandbox) {
    final caps = sandbox.capabilities;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final live = ref.watch(sandboxWatchdogProvider);
          final controller = ref.read(sandboxWatchdogProvider.notifier);
          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Text(
                'Sandbox engine',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                caps == null
                    ? 'Checking Android WebView…'
                    : 'Android ${caps.release} (API ${caps.sdkInt}) • '
                          'WebView ${caps.webViewVersionName.isEmpty ? 'unavailable' : caps.webViewVersionName}',
              ),
              Text(
                'Renderer kill switch: ${caps?.supportsRendererTerminate == true ? 'available' : 'not available (Loop Guard used)'}',
              ),
              Text(
                'Sandbox #${live.sandboxGeneration} • recoveries: ${live.recoveryCount}',
              ),
              Text('Run time limit: ${live.timeoutMs} ms (change in Settings)'),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Loop Guard'),
                subtitle: const Text(
                  'Stops runaway loops inside the page, keeping the preview. '
                  'Without it the watchdog restarts the whole sandbox.',
                ),
                value: live.effectiveLoopGuardEnabled,
                onChanged: controller.setLoopGuardOverride,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.cleaning_services_outlined),
                title: const Text('Clear sandbox storage'),
                subtitle: const Text('localStorage, cookies and cache'),
                onTap: () {
                  unawaited(controller.clearSandboxStorage());
                  Navigator.pop(context);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    ref.listen(compilerLaunchProvider, (_, request) {
      if (request != null && _workspace != null) _applyLaunch(request);
    });
    final sandbox = ref.watch(sandboxWatchdogProvider);
    final settings = ref.watch(settingsControllerProvider).settings;
    _autoSave = settings.autoSave;
    final workspace = _workspace;
    final running =
        sandbox.status == SandboxRunStatus.starting ||
        sandbox.status == SandboxRunStatus.running ||
        sandbox.status == SandboxRunStatus.recovering;
    final errorCount = sandbox.logs
        .where((l) => l.severity == SandboxLogSeverity.error)
        .length;
    final guidedStep = workspace == null
        ? null
        : GuidedStepRef.parse(workspace.templateId);

    final body = Column(
      children: [
        _Toolbar(
          title: workspace?.displayTitle ?? 'Loading…',
          running: running,
          canUndo:
              workspace != null && _controllerFor(workspace.activeFile).canUndo,
          canRedo:
              workspace != null && _controllerFor(workspace.activeFile).canRedo,
          onTemplates: _pickTemplate,
          onUndo: () => setState(() {
            _controllerFor(workspace!.activeFile).undo();
          }),
          onRedo: () => setState(() {
            _controllerFor(workspace!.activeFile).redo();
          }),
          onRun: workspace == null ? null : _run,
          onStop: _stop,
          onMenu: (action) => switch (action) {
            _MenuAction.newFile => _addFile(),
            _MenuAction.copy => _copyActiveFile(),
            _MenuAction.reset =>
              workspace == null ? null : _replaceWorkspace(_resetOf(workspace)),
            _MenuAction.engine => _showEngineInfo(sandbox),
          },
        ),
        if (guidedStep != null)
          GuidedStepBar(
            key: ValueKey(guidedStep),
            stepRef: guidedStep,
            snapshot: () => _synced(_workspace!),
            onChecked: () {
              if (mounted) _run();
            },
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: SegmentedButton<_Tab>(
            showSelectedIcon: false,
            segments: [
              const ButtonSegment(
                value: _Tab.code,
                icon: Icon(Icons.code),
                label: Text('Code'),
              ),
              ButtonSegment(
                value: _Tab.console,
                icon: Badge(
                  isLabelVisible: errorCount > 0,
                  label: Text('$errorCount'),
                  child: const Icon(Icons.terminal),
                ),
                label: const Text('Console'),
              ),
              const ButtonSegment(
                value: _Tab.preview,
                icon: Icon(Icons.web),
                label: Text('Preview'),
              ),
            ],
            selected: {_tab},
            onSelectionChanged: (s) {
              FocusScope.of(context).unfocus();
              setState(() => _tab = s.first);
            },
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _tab.index,
            children: [
              workspace == null
                  ? const Center(child: CircularProgressIndicator())
                  : _buildCodeTab(workspace, settings),
              _ConsoleView(
                state: sandbox,
                input: _consoleInput,
                scroll: _consoleScroll,
                files: workspace?.files.keys.toSet() ?? const {},
                onJump: _jumpTo,
                onSubmit: (text) {
                  _consoleInput.clear();
                  unawaited(
                    ref
                        .read(sandboxWatchdogProvider.notifier)
                        .evaluateInPage(text),
                  );
                },
                onClear: ref.read(sandboxWatchdogProvider.notifier).clearLogs,
              ),
              _PreviewView(
                state: sandbox,
                onShowConsole: () => setState(() => _tab = _Tab.console),
                onImport: _importProject,
              ),
            ],
          ),
        ),
      ],
    );

    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: labHeaderBackground,
        title: const Text('JS Compiler'),
      ),
      body: body,
    );
  }

  Widget _buildCodeTab(PlaygroundWorkspace workspace, AppSettings settings) {
    final path = workspace.activeFile;
    final controller = _controllerFor(path);
    final appDark = Theme.of(context).brightness == Brightness.dark;
    final dark = switch (settings.editorTheme) {
      EditorThemePreference.matchApp => appDark,
      EditorThemePreference.light => false,
      EditorThemePreference.dark => true,
    };
    final background = dark ? CodePalette.background : const Color(0xFFFFFFFF);
    final foreground = dark ? CodePalette.text : const Color(0xFF383A42);
    final gutter = dark ? CodePalette.gutter : const Color(0xFF9D9D9F);
    final brand = Theme.of(context).colorScheme.primary;

    final editor = CodeEditor(
      key: ValueKey('editor-$path'),
      controller: controller,
      focusNode: _editorFocus,
      // The package defaults to true, which would raise the keyboard whenever
      // this screen is built, including in the background for lessons.
      autofocus: false,
      wordWrap: settings.wordWrap,
      toolbarController: mobileSelectionToolbar,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 48),
      style: CodeEditorStyle(
        fontSize: settings.codeFontSize,
        fontFamily: 'monospace',
        fontHeight: 1.45,
        textColor: foreground,
        backgroundColor: background,
        cursorColor: dark ? Colors.white : brand,
        cursorLineColor: dark
            ? Colors.white.withValues(alpha: 0.06)
            : brand.withValues(alpha: 0.06),
        selectionColor: brand.withValues(alpha: 0.35),
        codeTheme: settings.syntaxHighlighting
            ? highlightThemeFor(path, dark: dark)
            : null,
      ),
      indicatorBuilder: settings.lineNumbers
          ? (context, editing, chunk, notifier) => DefaultCodeLineNumber(
              controller: editing,
              notifier: notifier,
              textStyle: TextStyle(
                color: gutter,
                fontSize: settings.codeFontSize,
                fontFamily: 'monospace',
                height: 1.45,
              ),
              focusedTextStyle: TextStyle(
                color: _highlightLine != null ? Colors.redAccent : foreground,
                fontSize: settings.codeFontSize,
                fontFamily: 'monospace',
                height: 1.45,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
      leadingDivider: settings.lineNumbers
          ? Container(width: 1, color: gutter.withValues(alpha: 0.4))
          : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FileTabs(
          files: workspace.files.keys.toList(),
          active: path,
          onOpen: _openFile,
          onAdd: _addFile,
          onDelete: _deleteFile,
        ),
        if (_highlightLine == null)
          _RunHint(mode: _synced(workspace).runModeFor(path), path: path),
        if (_highlightLine != null)
          Material(
            color: Colors.red.shade50,
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.error_outline, color: Colors.red),
              title: Text('Error reported on line $_highlightLine of $path'),
              trailing: IconButton(
                tooltip: 'Dismiss',
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _highlightLine = null),
              ),
            ),
          ),
        Expanded(
          child: Container(
            color: background,
            child: path.endsWith('.js')
                ? CodeAutocomplete(
                    viewBuilder: (context, notifier, onSelected) =>
                        CompletionListView(
                          notifier: notifier,
                          onSelected: onSelected,
                        ),
                    promptsBuilder: jsPromptsBuilder,
                    child: editor,
                  )
                : editor,
          ),
        ),
        CodeEditorTapRegion(
          child: _KeyBar(controller: controller, path: path),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- widgets

/// Tells the learner, before they tap Run, when Run will not start from
/// `index.html` and `main.js`.
class _RunHint extends StatelessWidget {
  const _RunHint({required this.mode, required this.path});

  final PlaygroundRunMode mode;
  final String path;

  @override
  Widget build(BuildContext context) {
    final text = switch (mode) {
      PlaygroundRunMode.project => null,
      PlaygroundRunMode.script =>
        'Run executes $path on its own: no other file loads it.',
      PlaygroundRunMode.page => 'Run shows $path as the page.',
    };
    if (text == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Icon(
              Icons.play_circle_outline,
              size: 18,
              color: scheme.onSecondaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _MenuAction { newFile, copy, reset, engine }

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.title,
    required this.running,
    required this.canUndo,
    required this.canRedo,
    required this.onTemplates,
    required this.onUndo,
    required this.onRedo,
    required this.onRun,
    required this.onStop,
    required this.onMenu,
  });

  final String title;
  final bool running;
  final bool canUndo;
  final bool canRedo;
  final VoidCallback onTemplates;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback? onRun;
  final VoidCallback onStop;
  final ValueChanged<_MenuAction> onMenu;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: TextButton.icon(
                onPressed: onTemplates,
                icon: const Icon(Icons.folder_open_outlined),
                label: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              ),
            ),
            IconButton(
              tooltip: 'Undo',
              onPressed: canUndo ? onUndo : null,
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              tooltip: 'Redo',
              onPressed: canRedo ? onRedo : null,
              icon: const Icon(Icons.redo),
            ),
            PopupMenuButton<_MenuAction>(
              tooltip: 'More',
              onSelected: onMenu,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _MenuAction.newFile,
                  child: ListTile(
                    leading: Icon(Icons.note_add_outlined),
                    title: Text('New file'),
                  ),
                ),
                PopupMenuItem(
                  value: _MenuAction.copy,
                  child: ListTile(
                    leading: Icon(Icons.copy),
                    title: Text('Copy this file'),
                  ),
                ),
                PopupMenuItem(
                  value: _MenuAction.reset,
                  child: ListTile(
                    leading: Icon(Icons.restart_alt),
                    title: Text('Reset example'),
                  ),
                ),
                PopupMenuItem(
                  value: _MenuAction.engine,
                  child: ListTile(
                    leading: Icon(Icons.memory),
                    title: Text('Sandbox engine'),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            running
                ? FilledButton.icon(
                    onPressed: onStop,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                      backgroundBuilder: AppTheme.plainBackground,
                    ),
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop'),
                  )
                : FilledButton.icon(
                    onPressed: onRun,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Run'),
                  ),
          ],
        ),
      ),
    );
  }
}

class _FileTabs extends StatelessWidget {
  const _FileTabs({
    required this.files,
    required this.active,
    required this.onOpen,
    required this.onAdd,
    required this.onDelete,
  });

  final List<String> files;
  final String active;
  final ValueChanged<String> onOpen;
  final VoidCallback onAdd;
  final ValueChanged<String> onDelete;

  IconData _icon(String path) {
    if (path.endsWith('.html')) return Icons.html;
    if (path.endsWith('.css')) return Icons.css;
    if (path.endsWith('.json')) return Icons.data_object;
    return Icons.javascript;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        children: [
          for (final path in files)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onLongPress: PlaygroundWorkspace.coreFiles.contains(path)
                    ? null
                    : () => onDelete(path),
                child: ChoiceChip(
                  avatar: Icon(_icon(path), size: 18),
                  label: Text(path),
                  selected: path == active,
                  showCheckmark: false,
                  onSelected: (_) => onOpen(path),
                ),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('File'),
            tooltip: 'New file',
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

/// Symbols that are slow to reach on a phone keyboard, one tap each.
class _KeyBar extends StatelessWidget {
  const _KeyBar({required this.controller, required this.path});

  final CodeLineEditingController controller;
  final String path;

  void _insert(String text, {int cursorBack = 0}) {
    controller.replaceSelection(text);
    for (var i = 0; i < cursorBack; i++) {
      controller.moveCursor(AxisDirection.left);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isJs = path.endsWith('.js');
    final isHtml = path.endsWith('.html');
    final keys = <(String, VoidCallback)>[
      ('⇥', controller.applyIndent),
      ('←', () => controller.moveCursor(AxisDirection.left)),
      ('→', () => controller.moveCursor(AxisDirection.right)),
      ('{ }', () => _insert('{}', cursorBack: 1)),
      ('( )', () => _insert('()', cursorBack: 1)),
      ('[ ]', () => _insert('[]', cursorBack: 1)),
      (';', () => _insert(';')),
      ('=', () => _insert('=')),
      if (isJs) ('=>', () => _insert(' => ')),
      ("' '", () => _insert("''", cursorBack: 1)),
      ('" "', () => _insert('""', cursorBack: 1)),
      if (isJs) ('` `', () => _insert('``', cursorBack: 1)),
      if (isJs) (r'${}', () => _insert(r'${}', cursorBack: 1)),
      ('<', () => _insert('<')),
      ('>', () => _insert('>')),
      ('/', () => _insert('/')),
      ('.', () => _insert('.')),
      (':', () => _insert(':')),
      ('!', () => _insert('!')),
      ('&', () => _insert('&')),
      ('|', () => _insert('|')),
      if (isJs) ('log', () => _insert('console.log();', cursorBack: 2)),
      if (isHtml) ('</>', () => _insert('<div></div>', cursorBack: 6)),
    ];
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      child: SizedBox(
        height: 46,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          itemCount: keys.length,
          separatorBuilder: (_, _) => const SizedBox(width: 4),
          itemBuilder: (context, i) {
            final (label, action) = keys[i];
            return Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(color: colors.outlineVariant),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                canRequestFocus: false,
                onTap: action,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 40),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        // Text presentation selector stops Android drawing
                        // the arrows as emoji.
                        '$label${label.length == 1 ? '\uFE0E' : ''}',
                        semanticsLabel: switch (label) {
                          '⇥' => 'Indent',
                          '←' => 'Cursor left',
                          '→' => 'Cursor right',
                          'log' => 'Insert console.log',
                          _ => label,
                        },
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ConsoleView extends StatelessWidget {
  const _ConsoleView({
    required this.state,
    required this.input,
    required this.scroll,
    required this.files,
    required this.onJump,
    required this.onSubmit,
    required this.onClear,
  });

  final SandboxState state;
  final TextEditingController input;
  final ScrollController scroll;
  final Set<String> files;
  final void Function(String path, int? line) onJump;
  final ValueChanged<String> onSubmit;
  final VoidCallback onClear;

  static final _runPath = RegExp(r'/run_\d+/(.+?)(?:[?#].*)?$');

  /// Maps a sandbox URL such as `http://127.0.0.1:1234/token/run_3/main.js`
  /// back to the project file name.
  String? _fileOf(String? source) {
    if (source == null || source.isEmpty) return null;
    final match = _runPath.firstMatch(source);
    final path = match?.group(1);
    if (path == null) return null;
    if (path.startsWith('inline-script-')) return 'index.html';
    return files.contains(path) ? path : null;
  }

  String _statusText() {
    return switch (state.status) {
      SandboxRunStatus.idle => 'Tap Run to execute your code.',
      SandboxRunStatus.starting || SandboxRunStatus.running => 'Running…',
      SandboxRunStatus.completed =>
        'Finished${state.lastRunMs == null ? '' : ' in ${state.lastRunMs} ms'}',
      SandboxRunStatus.stopped => 'Stopped',
      SandboxRunStatus.recovering => 'Restarting the sandbox…',
      SandboxRunStatus.error => 'Could not run',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final errors = state.logs
        .where((l) => l.severity == SandboxLogSeverity.error)
        .length;
    final warnings = state.logs
        .where((l) => l.severity == SandboxLogSeverity.warn)
        .length;
    if (state.logs.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) {
          scroll.jumpTo(scroll.position.maxScrollExtent);
        }
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${_statusText()} • $errors error${errors == 1 ? '' : 's'}'
                  ' • $warnings warning${warnings == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              IconButton(
                tooltip: 'Clear console',
                onPressed: onClear,
                icon: const Icon(Icons.block),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: CodePalette.background,
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: state.logs.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Console output appears here.\n'
                        'console.log, warnings, errors and the results of '
                        'commands you type below.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: CodePalette.gutter),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scroll,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: state.logs.length,
                    itemBuilder: (context, i) {
                      final entry = state.logs[i];
                      final file = _fileOf(entry.source);
                      final started = state.runStartedAt;
                      final offset = started == null
                          ? null
                          : entry.timestamp.difference(started).inMilliseconds;
                      return _ConsoleLine(
                        entry: entry,
                        file: file,
                        offsetMs: offset,
                        onJump: file == null
                            ? null
                            : () => onJump(file, entry.line),
                      );
                    },
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: TextField(
            controller: input,
            style: const TextStyle(fontFamily: 'monospace'),
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.send,
            onSubmitted: onSubmit,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: Icon(Icons.chevron_right, color: colors.primary),
              hintText: "document.title  or  2 + 2",
              helperText: 'Runs in the live page of your last run',
              suffixIcon: IconButton(
                tooltip: 'Run command',
                icon: const Icon(Icons.send),
                onPressed: () => onSubmit(input.text),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConsoleLine extends StatelessWidget {
  const _ConsoleLine({
    required this.entry,
    required this.file,
    required this.offsetMs,
    required this.onJump,
  });

  final SandboxLogEntry entry;
  final String? file;
  final int? offsetMs;
  final VoidCallback? onJump;

  @override
  Widget build(BuildContext context) {
    final (icon, color, tint) = switch (entry.severity) {
      SandboxLogSeverity.error => (
        Icons.cancel,
        const Color(0xFFFF6B6B),
        const Color(0x33FF0000),
      ),
      SandboxLogSeverity.warn => (
        Icons.warning_amber,
        const Color(0xFFFFD866),
        const Color(0x22FFC107),
      ),
      SandboxLogSeverity.info => (
        Icons.info_outline,
        const Color(0xFF78DCE8),
        null,
      ),
      SandboxLogSeverity.system => (
        Icons.shield_outlined,
        CodePalette.gutter,
        null,
      ),
      SandboxLogSeverity.input => (
        Icons.chevron_right,
        CodePalette.identifier,
        null,
      ),
      SandboxLogSeverity.log => (null, CodePalette.text, null),
    };
    return InkWell(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: entry.message));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Copied console line')));
      },
      child: Container(
        color: tint,
        padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 22,
              child: icon == null ? null : Icon(icon, size: 16, color: color),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    entry.message,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      height: 1.35,
                      color: color,
                      fontStyle: entry.severity == SandboxLogSeverity.system
                          ? FontStyle.italic
                          : null,
                    ),
                  ),
                  if (onJump != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: ActionChip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.my_location, size: 16),
                        label: Text(
                          entry.line == null
                              ? 'Open $file'
                              : 'Go to $file:${entry.line}',
                        ),
                        onPressed: onJump,
                      ),
                    ),
                ],
              ),
            ),
            if (offsetMs != null && offsetMs! >= 0)
              Padding(
                padding: const EdgeInsets.only(left: 6, top: 1),
                child: Text(
                  '+${offsetMs}ms',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: CodePalette.gutter,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreviewView extends StatelessWidget {
  const _PreviewView({
    required this.state,
    required this.onShowConsole,
    required this.onImport,
  });

  final SandboxState state;
  final VoidCallback onShowConsole;
  final ValueChanged<VirtualProject> onImport;

  @override
  Widget build(BuildContext context) {
    final project = state.lastProject;
    final fromElsewhere =
        project != null && !project.id.startsWith('compiler_');
    final last = state.logs.isEmpty ? null : state.logs.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (fromElsewhere)
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.school_outlined),
              title: Text('Showing: ${project.name}'),
              subtitle: const Text('Ran from a lesson'),
              trailing: TextButton(
                onPressed: () => onImport(project),
                child: const Text('Edit here'),
              ),
            ),
          ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: const SandboxWebViewWidget(),
          ),
        ),
        InkWell(
          onTap: onShowConsole,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Row(
              children: [
                const Icon(Icons.terminal, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    last == null
                        ? 'Tap Run to see your page here.'
                        : last.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
