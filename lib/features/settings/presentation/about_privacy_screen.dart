import 'package:material_ui/material_ui.dart';

import '../../../core/app_metadata.dart';

/// Offline About & Privacy Policy view matching exact app behavior.
class AboutPrivacyScreen extends StatelessWidget {
  const AboutPrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.code,
                    size: 28,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'JS First Principles & DOM Lab',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Version 1.0.0+1 • Offline-First Learning Lab',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Developer'),
            subtitle: const Text(AppMetadata.developerName),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Learning Mission', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text(
                  'Teach JavaScript and the browser DOM from first principles—execution '
                  'contexts, memory references, closures, prototypes, the event loop, '
                  'HTML/CSS/DOM trees, and event propagation—through prediction before '
                  'running and safe interactive experimentation.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offline Privacy Policy (Local Summary)',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  '1. No accounts, no tracking, no analytics, and no advertising SDKs.\n'
                  '2. All lessons, progress, settings, snippets, and projects are stored '
                  'locally on your device using SQLite and SharedPreferences.\n'
                  '3. Android Auto Backup is disabled so your workspace is not silently '
                  'uploaded to cloud backup services. Uninstalling the app removes local data.\n'
                  '4. Learner JavaScript executes inside a restricted Android WebView '
                  'sandbox where external network requests are blocked by default.\n'
                  '5. The INTERNET permission is declared for the local 127.0.0.1 loopback '
                  'ES-module server and optional online exercises only when you choose them.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // The packages the app is built with (BSD, MIT and Apache licensed)
        // require their notices to ship with the app, so they stay reachable,
        // but as a quiet footer link rather than a feature card.
        Center(
          child: TextButton(
            style: TextButton.styleFrom(
              foregroundColor: colors.onSurfaceVariant,
              textStyle: textTheme.bodySmall,
            ),
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'JS First Principles & DOM Lab',
              applicationVersion: '1.0.0+1',
            ),
            child: const Text('Third-party notices'),
          ),
        ),
      ],
    );
  }
}
