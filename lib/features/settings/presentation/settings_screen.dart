import '../../backup/data/backup_files.dart';
import '../../backup/data/backup_service.dart';
import '../../engagement/application/engagement_controller.dart';
import '../../guided_projects/application/guided_progress.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/learning_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/adaptive_layout.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../sandbox/application/sandbox_watchdog_controller.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';

final storageStatsProvider = FutureProvider<DatabaseStorageStats>((ref) {
  return ref.watch(learningRepositoryProvider).getStorageStats();
});

/// Real, persisted application settings covering Appearance, Learning, Editor,
/// Sandbox, Storage & Data, and Application info.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    super.key,
    required this.onReplayOnboarding,
    required this.onOpenAboutPrivacy,
    required this.onDataChanged,
  });

  final VoidCallback onReplayOnboarding;
  final VoidCallback onOpenAboutPrivacy;
  final VoidCallback onDataChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsControllerProvider);
    final settings = settingsState.settings;
    final ctrl = ref.read(settingsControllerProvider.notifier);
    final sandboxCtrl = ref.read(sandboxWatchdogProvider.notifier);
    final statsAsync = ref.watch(storageStatsProvider);
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(title: 'Appearance', icon: Icons.palette_outlined),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'App Theme',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                // Three buttons in a row do not fit large text: a list then.
                if (usesLargeText(context))
                  RadioGroup<ThemeMode>(
                    groupValue: settings.themeMode,
                    onChanged: (mode) {
                      if (mode != null) ctrl.setThemeMode(mode);
                    },
                    child: const Column(
                      children: [
                        RadioListTile(
                          value: ThemeMode.system,
                          contentPadding: EdgeInsets.zero,
                          title: Text('System'),
                        ),
                        RadioListTile(
                          value: ThemeMode.light,
                          contentPadding: EdgeInsets.zero,
                          title: Text('Light'),
                        ),
                        RadioListTile(
                          value: ThemeMode.dark,
                          contentPadding: EdgeInsets.zero,
                          title: Text('Dark'),
                        ),
                      ],
                    ),
                  )
                else
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (sel) => ctrl.setThemeMode(sel.first),
                  ),
                const SizedBox(height: 12),
                DropdownButtonFormField<EditorThemePreference>(
                  // Long choices wrap instead of running off the edge.
                  isExpanded: true,
                  initialValue: settings.editorTheme,
                  decoration: const InputDecoration(
                    labelText: 'Code Editor Theme',
                  ),
                  items: [
                    for (final pref in EditorThemePreference.values)
                      DropdownMenuItem(value: pref, child: Text(pref.label)),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      ctrl.update((s) => s.copyWith(editorTheme: val));
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Code Font Size: ${settings.codeFontSize.round()} sp',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Slider(
                  value: settings.codeFontSize,
                  min: 12,
                  max: 22,
                  divisions: 10,
                  label: '${settings.codeFontSize.round()} sp',
                  onChanged: (v) =>
                      ctrl.update((s) => s.copyWith(codeFontSize: v)),
                ),
                Text(
                  'General Text Scale: ${(settings.textScale * 100).round()}%',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Slider(
                  value: settings.textScale,
                  min: 0.85,
                  max: 1.4,
                  divisions: 11,
                  label: '${(settings.textScale * 100).round()}%',
                  onChanged: (v) =>
                      ctrl.update((s) => s.copyWith(textScale: v)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(title: 'Learning', icon: Icons.school_outlined),
        Card(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: DropdownButtonFormField<LearningDifficultyFilter>(
                  // Long choices wrap instead of running off the edge.
                  isExpanded: true,
                  initialValue: settings.difficulty,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Path Difficulty',
                  ),
                  items: [
                    for (final d in LearningDifficultyFilter.values)
                      DropdownMenuItem(value: d, child: Text(d.label)),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      ctrl.update((s) => s.copyWith(difficulty: val));
                    }
                  },
                ),
              ),
              SwitchListTile(
                title: const Text('Show Hints Automatically'),
                subtitle: const Text(
                  'Display first-principles hints before an attempt when enabled',
                ),
                value: settings.autoShowHints,
                onChanged: (v) =>
                    ctrl.update((s) => s.copyWith(autoShowHints: v)),
              ),
              SwitchListTile(
                title: const Text('Daily Offline Challenge'),
                subtitle: const Text(
                  'Show a daily predict-before-run challenge on the Home Dashboard',
                ),
                value: settings.dailyChallengeEnabled,
                onChanged: (v) =>
                    ctrl.update((s) => s.copyWith(dailyChallengeEnabled: v)),
              ),
              ListTile(
                leading: const Icon(Icons.replay_outlined),
                title: const Text('Replay Onboarding'),
                subtitle: const Text(
                  'Review how Predict Before Run and Sandbox work',
                ),
                onTap: onReplayOnboarding,
              ),
              ListTile(
                leading: Icon(Icons.restore, color: colors.error),
                title: const Text('Reset Preferences'),
                subtitle: const Text(
                  'Restore default appearance, editor & sandbox settings',
                ),
                onTap: () => _confirmAction(
                  context,
                  title: 'Reset Preferences?',
                  message: 'This restores default theme, editor, and sandbox settings. Your lesson progress and projects will stay intact.',
                  confirmLabel: 'Reset',
                  onConfirm: () => ctrl.resetPreferences(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(title: 'Editor', icon: Icons.edit_note_outlined),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Syntax Highlighting'),
                value: settings.syntaxHighlighting,
                onChanged: (v) =>
                    ctrl.update((s) => s.copyWith(syntaxHighlighting: v)),
              ),
              SwitchListTile(
                title: const Text('Auto-Indent'),
                value: settings.autoIndent,
                onChanged: (v) => ctrl.update((s) => s.copyWith(autoIndent: v)),
              ),
              SwitchListTile(
                title: const Text('Line Numbers'),
                value: settings.lineNumbers,
                onChanged: (v) =>
                    ctrl.update((s) => s.copyWith(lineNumbers: v)),
              ),
              SwitchListTile(
                title: const Text('Word Wrap'),
                value: settings.wordWrap,
                onChanged: (v) => ctrl.update((s) => s.copyWith(wordWrap: v)),
              ),
              SwitchListTile(
                title: const Text('Auto-Save on Edit & Pause'),
                value: settings.autoSave,
                onChanged: (v) => ctrl.update((s) => s.copyWith(autoSave: v)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: DropdownButtonFormField<DefaultEditorTab>(
                  // Long choices wrap instead of running off the edge.
                  isExpanded: true,
                  initialValue: settings.defaultEditorTab,
                  decoration: const InputDecoration(
                    labelText: 'Default Code Lab Tab',
                  ),
                  items: [
                    for (final tab in DefaultEditorTab.values)
                      DropdownMenuItem(value: tab, child: Text(tab.label)),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      ctrl.update((s) => s.copyWith(defaultEditorTab: val));
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Sandbox Execution',
          icon: Icons.security_outlined,
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Execution Timeout: ${(settings.sandboxTimeoutMs / 1000).toStringAsFixed(1)}s',
                  ),
                ),
                Slider(
                  value: settings.sandboxTimeoutMs.toDouble(),
                  min: 1000,
                  max: 15000,
                  divisions: 14,
                  label:
                      '${(settings.sandboxTimeoutMs / 1000).toStringAsFixed(1)}s',
                  onChanged: (v) => ctrl.update(
                    (s) => s.copyWith(sandboxTimeoutMs: v.round()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Console Entry Limit: ${settings.consoleLimit}'),
                ),
                Slider(
                  value: settings.consoleLimit.toDouble(),
                  min: 50,
                  max: 500,
                  divisions: 9,
                  label: '${settings.consoleLimit}',
                  onChanged: (v) =>
                      ctrl.update((s) => s.copyWith(consoleLimit: v.round())),
                ),
                SwitchListTile(
                  title: const Text('Auto-Clear Console Before Run'),
                  value: settings.autoClearConsole,
                  onChanged: (v) =>
                      ctrl.update((s) => s.copyWith(autoClearConsole: v)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: DropdownButtonFormField<LoopGuardMode>(
                    // Long choices wrap instead of running off the edge.
                    isExpanded: true,
                    initialValue: settings.loopGuardMode,
                    decoration: const InputDecoration(
                      labelText: 'Infinite Loop Protection Mode',
                    ),
                    items: [
                      for (final mode in LoopGuardMode.values)
                        DropdownMenuItem(value: mode, child: Text(mode.label)),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        ctrl.update((s) => s.copyWith(loopGuardMode: val));
                      }
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Clear Sandbox Storage & Cookies'),
                  subtitle: const Text(
                    'Wipes sandbox localStorage, cookies & WebView cache',
                  ),
                  onTap: () async {
                    await sandboxCtrl.clearSandboxStorage();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Sandbox storage and cookies cleared.'),
                        ),
                      );
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.refresh_outlined),
                  title: const Text('Reset Sandbox WebView'),
                  subtitle: const Text(
                    'Stops execution and mounts a fresh WebView',
                  ),
                  onTap: () async {
                    await sandboxCtrl.stopExecution(
                      reason: 'Sandbox reset from Settings.',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fresh sandbox WebView mounted.'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(title: 'Storage & Data', icon: Icons.storage_outlined),
        Card(
          child: Column(
            children: [
              statsAsync.when(
                data: (stats) => ListTile(
                  leading: const Icon(Icons.dataset_outlined),
                  title: Text('Local SQLite Records: ${stats.totalRecords}'),
                  subtitle: Text(
                    'Lessons: ${stats.lessonProgressCount} • Assessments: ${stats.assessmentAttemptCount} • '
                    'Projects: ${stats.projectCount} • Bookmarks: ${stats.bookmarkCount} • '
                    'Activity: ${stats.activityCount}',
                  ),
                ),
                loading: () => const ListTile(
                  leading: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  title: Text('Reading local database stats...'),
                ),
                error: (err, _) => ListTile(
                  leading: Icon(Icons.error_outline, color: colors.error),
                  title: const Text('Database status unavailable'),
                  subtitle: Text(err.toString()),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.backup_outlined),
                title: const Text('Back up progress'),
                subtitle: const Text(
                  'Save lessons, answers, streak, settings and code to a '
                  'file you choose',
                ),
                onTap: () => _backUp(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.settings_backup_restore),
                title: const Text('Restore from backup'),
                subtitle: const Text(
                  'Replace the progress on this phone with a backup file',
                ),
                onTap: () => _restore(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.history_toggle_off),
                title: const Text('Clear Temporary Activity Log'),
                onTap: () => _confirmAction(
                  context,
                  title: 'Clear Activity Log?',
                  message: 'Removes recent activity entries from your local dashboard. Lesson mastery and projects are kept.',
                  confirmLabel: 'Clear',
                  onConfirm: () async {
                    await ref
                        .read(learningRepositoryProvider)
                        .clearTemporaryActivity();
                    ref.invalidate(storageStatsProvider);
                    onDataChanged();
                  },
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: colors.error,
                ),
                title: Text(
                  'Reset All App Data',
                  style: TextStyle(color: colors.error),
                ),
                subtitle: const Text(
                  'Deletes all progress, projects, snippets, bookmarks & resets preferences',
                ),
                onTap: () => _confirmAction(
                  context,
                  title: 'Delete All App Data?',
                  message: 'This permanently deletes all local lesson progress, assessments, projects, snippets, and bookmarks on this device. This cannot be undone.',
                  confirmLabel: 'Delete Everything',
                  isDestructive: true,
                  onConfirm: () async {
                    await ref.read(learningRepositoryProvider).resetAllData();
                    await ctrl.resetPreferences(keepOnboardingCompleted: true);
                    ref.invalidate(storageStatsProvider);
                    onDataChanged();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(title: 'Application', icon: Icons.info_outline),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.verified_outlined),
                title: Text('App Version'),
                subtitle: Text('1.0.0+1 (Offline-First Android Build)'),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('About, Privacy Policy & Licenses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenAboutPrivacy,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _backUp(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final service = ref.read(backupServiceProvider);
      final text = await service.export();
      final saved = await ref
          .read(backupFilesProvider)
          .save(service.fileName(), text);
      if (!saved) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Backup saved. Keep a copy somewhere safe, such as Google Drive.',
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('The backup could not be saved: $e')),
      );
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore from a backup?'),
        content: const Text(
          'The progress, settings and code on this phone are replaced with '
          'the ones in the backup. Purchases are not affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Choose file'),
          ),
        ],
      ),
    );
    if (go != true) return;
    try {
      final text = await ref.read(backupFilesProvider).open();
      if (text == null) return;
      final summary = await ref.read(backupServiceProvider).restore(text);
      await ref.read(settingsControllerProvider.notifier).reload();
      await ref.read(engagementProvider.notifier).reload();
      await ref.read(guidedProgressProvider.notifier).reload();
      ref.invalidate(storageStatsProvider);
      onDataChanged();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Progress restored from your backup of '
            '${_longDate(summary.createdAt)}.',
          ),
        ),
      );
    } on BackupFormatException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('The backup could not be restored: $e')),
      );
    }
  }

  static String _longDate(DateTime d) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required Future<void> Function() onConfirm,
    bool isDestructive = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(ctx).colorScheme.error,
                    foregroundColor: Theme.of(ctx).colorScheme.onError,
                    backgroundBuilder: AppTheme.plainBackground,
                  )
                : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await onConfirm();
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4, top: 4),
      child: Row(
        children: [
          IconTile(
            icon: icon,
            color: Theme.of(context).colorScheme.primary,
            size: 34,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
