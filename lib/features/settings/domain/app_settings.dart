import 'package:material_ui/material_ui.dart';

enum EditorThemePreference {
  matchApp,
  light,
  dark;

  String get label => switch (this) {
    EditorThemePreference.matchApp => 'Match App Theme',
    EditorThemePreference.light => 'Light',
    EditorThemePreference.dark => 'Dark',
  };
}

enum LearningDifficultyFilter {
  all,
  beginner,
  intermediate,
  advanced;

  String get label => switch (this) {
    LearningDifficultyFilter.all => 'All Levels',
    LearningDifficultyFilter.beginner => 'Beginner',
    LearningDifficultyFilter.intermediate => 'Intermediate',
    LearningDifficultyFilter.advanced => 'Advanced',
  };
}

enum DefaultEditorTab {
  html,
  css,
  js;

  String get label => switch (this) {
    DefaultEditorTab.html => 'HTML',
    DefaultEditorTab.css => 'CSS',
    DefaultEditorTab.js => 'JavaScript',
  };
}

enum LoopGuardMode {
  auto,
  alwaysOn,
  offWhenSupported;

  String get label => switch (this) {
    LoopGuardMode.auto => 'Auto (Mandatory on Android < 10)',
    LoopGuardMode.alwaysOn => 'Always On',
    LoopGuardMode.offWhenSupported => 'Off on Android 10+ (OS Kill Only)',
  };
}

/// Persisted user preferences (stored in SharedPreferences).
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.editorTheme = EditorThemePreference.matchApp,
    this.codeFontSize = 14.0,
    this.textScale = 1.0,
    this.difficulty = LearningDifficultyFilter.all,
    this.autoShowHints = false,
    this.dailyChallengeEnabled = true,
    this.onboardingCompleted = false,
    this.syntaxHighlighting = true,
    this.autoIndent = true,
    this.lineNumbers = true,
    this.wordWrap = false,
    this.autoSave = true,
    this.defaultEditorTab = DefaultEditorTab.js,
    this.sandboxTimeoutMs = 3000,
    this.consoleLimit = 200,
    this.autoClearConsole = true,
    this.loopGuardMode = LoopGuardMode.auto,
  });

  final ThemeMode themeMode;
  final EditorThemePreference editorTheme;
  final double codeFontSize;
  final double textScale;
  final LearningDifficultyFilter difficulty;
  final bool autoShowHints;
  final bool dailyChallengeEnabled;
  final bool onboardingCompleted;
  final bool syntaxHighlighting;
  final bool autoIndent;
  final bool lineNumbers;
  final bool wordWrap;
  final bool autoSave;
  final DefaultEditorTab defaultEditorTab;
  final int sandboxTimeoutMs;
  final int consoleLimit;
  final bool autoClearConsole;
  final LoopGuardMode loopGuardMode;

  AppSettings copyWith({
    ThemeMode? themeMode,
    EditorThemePreference? editorTheme,
    double? codeFontSize,
    double? textScale,
    LearningDifficultyFilter? difficulty,
    bool? autoShowHints,
    bool? dailyChallengeEnabled,
    bool? onboardingCompleted,
    bool? syntaxHighlighting,
    bool? autoIndent,
    bool? lineNumbers,
    bool? wordWrap,
    bool? autoSave,
    DefaultEditorTab? defaultEditorTab,
    int? sandboxTimeoutMs,
    int? consoleLimit,
    bool? autoClearConsole,
    LoopGuardMode? loopGuardMode,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      editorTheme: editorTheme ?? this.editorTheme,
      codeFontSize: codeFontSize ?? this.codeFontSize,
      textScale: textScale ?? this.textScale,
      difficulty: difficulty ?? this.difficulty,
      autoShowHints: autoShowHints ?? this.autoShowHints,
      dailyChallengeEnabled:
          dailyChallengeEnabled ?? this.dailyChallengeEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      syntaxHighlighting: syntaxHighlighting ?? this.syntaxHighlighting,
      autoIndent: autoIndent ?? this.autoIndent,
      lineNumbers: lineNumbers ?? this.lineNumbers,
      wordWrap: wordWrap ?? this.wordWrap,
      autoSave: autoSave ?? this.autoSave,
      defaultEditorTab: defaultEditorTab ?? this.defaultEditorTab,
      sandboxTimeoutMs: sandboxTimeoutMs ?? this.sandboxTimeoutMs,
      consoleLimit: consoleLimit ?? this.consoleLimit,
      autoClearConsole: autoClearConsole ?? this.autoClearConsole,
      loopGuardMode: loopGuardMode ?? this.loopGuardMode,
    );
  }
}
