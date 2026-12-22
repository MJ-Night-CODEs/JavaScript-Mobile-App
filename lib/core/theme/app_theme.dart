import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic theme extension so no screen scatters hardcoded status or code surface colors.
@immutable
class LabSemanticColors extends ThemeExtension<LabSemanticColors> {
  const LabSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.codeSurface,
    required this.codeBorder,
    required this.codeText,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color codeSurface;
  final Color codeBorder;
  final Color codeText;

  static const light = LabSemanticColors(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFF166534),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFF451A03),
    warningContainer: Color(0xFFFEF3C7),
    info: Color(0xFF1D4ED8),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFDBEAFE),
    codeSurface: Color(0xFF272822),
    codeBorder: Color(0xFF49483E),
    codeText: Color(0xFFF8F8F2),
  );

  static const dark = LabSemanticColors(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFFDCFCE7),
    successContainer: Color(0xFF14532D),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFFFEF3C7),
    warningContainer: Color(0xFF78350F),
    info: Color(0xFF60A5FA),
    onInfo: Color(0xFF0B1F44),
    infoContainer: Color(0xFF1E3A8A),
    codeSurface: Color(0xFF272822),
    codeBorder: Color(0xFF49483E),
    codeText: Color(0xFFF8F8F2),
  );

  @override
  LabSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? codeSurface,
    Color? codeBorder,
    Color? codeText,
  }) {
    return LabSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      codeSurface: codeSurface ?? this.codeSurface,
      codeBorder: codeBorder ?? this.codeBorder,
      codeText: codeText ?? this.codeText,
    );
  }

  @override
  LabSemanticColors lerp(ThemeExtension<LabSemanticColors>? other, double t) {
    if (other is! LabSemanticColors) return this;
    return LabSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      codeBorder: Color.lerp(codeBorder, other.codeBorder, t)!,
      codeText: Color.lerp(codeText, other.codeText, t)!,
    );
  }
}

/// Syntax colors for the dark code panel, shared by light and dark themes so
/// code always reads like an editor (Monokai-style palette).
@immutable
class CodePalette {
  const CodePalette._();

  static const background = Color(0xFF272822);
  static const gutter = Color(0xFF75715E);
  static const gutterLine = Color(0xFF49483E);
  static const text = Color(0xFFF8F8F2);
  static const keyword = Color(0xFF66D9EF);
  static const string = Color(0xFFE6DB74);
  static const comment = Color(0xFF8F8A73);
  static const number = Color(0xFFAE81FF);
  static const identifier = Color(0xFFA6E22E);
  static const operator = Color(0xFFF92672);
}

/// The redesign's palette: a deep navy header, dark teal and emerald for
/// prominent sections, emerald and mint for main actions, a soft lavender
/// page, and blue and violet for secondary figures. Every hue stays clear of
/// the old pink range (270–352°), which `app_theme_test.dart` checks.
@immutable
class LabColors {
  const LabColors._();

  static const navy = Color(0xFF0A1622);
  static const navyDeep = Color(0xFF060E16);
  static const teal = Color(0xFF0C3A3B);
  static const tealDeep = Color(0xFF082A2E);
  static const emerald = Color(0xFF10B981);
  static const emeraldDeep = Color(0xFF047857);
  static const mint = Color(0xFF6EE7B7);
  static const lime = Color(0xFFBEF264);

  /// Dark green-black text for emerald, mint and lime surfaces.
  static const ink = Color(0xFF052E22);
  static const lavender = Color(0xFFF4F5FB);
  static const lavenderDeep = Color(0xFFE8EAF7);
  static const blue = Color(0xFF3B82F6);
  static const violet = Color(0xFF7C5CFC);
  static const indigo = Color(0xFF2B2468);
  static const indigoDeep = Color(0xFF17143F);
  static const flame = Color(0xFFFF8A3D);

  /// Page backgrounds, top to bottom.
  static const nightPage = Color(0xFF07121A);
  static const nightPageLow = Color(0xFF0A1A22);

  /// Main-action gradient, emerald to lime.
  static const actionGradient = LinearGradient(
    colors: [Color(0xFF2EE59D), Color(0xFFC6F36B)],
  );

  /// Hero and header gradient, dark teal to emerald.
  static const heroGradient = LinearGradient(
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
    colors: [Color(0xFF07161D), Color(0xFF0B3B36), Color(0xFF0B7F57)],
    stops: [0, 0.55, 1],
  );

  /// One colour per curriculum level, for its number tile. All are dark
  /// enough for white numbers.
  static const levels = [
    Color(0xFF047857),
    Color(0xFF0F766E),
    Color(0xFF0E7490),
    Color(0xFF1D4ED8),
    Color(0xFF4338CA),
    Color(0xFF5B45D6),
    Color(0xFF0369A1),
    Color(0xFF15803D),
    Color(0xFF334155),
  ];

  static Color level(int number) => levels[(number - 1) % levels.length];

  /// The level tile's gradient, from its colour to a lighter shade.
  static LinearGradient levelGradient(int number) {
    final c = level(number);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [c, Color.lerp(c, Colors.white, 0.3)!],
    );
  }

  /// Behind the header's navy, a faint turn towards teal.
  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF07111A), Color(0xFF0A1C26), Color(0xFF0B2A2C)],
  );

  /// The streak card, deep indigo.
  static const streakGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1C1848), Color(0xFF33287A), Color(0xFF1B1745)],
  );
}

