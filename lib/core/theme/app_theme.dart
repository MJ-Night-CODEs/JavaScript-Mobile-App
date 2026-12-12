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
    codeSurface: Color(0xFFF3F6FC),
    codeBorder: Color(0xFFD0D9E8),
    codeText: Color(0xFF162033),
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
    codeSurface: Color(0xFF111827),
    codeBorder: Color(0xFF2B3548),
    codeText: Color(0xFFE5EDF9),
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

/// Centralized Material 3 theme builder enforcing accessible touch targets,
/// high-contrast color schemes, and consistent typography.
class AppTheme {
  const AppTheme._();

  static const Color _brandSeed = Color(0xFF1D4ED8);

  static ThemeData light({bool highContrast = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _brandSeed,
      brightness: Brightness.light,
      contrastLevel: highContrast ? 0.5 : 0.0,
    );
    return _buildTheme(scheme, LabSemanticColors.light);
  }

  static ThemeData dark({bool highContrast = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF60A5FA),
      brightness: Brightness.dark,
      contrastLevel: highContrast ? 0.5 : 0.0,
    );
    return _buildTheme(scheme, LabSemanticColors.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    LabSemanticColors semantics,
  ) {
    const minButtonSize = Size(48, 48);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: [semantics],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: minButtonSize),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: minButtonSize),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minButtonSize),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minButtonSize),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static LabSemanticColors semanticsOf(BuildContext context) {
    return Theme.of(context).extension<LabSemanticColors>() ??
        (Theme.of(context).brightness == Brightness.dark
            ? LabSemanticColors.dark
            : LabSemanticColors.light);
  }
}
