import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_actions.dart';

/// UI flows for the drawer's store actions.
abstract final class AppActionHandlers {
  static void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  static Future<void> rate(BuildContext context, WidgetRef ref) async {
    final opened = await ref.read(appActionsProvider).openStoreListing();
    if (!opened && context.mounted) {
      _snack(context, 'Could not open Google Play on this device.');
    }
  }

  static Future<void> moreApps(BuildContext context, WidgetRef ref) async {
    final opened = await ref.read(appActionsProvider).openMoreApps();
    if (!opened && context.mounted) {
      _snack(context, 'Could not open Google Play on this device.');
    }
  }

  static Future<void> share(WidgetRef ref) =>
      ref.read(appActionsProvider).shareApp();

  static Future<void> checkForUpdates(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final actions = ref.read(appActionsProvider);
    _snack(context, 'Checking Google Play for updates…');
    final result = await actions.checkForUpdate();
    final version = await actions.versionLabel();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    switch (result) {
      case UpdateCheckResult.upToDate:
        _snack(context, 'You have the latest version ($version).');
      case UpdateCheckResult.updating:
        _snack(context, 'Google Play is updating the app.');
      case UpdateCheckResult.notFromPlay:
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Check for updates'),
            content: Text(
              'You are on version $version. This copy was not installed from '
              'Google Play, so it cannot update itself. Open the Play Store '
              'page to get the latest version.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  actions.openStoreListing();
                },
                child: const Text('Open Play Store'),
              ),
            ],
          ),
        );
    }
  }
}
