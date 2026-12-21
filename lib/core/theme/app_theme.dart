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

/// Centralized Material 3 theme: emerald app bars and headings, a
/// tangerine accent, outlined tinted list cards, serif reading text and dark
/// code panels.
/// Touch targets stay at least 48dp.
class AppTheme {
  const AppTheme._();

  /// Emerald: app bars, banners, headings and selected items.
  static const Color brand = Color(0xFF0F5C45);

  /// For tonal buttons. The button theme gives every FilledButton the
  /// tangerine accent, tonal ones too, but the accent marks only the main
  /// next step on a page: tonal buttons keep the quieter container colour.
  static ButtonStyle quietButton(ColorScheme colors) => FilledButton.styleFrom(
    backgroundColor: colors.secondaryContainer,
    foregroundColor: colors.onSecondaryContainer,
  );

  static const Color brandDark = Color(0xFF0A4534);

  /// Tangerine: kept for the main button, the logo and progress, so the next
  /// step always stands out against the emerald.
  static const Color accent = Color(0xFFF28C28);

  /// Text on [accent]. White would only reach 2.4:1 there.
  static const Color onAccent = Color(0xFF06281D);

  /// Grey-green used for numbered circles.
  static const Color badge = Color(0xFF3A5A4E);

  /// Font family for long-form lesson text (Noto Serif on Android).
  static const String readingFont = 'serif';

  static ThemeData light({bool highContrast = false}) {
    final base = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: Brightness.light,
      contrastLevel: highContrast ? 0.5 : 0.0,
    );
    final scheme = base.copyWith(
      primary: highContrast ? brandDark : brand,
      onPrimary: Colors.white,
      surface: Colors.white,
      // Pale green fill used by list cards.
      surfaceContainerLow: const Color(0xFFEDF5F1),
      secondaryContainer: const Color(0xFFCDE5DA),
      onSecondaryContainer: const Color(0xFF06281D),
    );
    return _buildTheme(scheme, LabSemanticColors.light, appBar: brand);
  }

  static ThemeData dark({bool highContrast = false}) {
    final base = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: Brightness.dark,
      contrastLevel: highContrast ? 0.5 : 0.0,
    );
    final scheme = base.copyWith(
      primary: highContrast ? const Color(0xFFA9EBCB) : const Color(0xFF7FD1AE),
      onPrimary: const Color(0xFF06281D),
      surface: const Color(0xFF0F1613),
      surfaceContainerLow: const Color(0xFF172620),
    );
    return _buildTheme(
      scheme,
      LabSemanticColors.dark,
      appBar: const Color(0xFF0C4A38),
    );
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    LabSemanticColors semantics, {
    required Color appBar,
  }) {
    const minButtonSize = Size(48, 48);
    final isDark = scheme.brightness == Brightness.dark;
    final cardBorder = isDark
        ? scheme.primary.withValues(alpha: 0.55)
        : scheme.primary;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
    );
    return base.copyWith(
      extensions: [semantics],
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        scrolledUnderElevation: 4,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: brandDark,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: cardBorder, width: 1.4),
        ),
        margin: EdgeInsets.zero,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: isDark ? scheme.onSurface : Colors.black87,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          backgroundColor: accent,
          foregroundColor: onAccent,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          foregroundColor: scheme.primary,
          side: BorderSide(color: cardBorder),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minButtonSize),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minButtonSize),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: accent),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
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