/// Centralized Material 3 theme: a navy header, a lavender page (deep navy at
/// night), soft rounded cards, emerald and mint main actions, serif reading
/// text and dark code panels. Touch targets stay at least 48dp.
class AppTheme {
  const AppTheme._();

  /// Emerald: headings, selected items and links on light surfaces.
  static const Color brand = Color(0xFF056E50);

  /// For tonal buttons. The button theme gives every FilledButton the
  /// emerald accent, tonal ones too, but the accent marks only the main next
  /// step on a page: tonal buttons keep the quieter container colour.
  static ButtonStyle quietButton(ColorScheme colors) => FilledButton.styleFrom(
    backgroundColor: colors.secondaryContainer,
    foregroundColor: colors.onSecondaryContainer,
    backgroundBuilder: plainBackground,
  );

  /// For a filled button with a colour of its own (a red Stop, a quiet
  /// tonal button): skips the theme's emerald-to-lime fill.
  static Widget plainBackground(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => child!;

  /// Every main filled button wears the same emerald-to-lime fill as the
  /// Dashboard's; disabled ones stay flat and grey.
  static Widget _actionBackground(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    if (states.contains(WidgetState.disabled)) return child!;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LabColors.actionGradient,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: child,
    );
  }

  static const Color brandDark = Color(0xFF065F46);

  /// Emerald: the main button, the logo and progress.
  static const Color accent = LabColors.emerald;

  /// Text on [accent].
  static const Color onAccent = LabColors.ink;

  /// Grey-teal used for numbered circles.
  static const Color badge = Color(0xFF2F5552);

  /// Corner radius of cards across the app.
  static const double cardRadius = 22;

  /// Font family for long-form lesson text (Noto Serif on Android).
  static const String readingFont = 'serif';

  static ThemeData light({bool highContrast = false}) {
    final base = ColorScheme.fromSeed(
      seedColor: LabColors.emerald,
      brightness: Brightness.light,
      contrastLevel: highContrast ? 0.5 : 0.0,
    );
    final scheme = base.copyWith(
      primary: highContrast ? brandDark : brand,
      onPrimary: Colors.white,
      surface: highContrast ? Colors.white : LabColors.lavender,
      onSurface: const Color(0xFF0E1726),
      onSurfaceVariant: const Color(0xFF475266),
      // Card fill.
      surfaceContainerLow: Colors.white,
      surfaceContainerHighest: LabColors.lavenderDeep,
      secondaryContainer: const Color(0xFFD3F5E5),
      onSecondaryContainer: LabColors.ink,
      outlineVariant: const Color(0xFFDDE1EE),
    );
    return _buildTheme(
      scheme,
      LabSemanticColors.light,
      highContrast: highContrast,
    );
  }

  static ThemeData dark({bool highContrast = false}) {
    final base = ColorScheme.fromSeed(
      seedColor: LabColors.emerald,
      brightness: Brightness.dark,
      contrastLevel: highContrast ? 0.5 : 0.0,
    );
    final scheme = base.copyWith(
      primary: highContrast ? const Color(0xFFA7F3D0) : LabColors.mint,
      onPrimary: LabColors.ink,
      surface: LabColors.nightPage,
      onSurface: const Color(0xFFE6EDF3),
      onSurfaceVariant: const Color(0xFFA9B8C6),
      surfaceContainerLow: const Color(0xFF0F1F29),
      surfaceContainerHighest: const Color(0xFF1A2C38),
      secondaryContainer: const Color(0xFF14372E),
      onSecondaryContainer: const Color(0xFFD3F5E5),
      outlineVariant: const Color(0xFF22343F),
    );
    return _buildTheme(
      scheme,
      LabSemanticColors.dark,
      highContrast: highContrast,
    );
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    LabSemanticColors semantics, {
    bool highContrast = false,
  }) {
    const minButtonSize = Size(48, 48);
    final isDark = scheme.brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
    );
    final text = base.textTheme;
    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(999),
    );
    return base.copyWith(
      extensions: [semantics],
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: LabColors.navy,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : scheme.outlineVariant,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: isDark ? scheme.onSurface : const Color(0xFF26324A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          backgroundColor: accent,
          foregroundColor: onAccent,
          // High contrast keeps the solid fill.
          backgroundBuilder: highContrast ? null : _actionBackground,
          shape: pill,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          foregroundColor: scheme.primary,
          shape: pill,
          side: BorderSide(
            color: isDark
                ? scheme.primary.withValues(alpha: 0.6)
                : scheme.primary.withValues(alpha: 0.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minButtonSize, shape: pill),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minButtonSize),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.secondaryContainer,
          selectedForegroundColor: scheme.onSecondaryContainer,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (isDark ? LabColors.ink : Colors.white)
              : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (isDark ? LabColors.mint : brand)
              : null,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: isDark
            ? Colors.white.withValues(alpha: 0.1)
            : LabColors.lavenderDeep,
        borderRadius: BorderRadius.circular(99),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Serif body style for lesson reading text.
  static TextStyle readingStyle(BuildContext context) {
    final theme = Theme.of(context);
    return (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
      fontFamily: readingFont,
      height: 1.55,
      color: theme.colorScheme.onSurface,
    );
  }

  static LabSemanticColors semanticsOf(BuildContext context) {
    return Theme.of(context).extension<LabSemanticColors>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? LabSemanticColors.dark
            : LabSemanticColors.light);
  }
}
