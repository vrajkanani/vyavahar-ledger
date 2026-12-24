import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Semantic status colors (positive/received and warning/given) beyond M3's
/// default [ColorScheme], with high-contrast dark and light variants.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.positive,
    required this.onPositive,
    required this.positiveContainer,
    required this.onPositiveContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color positive;
  final Color onPositive;
  final Color positiveContainer;
  final Color onPositiveContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  static const AppSemanticColors light = AppSemanticColors(
    positive: AppTokens.positiveLight,
    onPositive: AppTokens.onPositiveLight,
    positiveContainer: AppTokens.positiveContainerLight,
    onPositiveContainer: AppTokens.onPositiveContainerLight,
    warning: AppTokens.warningLight,
    onWarning: AppTokens.onWarningLight,
    warningContainer: AppTokens.warningContainerLight,
    onWarningContainer: AppTokens.onWarningContainerLight,
  );

  static const AppSemanticColors dark = AppSemanticColors(
    positive: AppTokens.positiveDark,
    onPositive: AppTokens.onPositiveDark,
    positiveContainer: AppTokens.positiveContainerDark,
    onPositiveContainer: AppTokens.onPositiveContainerDark,
    warning: AppTokens.warningDark,
    onWarning: AppTokens.onWarningDark,
    warningContainer: AppTokens.warningContainerDark,
    onWarningContainer: AppTokens.onWarningContainerDark,
  );

  static AppSemanticColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppSemanticColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  AppSemanticColors copyWith({
    Color? positive,
    Color? onPositive,
    Color? positiveContainer,
    Color? onPositiveContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return AppSemanticColors(
      positive: positive ?? this.positive,
      onPositive: onPositive ?? this.onPositive,
      positiveContainer: positiveContainer ?? this.positiveContainer,
      onPositiveContainer: onPositiveContainer ?? this.onPositiveContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      positive: Color.lerp(positive, other.positive, t)!,
      onPositive: Color.lerp(onPositive, other.onPositive, t)!,
      positiveContainer:
          Color.lerp(positiveContainer, other.positiveContainer, t)!,
      onPositiveContainer:
          Color.lerp(onPositiveContainer, other.onPositiveContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}

/// Material 3 high-contrast dark (default) and light themes built from
/// [AppTokens].
abstract final class AppTheme {
  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppTokens.brandPrimary,
    onPrimary: AppTokens.pureWhite,
    primaryContainer: AppTokens.lightPrimaryContainer,
    onPrimaryContainer: AppTokens.lightPrimaryText,
    secondary: AppTokens.lightSecondary,
    onSecondary: AppTokens.pureWhite,
    secondaryContainer: AppTokens.lightSecondaryContainer,
    onSecondaryContainer: AppTokens.lightSecondaryText,
    tertiary: AppTokens.lightTertiary,
    onTertiary: AppTokens.pureWhite,
    tertiaryContainer: AppTokens.lightTertiaryContainer,
    onTertiaryContainer: AppTokens.lightOnTertiaryContainer,
    error: AppTokens.lightError,
    onError: AppTokens.pureWhite,
    errorContainer: AppTokens.lightErrorContainer,
    onErrorContainer: AppTokens.lightOnErrorContainer,
    surface: AppTokens.lightBackground,
    onSurface: AppTokens.lightTextPrimary,
    onSurfaceVariant: AppTokens.lightTextSecondary,
    surfaceContainerLowest: AppTokens.lightCard,
    surfaceContainerLow: AppTokens.lightSurfaceLow,
    surfaceContainer: AppTokens.lightSurfaceContainer,
    surfaceContainerHigh: AppTokens.lightSurfaceHigh,
    surfaceContainerHighest: AppTokens.lightSurfaceHighest,
    outline: AppTokens.lightCardBorder,
    outlineVariant: AppTokens.lightOutlineVariant,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppTokens.brandPrimary,
    onPrimary: AppTokens.pureWhite,
    primaryContainer: AppTokens.darkPrimaryContainer,
    onPrimaryContainer: AppTokens.darkOnPrimaryContainer,
    secondary: AppTokens.brandSecondary,
    onSecondary: AppTokens.darkBackground,
    secondaryContainer: AppTokens.darkSecondaryContainer,
    onSecondaryContainer: AppTokens.pureWhite,
    tertiary: AppTokens.warningDark,
    onTertiary: AppTokens.onWarningDark,
    tertiaryContainer: AppTokens.warningContainerDark,
    onTertiaryContainer: AppTokens.onWarningContainerDark,
    error: AppTokens.darkError,
    onError: AppTokens.darkOnError,
    errorContainer: AppTokens.darkErrorContainer,
    onErrorContainer: AppTokens.darkOnErrorContainer,
    surface: AppTokens.darkBackground,
    onSurface: AppTokens.darkTextPrimary,
    onSurfaceVariant: AppTokens.darkTextSecondary,
    surfaceContainerLowest: AppTokens.darkCard,
    surfaceContainerLow: AppTokens.darkSurfaceLow,
    surfaceContainer: AppTokens.darkCard,
    surfaceContainerHigh: AppTokens.darkSurfaceHigh,
    surfaceContainerHighest: AppTokens.darkSecondaryContainer,
    outline: AppTokens.darkCardBorder,
    outlineVariant: AppTokens.darkOutlineVariant,
  );

  static const EdgeInsets _buttonPadding = EdgeInsets.symmetric(
    horizontal: AppTokens.space24,
    vertical: AppTokens.space12 + 2,
  );
  static const Size _minButtonSize = Size(64, 56);

  static ThemeData light() => _buildTheme(_lightScheme);

  static ThemeData dark() => _buildTheme(_darkScheme);

  static ThemeData _buildTheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkRipple.splashFactory,
      fontFamily: AppTokens.fontFamily,
      fontFamilyFallback: AppTokens.fontFamilyFallback,
      extensions: [
        isDark ? AppSemanticColors.dark : AppSemanticColors.light,
      ],
    );

    TextStyle? withFont(
      TextStyle? style, {
      required double fontSize,
      FontWeight? fontWeight,
      double? height,
      double? letterSpacing,
      Color? color,
    }) {
      return style?.copyWith(
        fontFamily: AppTokens.fontFamily,
        fontFamilyFallback: AppTokens.fontFamilyFallback,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
      );
    }

    final textTheme = base.textTheme.copyWith(
      displayLarge: withFont(
        base.textTheme.displayLarge,
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: scheme.onSurface,
      ),
      displaySmall: withFont(
        base.textTheme.displaySmall,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.25,
        color: scheme.onSurface,
      ),
      headlineMedium: withFont(
        base.textTheme.headlineMedium,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: scheme.onSurface,
      ),
      headlineSmall: withFont(
        base.textTheme.headlineSmall,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: scheme.onSurface,
      ),
      titleLarge: withFont(
        base.textTheme.titleLarge,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: scheme.onSurface,
      ),
      titleMedium: withFont(
        base.textTheme.titleMedium,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: scheme.onSurface,
      ),
      bodyLarge: withFont(
        base.textTheme.bodyLarge,
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: scheme.onSurface,
      ),
      bodyMedium: withFont(
        base.textTheme.bodyMedium,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: scheme.onSurfaceVariant,
      ),
      bodySmall: withFont(
        base.textTheme.bodySmall,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: withFont(
        base.textTheme.labelLarge,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.1,
      ),
      labelMedium: withFont(
        base.textTheme.labelMedium,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.1,
        color: scheme.onSurfaceVariant,
      ),
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
    );
    final pressedElevation = WidgetStateProperty.resolveWith<double>(
      (states) => states.contains(WidgetState.pressed) ? 6.0 : 0.0,
    );
    final buttonShadow = WidgetStatePropertyAll<Color>(
      scheme.primary.withValues(alpha: isDark ? 0.45 : 0.30),
    );

    return base.copyWith(
      textTheme: textTheme,
      dividerTheme: DividerThemeData(
        color: isDark ? AppTokens.darkDivider : AppTokens.lightDivider,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ).copyWith(
          elevation: pressedElevation,
          shadowColor: buttonShadow,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: scheme.secondary, width: 1.5),
          foregroundColor: isDark ? scheme.secondary : scheme.primary,
          textStyle: textTheme.labelLarge,
        ).copyWith(
          elevation: pressedElevation,
          shadowColor: buttonShadow,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ).copyWith(
          elevation: WidgetStateProperty.resolveWith<double>(
            (states) => states.contains(WidgetState.pressed) ? 8.0 : 2.0,
          ),
          shadowColor: buttonShadow,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ).copyWith(
          elevation: pressedElevation,
          shadowColor: buttonShadow,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        highlightElevation: 10,
        shape: const CircleBorder(),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppTokens.darkCard : AppTokens.lightCard,
        elevation: isDark ? 0 : 2,
        shadowColor:
            isDark ? AppTokens.softShadowDark : AppTokens.cardShadowColorLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: BorderSide(
            color: isDark ? AppTokens.darkCardBorder : AppTokens.lightCardBorder,
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppTokens.darkSurfaceHigh : AppTokens.lightCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: scheme.secondary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
    );
  }
}
