import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/navigation/presentation/app_shell_screen.dart';
import 'features/settings/application/settings_controller.dart';

/// Root Material 3 application widget wired to persisted ThemeMode and text scaling.
class JsFirstPrinciplesApp extends StatelessWidget {
  const JsFirstPrinciplesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: _ThemedAppHost());
  }
}

class _ThemedAppHost extends ConsumerWidget {
  const _ThemedAppHost();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      settingsControllerProvider.select((s) => s.settings),
    );
    final highContrast = MediaQuery.highContrastOf(context);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final effectiveDark =
        settings.themeMode == ThemeMode.dark ||
        (settings.themeMode == ThemeMode.system &&
            platformBrightness == Brightness.dark);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: effectiveDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: MaterialApp(
        title: 'JS First Principles & DOM Lab',
        debugShowCheckedModeBanner: false,
        themeMode: settings.themeMode,
        theme: AppTheme.light(highContrast: highContrast),
        darkTheme: AppTheme.dark(highContrast: highContrast),
        // Night mode glides instead of snapping.
        themeAnimationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 450),
        themeAnimationCurve: Curves.easeInOutCubic,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final combinedScale =
              media.textScaler.scale(1.0) * settings.textScale;
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(combinedScale.clamp(0.8, 2.0)),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const AppShellScreen(),
      ),
    );
  }
}
