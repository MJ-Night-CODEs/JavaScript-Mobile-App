import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/lifecycle/autosave_coordinator.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/application/sandbox_watchdog_controller.dart';
import 'package:js_first_principles_dom_lab/features/settings/application/settings_controller.dart';
import 'package:js_first_principles_dom_lab/features/settings/data/settings_repository.dart';
import 'package:js_first_principles_dom_lab/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('SettingsController & AutosaveCoordinator', () {
    test(
      'persists changes, cycles ThemeMode, and syncs sandbox watchdog settings',
      () async {
        final repo = InMemorySettingsRepository(
          const AppSettings(
            themeMode: ThemeMode.system,
            onboardingCompleted: true,
          ),
        );
        final container = ProviderContainer(
          overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        final ctrl = container.read(settingsControllerProvider.notifier);
        await ctrl.initialize();

        await ctrl.cycleThemeMode();
        expect(
          container.read(settingsControllerProvider).settings.themeMode,
          ThemeMode.light,
        );
        expect((await repo.load()).themeMode, ThemeMode.light);

        await ctrl.update(
          (s) => s.copyWith(
            sandboxTimeoutMs: 7000,
            consoleLimit: 350,
            loopGuardMode: LoopGuardMode.alwaysOn,
          ),
        );

        final sandbox = container.read(sandboxWatchdogProvider);
        expect(sandbox.timeoutMs, 7000);
        expect(sandbox.maxConsoleMessages, 350);
        expect(sandbox.loopGuardOverride, isTrue);

        await ctrl.resetPreferences(keepOnboardingCompleted: true);
        final reset = container.read(settingsControllerProvider).settings;
        expect(reset.themeMode, ThemeMode.system);
        expect(reset.sandboxTimeoutMs, 3000);
        expect(reset.onboardingCompleted, isTrue);
      },
    );

    test(
      'AutosaveCoordinator flushes all registered callbacks cleanly',
      () async {
        final coordinator = AutosaveCoordinator();
        var flushed = 0;
        coordinator.register('workspace', () async => flushed++);
        coordinator.register('settings', () async => flushed++);
        await coordinator.flushAll();
        expect(flushed, 2);
      },
    );
  });
}
