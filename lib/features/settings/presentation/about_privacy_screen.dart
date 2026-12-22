import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_metadata.dart';
import '../../app_actions/data/app_actions.dart';
import '../../monetization/application/ads_controller.dart';
import '../../monetization/application/premium_controller.dart';
import '../../monetization/presentation/go_pro_screen.dart';

/// About & Privacy Policy view matching exact app behavior.
class AboutPrivacyScreen extends ConsumerStatefulWidget {
  const AboutPrivacyScreen({super.key});

  @override
  ConsumerState<AboutPrivacyScreen> createState() => _AboutPrivacyScreenState();
}

class _AboutPrivacyScreenState extends ConsumerState<AboutPrivacyScreen> {
  String _version = '1.0.0';

  @override
  void initState() {
    super.initState();
    ref.read(appActionsProvider).versionLabel().then((label) {
      if (mounted) setState(() => _version = label);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(premiumProvider.select((s) => s.isPremium));
    final privacyOptions = ref.watch(
      adsProvider.select((s) => s.privacyOptionsRequired),
    );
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
                        'Version $_version${isPro ? ' • Pro' : ''}',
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
                Text('Privacy Policy (Summary)', style: textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text(
                  '1. No accounts and no sign-in. Lessons, quizzes, programs and '
                  'the JS Compiler work offline.\n'
                  '2. Progress, settings, quiz scores, streaks, snippets and projects '
                  'are stored only on your device (SQLite and SharedPreferences). '
                  'Android Auto Backup is disabled; uninstalling removes this data.\n'
                  '3. The free version shows ads from Google AdMob on browsing '
                  'screens, never inside lessons or the compiler. Google may use '
                  'your device advertising ID and approximate location for ads, '
                  'subject to the consent you give. In the EEA and UK you are asked '
                  'first and can change your choice under "Ad privacy choices". '
                  'Ads are limited to content rated for teens and older.\n'
                  '4. "Remove ads" is a one-time purchase handled by Google Play. '
                  'The app never sees your payment details; it only remembers on '
                  'this device that you are Pro, and restores it from Google Play.\n'
                  '5. Your JavaScript runs inside a restricted Android WebView '
                  'served from 127.0.0.1 on your phone. External network requests '
                  'from your code are blocked by default.\n'
                  '6. "Send feedback" opens your own email app with your '
                  'message, addressed to the developer; nothing is sent until '
                  'you press Send there. '
                  'It includes the app and Android version only if you leave '
                  'that option on.\n'
                  '7. The INTERNET permission is used for that local server, ads, '
                  'Google Play purchases, ratings and updates.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  isPro ? Icons.workspace_premium : Icons.block,
                  color: Colors.amber.shade800,
                ),
                title: Text(isPro ? 'JS Lab Pro' : 'Remove ads'),
                subtitle: Text(
                  isPro
                      ? 'Thank you for supporting the app.'
                      : 'Support development and learn without ads.',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const GoProScreen()),
                ),
              ),
              if (privacyOptions && !isPro) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Ad privacy choices'),
                  subtitle: const Text('Review or change your ad consent'),
                  onTap: () =>
                      ref.read(adsProvider.notifier).showPrivacyOptions(),
                ),
              ],
            ],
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
              applicationVersion: _version,
            ),
            child: const Text('Third-party notices'),
          ),
        ),
      ],
    );
  }
}
