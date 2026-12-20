import 'package:material_ui/material_ui.dart';

/// Material 3 warm, high-contrast theme designed for large tap targets and
/// readable Gujarati, Hindi, and English typography.
abstract final class AppTheme {
  static const Color _kumkumPrimary = Color(0xFF9E3B16);
  static const Color _warmCreamSurface = Color(0xFFFFFBF7);
  static const Color _darkInk = Color(0xFF1E1A18);
  static const Color _mutedInk = Color(0xFF4F443F);

  static const ColorScheme _colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: _kumkumPrimary,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDBD0),
    onPrimaryContainer: Color(0xFF3A0B00),
    secondary: Color(0xFF77574D),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFEDE5),
    onSecondaryContainer: Color(0xFF2C150E),
    tertiary: Color(0xFF6B5D2F),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF5E1A7),
    onTertiaryContainer: Color(0xFF231B00),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: _warmCreamSurface,
    onSurface: _darkInk,
    onSurfaceVariant: _mutedInk,
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFAF2EC),
    surfaceContainer: Color(0xFFF4E9E1),
    surfaceContainerHigh: Color(0xFFEDE0D6),
    surfaceContainerHighest: Color(0xFFE6D7CC),
    outline: Color(0xFF7A6D67),
    outlineVariant: Color(0xFFD2C1B8),
  );

  static const EdgeInsets _buttonPadding = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 14,
  );
  static const Size _minButtonSize = Size(64, 56);

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      scaffoldBackgroundColor: _warmCreamSurface,
    );

    final textTheme = base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: _darkInk,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: _darkInk,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: _darkInk,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: _darkInk,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(
        fontSize: 18,
        height: 1.45,
        color: _darkInk,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 16,
        height: 1.45,
        color: _mutedInk,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
    );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: _warmCreamSurface,
        foregroundColor: _darkInk,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: roundedShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: roundedShape,
          side: const BorderSide(color: _kumkumPrimary, width: 1.5),
          foregroundColor: _kumkumPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: roundedShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
          shape: roundedShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        backgroundColor: _colorScheme.surfaceContainerLow,
        indicatorColor: _colorScheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 28,
            color: isSelected
                ? _colorScheme.onPrimaryContainer
                : _mutedInk,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? _darkInk : _mutedInk,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: _colorScheme.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: _colorScheme.outlineVariant),
        ),
      ),
    );
  }
}
