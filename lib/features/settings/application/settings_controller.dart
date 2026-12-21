import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/lifecycle/autosave_coordinator.dart';
import '../../sandbox/application/sandbox_watchdog_controller.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

@immutable
class SettingsState {
  const SettingsState({
    this.settings = const AppSettings(),
    this.loaded = false,
  });

  final AppSettings settings;
  final bool loaded;

  SettingsState copyWith({AppSettings? settings, bool? loaded}) {
    return SettingsState(
      settings: settings ?? this.settings,
      loaded: loaded ?? this.loaded,
    );
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);

/// Manages persisted user settings, theme switching, onboarding flag, and
/// synchronization with the sandbox watchdog.
class SettingsController extends Notifier<SettingsState> {
  late SettingsRepository _repo;
  late AutosaveCoordinator _autosave;

  @override
  SettingsState build() {
    _repo = ref.read(settingsRepositoryProvider);
    _autosave = ref.read(autosaveCoordinatorProvider);
    _autosave.register('settings', () => _repo.save(state.settings));
    ref.onDispose(() {
      _autosave.unregister('settings');
    });
    return const SettingsState();
  }

  Future<void> initialize() async {
    if (state.loaded) return;
    final loaded = await _repo.load();
    state = SettingsState(settings: loaded, loaded: true);
    _applySandboxSettings(loaded);
  }

  /// Reads the saved settings again, after a restore replaced them.
  Future<void> reload() async {
    final loaded = await _repo.load();
    state = SettingsState(settings: loaded, loaded: true);
    _applySandboxSettings(loaded);
  }

  Future<void> update(
    AppSettings Function(AppSettings current) transform,
  ) async {
    final next = transform(state.settings);
    state = state.copyWith(settings: next, loaded: true);
    _applySandboxSettings(next);
    await _repo.save(next);
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      update((s) => s.copyWith(themeMode: mode));

  Future<void> cycleThemeMode() {
    final next = switch (state.settings.themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    return setThemeMode(next);
  }

  Future<void> markOnboardingCompleted(bool completed) =>
      update((s) => s.copyWith(onboardingCompleted: completed));

  Future<void> resetPreferences({bool keepOnboardingCompleted = true}) async {
    final currentOnboarding = state.settings.onboardingCompleted;
    await _repo.clear();
    final reset = AppSettings(
      onboardingCompleted: keepOnboardingCompleted ? currentOnboarding : false,
    );
    state = SettingsState(settings: reset, loaded: true);
    _applySandboxSettings(reset);
    await _repo.save(reset);
  }

  void _applySandboxSettings(AppSettings settings) {
    final sandbox = ref.read(sandboxWatchdogProvider.notifier);
    sandbox.setTimeoutMs(settings.sandboxTimeoutMs);
    sandbox.setMaxConsoleMessages(settings.consoleLimit);
    final bool? override = switch (settings.loopGuardMode) {
      LoopGuardMode.auto => null,
      LoopGuardMode.alwaysOn => true,
      LoopGuardMode.offWhenSupported => false,
    };
    sandbox.setLoopGuardOverride(override);
  }
}
