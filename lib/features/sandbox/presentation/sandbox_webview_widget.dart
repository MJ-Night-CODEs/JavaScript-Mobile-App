import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/sandbox_watchdog_controller.dart';

/// Renders the isolated, disposable Android WebView sandbox.
///
/// Rebuilding with a new [SandboxState.sandboxGeneration] automatically disposes
/// the previous native `WebView` instance and mounts a clean replacement.
class SandboxWebViewWidget extends ConsumerWidget {
  const SandboxWebViewWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final generation = ref.watch(
      sandboxWatchdogProvider.select((s) => s.sandboxGeneration),
    );
    final allowExternal = ref.watch(
      sandboxWatchdogProvider.select((s) => s.allowExternalNetwork),
    );

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return Container(
        key: ValueKey('simulated_sandbox_$generation'),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Android WebView Sandbox (generation #$generation)\n'
          'Run on an Android device or emulator to render live DOM output.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return PlatformViewLink(
      key: ValueKey('android_sandbox_$generation'),
      viewType: 'com.jslab.firstprinciples/sandbox_webview',
      surfaceFactory: (context, controller) {
        return AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        );
      },
      onCreatePlatformView: (params) {
        final controller = PlatformViewsService.initSurfaceAndroidView(
          id: params.id,
          viewType: 'com.jslab.firstprinciples/sandbox_webview',
          layoutDirection: TextDirection.ltr,
          creationParams: <String, Object?>{
            'allowedOriginPrefix': '',
            'allowExternalNetwork': allowExternal,
          },
          creationParamsCodec: const StandardMessageCodec(),
          onFocus: () => params.onFocusChanged(true),
        );
        controller
          ..addOnPlatformViewCreatedListener((id) {
            params.onPlatformViewCreated(id);
            ref
                .read(sandboxWatchdogProvider.notifier)
                .onPlatformViewCreated(id);
          })
          ..create();
        return controller;
      },
    );
  }
}
