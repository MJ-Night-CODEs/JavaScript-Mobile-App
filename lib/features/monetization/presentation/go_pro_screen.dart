import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';

import '../application/premium_controller.dart';

/// Explains and sells the one-time "Remove ads" purchase.
class GoProScreen extends ConsumerWidget {
  const GoProScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premium = ref.watch(premiumProvider);
    final controller = ref.read(premiumProvider.notifier);
    final theme = Theme.of(context);
    final brand = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: labHeaderBackground,
        title: const Text('Remove ads'),
      ),
      body: AmbientBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: brand,
                child: Icon(
                  premium.isPremium ? Icons.verified : Icons.workspace_premium,
                  size: 44,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              premium.isPremium ? 'You are Pro. Thank you!' : 'JS Lab Pro',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              premium.isPremium
                  ? 'Ads are removed on this Google account for good, including '
                        'after reinstalling or on a new phone.'
                  : 'One payment, no subscription. Every lesson, quiz, program '
                        'and the compiler stay free for everyone; Pro removes the '
                        'ads and funds new content.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            const _Benefit(
              icon: Icons.block,
              title: 'No ads anywhere',
              text: 'No banners and no full-screen ads after quizzes.',
            ),
            const _Benefit(
              icon: Icons.all_inclusive,
              title: 'Pay once, keep it',
              text: 'Tied to your Google account and restored automatically.',
            ),
            const _Benefit(
              icon: Icons.volunteer_activism_outlined,
              title: 'Support the developer',
              text: 'Pays for more lessons, quiz questions and programs.',
            ),
            const SizedBox(height: 24),
            if (!premium.isPremium)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: premium.busy ? null : controller.buy,
                icon: premium.busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.shopping_bag_outlined),
                label: Text(
                  premium.price == null
                      ? 'Remove ads'
                      : 'Remove ads for ${premium.price}',
                ),
              ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: controller.restore,
              child: const Text('Restore purchase'),
            ),
            if (premium.message != null) ...[
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(premium.message!, textAlign: TextAlign.center),
                ),
              ),
            ],
            if (!premium.storeAvailable && !premium.isPremium) ...[
              const SizedBox(height: 8),
              Text(
                'Purchases go through Google Play and need an internet '
                'connection. They are available when the app is installed from '
                'Google Play.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(text),
    );
  }
}
