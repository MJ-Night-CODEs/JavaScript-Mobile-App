import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_settings.dart';

/// Persistence contract for lightweight user preferences.
abstract interface class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
  Future<void> clear();
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SharedPreferencesSettingsRepository();
});

class SharedPreferencesSettingsRepository implements SettingsRepository {
  static const _kThemeMode = 'settings.themeMode';
  static const _kEditorTheme = 'settings.editorTheme';
  static const _kCodeFontSize = 'settings.codeFontSize';
  static const _kTextScale = 'settings.textScale';
  static const _kDifficulty = 'settings.difficulty';
  static const _kAutoShowHints = 'settings.autoShowHints';
  static const _kDailyChallenge = 'settings.dailyChallengeEnabled';
  static const _kOnboardingCompleted = 'settings.onboardingCompleted';
  static const _kSyntaxHighlighting = 'settings.syntaxHighlighting';
  static const _kAutoIndent = 'settings.autoIndent';
  static const _kLineNumbers = 'settings.lineNumbers';
  static const _kWordWrap = 'settings.wordWrap';
  static const _kAutoSave = 'settings.autoSave';
  static const _kDefaultEditorTab = 'settings.defaultEditorTab';
  static const _kSandboxTimeoutMs = 'settings.sandboxTimeoutMs';
  static const _kConsoleLimit = 'settings.consoleLimit';
  static const _kAutoClearConsole = 'settings.autoClearConsole';
  static const _kLoopGuardMode = 'settings.loopGuardMode';

  @override
  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      themeMode: _enumByName(
        ThemeMode.values,
        prefs.getString(_kThemeMode),
        ThemeMode.system,
      ),
      editorTheme: _enumByName(
        EditorThemePreference.values,
        prefs.getString(_kEditorTheme),
        EditorThemePreference.matchApp,
      ),
      codeFontSize: (prefs.getDouble(_kCodeFontSize) ?? 14.0).clamp(12.0, 22.0),
      textScale: (prefs.getDouble(_kTextScale) ?? 1.0).clamp(0.85, 1.4),
      difficulty: _enumByName(
        LearningDifficultyFilter.values,
        prefs.getString(_kDifficulty),
        LearningDifficultyFilter.all,
      ),
      autoShowHints: prefs.getBool(_kAutoShowHints) ?? false,
      dailyChallengeEnabled: prefs.getBool(_kDailyChallenge) ?? true,
      onboardingCompleted: prefs.getBool(_kOnboardingCompleted) ?? false,
      syntaxHighlighting: prefs.getBool(_kSyntaxHighlighting) ?? true,
      autoIndent: prefs.getBool(_kAutoIndent) ?? true,
      lineNumbers: prefs.getBool(_kLineNumbers) ?? true,
      wordWrap: prefs.getBool(_kWordWrap) ?? false,
      autoSave: prefs.getBool(_kAutoSave) ?? true,
      defaultEditorTab: _enumByName(
        DefaultEditorTab.values,
        prefs.getString(_kDefaultEditorTab),
        DefaultEditorTab.js,
      ),
      sandboxTimeoutMs: (prefs.getInt(_kSandboxTimeoutMs) ?? 3000).clamp(
        1000,
        15000,
      ),
      consoleLimit: (prefs.getInt(_kConsoleLimit) ?? 200).clamp(50, 500),
      autoClearConsole: prefs.getBool(_kAutoClearConsole) ?? true,
      loopGuardMode: _enumByName(
        LoopGuardMode.values,
        prefs.getString(_kLoopGuardMode),
        LoopGuardMode.auto,
      ),
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_kThemeMode, settings.themeMode.name),
      prefs.setString(_kEditorTheme, settings.editorTheme.name),
      prefs.setDouble(_kCodeFontSize, settings.codeFontSize),
      prefs.setDouble(_kTextScale, settings.textScale),
      prefs.setString(_kDifficulty, settings.difficulty.name),
      prefs.setBool(_kAutoShowHints, settings.autoShowHints),
      prefs.setBool(_kDailyChallenge, settings.dailyChallengeEnabled),
      prefs.setBool(_kOnboardingCompleted, settings.onboardingCompleted),
      prefs.setBool(_kSyntaxHighlighting, settings.syntaxHighlighting),
      prefs.setBool(_kAutoIndent, settings.autoIndent),
      prefs.setBool(_kLineNumbers, settings.lineNumbers),
      prefs.setBool(_kWordWrap, settings.wordWrap),
      prefs.setBool(_kAutoSave, settings.autoSave),
      prefs.setString(_kDefaultEditorTab, settings.defaultEditorTab.name),
      prefs.setInt(_kSandboxTimeoutMs, settings.sandboxTimeoutMs),
      prefs.setInt(_kConsoleLimit, settings.consoleLimit),
      prefs.setBool(_kAutoClearConsole, settings.autoClearConsole),
      prefs.setString(_kLoopGuardMode, settings.loopGuardMode.name),
    ]);
  }

  @override
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    if (name == null) return fallback;
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}

/// Deterministic in-memory [SettingsRepository] for unit and widget tests.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([AppSettings initial = const AppSettings()])
    : _current = initial;

  AppSettings _current;

  @override
  Future<AppSettings> load() async => _current;

  @override
  Future<void> save(AppSettings settings) async {
    _current = settings;
  }

  @override
  Future<void> clear() async {
    _current = const AppSettings();
  }
}
