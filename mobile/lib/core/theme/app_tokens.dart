import 'package:material_ui/material_ui.dart';

/// Design tokens for Vevahar Book (colors, radii, spacing, shadows, and typography).
///
/// Aligned with the Telegram-inspired dark design system in
/// `docs/design/vevahar_book_design_system.md` and `AGENTS.md` performance,
/// contrast, glass, and Gujarati/Hindi typography rules.
abstract final class AppTokens {
  // Brand (Telegram Slate-Blue)
  static const Color brandPrimary = Color(0xFF4E7391);
  static const Color brandSecondary = Color(0xFF7D98B0);

  // Dark theme (default)
  static const Color darkBackground = Color(0xFF0E0E0E);
  static const Color darkSurfaceLow = Color(0xFF161618);
  static const Color darkCard = Color(0xFF1B1B1D);
  static const Color darkSurfaceHigh = Color(0xFF232325);
  static const Color darkSecondaryContainer = Color(0xFF323236);
  static const Color darkPrimaryContainer = Color(0xFF21303D);
  static const Color darkOnPrimaryContainer = Color(0xFFC8DFF2);
  static const Color darkCardBorder = Color(0xFF2A2A2D);
  static const Color darkOutlineVariant = Color(0xFF38383C);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF9E9EA4);
  static const Color darkDivider = Color(0xFF2A2A2D);
  static const Color darkError = Color(0xFFF26B6B);
  static const Color darkOnError = Color(0xFF1F0606);
  static const Color darkGlassBase = Color(0xFF1E1E20);

  // Light theme counterpart (high contrast >= 4.5:1)
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF7F8FA);
  static const Color lightSurfaceContainer = Color(0xFFEFF2F5);
  static const Color lightSurfaceHigh = Color(0xFFE5E9EE);
  static const Color lightSecondaryContainer = Color(0xFFE8EEF3);
  static const Color lightSecondaryText = Color(0xFF1C1B1A);
  static const Color lightPrimaryContainer = Color(0xFFE6EEF5);
  static const Color lightPrimaryText = Color(0xFF1B354A);
  static const Color lightCardBorder = Color(0xFFE2E6EB);
  static const Color lightOutlineVariant = Color(0xFFCBD2DA);
  static const Color lightTextPrimary = Color(0xFF1C1B1A);
  static const Color lightTextSecondary = Color(0xFF545861);
  static const Color lightDivider = Color(0xFFE2E6EB);
  static const Color lightError = Color(0xFFBA1A1A);

  // Semantic status (Dark & Light, >= 4.5:1 contrast)
  static const Color positiveDark = Color(0xFF2E9E63);
  static const Color onPositiveDark = Color(0xFF081C11);
  static const Color positiveContainerDark = Color(0xFF163323);
  static const Color onPositiveContainerDark = Color(0xFF7EE2A8);

  static const Color warningDark = Color(0xFFE0961F);
  static const Color onWarningDark = Color(0xFF1A1100);
  static const Color warningContainerDark = Color(0xFF36260E);
  static const Color onWarningContainerDark = Color(0xFFFFD082);

  static const Color positiveLight = Color(0xFF1B7F4B);
  static const Color onPositiveLight = Color(0xFFFFFFFF);
  static const Color positiveContainerLight = Color(0xFFE7F4EC);
  static const Color onPositiveContainerLight = Color(0xFF0F5130);

  static const Color warningLight = Color(0xFFB26A00);
  static const Color onWarningLight = Color(0xFF100F0F);
  static const Color warningContainerLight = Color(0xFFFFF3E0);
  static const Color onWarningContainerLight = Color(0xFF7A4700);

  // Background ambient gradient blobs (<= 25% opacity)
  static const Color blobSlateLight = Color(0x284E7391);
  static const Color blobSkyLight = Color(0x247D98B0);
  static const Color blobLavenderLight = Color(0x20C7D4EC);

  static const Color blobSlateDark = Color(0x184E7391); // subtle ~9% glow
  static const Color blobSkyDark = Color(0x127D98B0); // subtle ~7% glow

  // Shadows
  static const Color cardShadowColorLight = Color(0x0A1C1B1A); // 4% warm ink
  static const Color softShadowLight = Color(0x14000000); // 8% black (glass)
  static const Color softShadowDark = Color(0x52000000); // 32% black

  // Splash & brand icon sampled colors (from docs/design/brand/app_icon_512_512.jpeg)
  static const Color splashNavy = Color(0xFF172029);
  static const Color splashSpineBlue = Color(0xFF355773);
  static const Color splashCoverBlue = Color(0xFF446888);
  static const Color splashMandalaGold = Color(0xFFBA9F74);
  static const Color splashCoinRim = Color(0xFFD89733);
  static const Color splashCoinGold = Color(0xFFECB14D);
  static const Color splashCoinHighlight = Color(0xFFF8B751);
  static const Color splashCoinGlyph = Color(0xFFB67211);
  static const Color splashPagesWhite = Color(0xFFFFFFFF);
  static const Color splashPagesShade = Color(0xFFE7ECF2);
  static const Color splashRibbonBlue = Color(0xFF45698B);

  static List<BoxShadow> cardShadows(bool isDark) => [
        BoxShadow(
          color: isDark ? softShadowDark : cardShadowColorLight,
          blurRadius: isDark ? 12 : 10,
          offset: Offset(0, isDark ? 4 : 2),
        ),
      ];

  // Radii
  static const double radiusSm = 8.0;
  static const double radiusDefault = 12.0;
  static const double radiusButton = 16.0;
  static const double radiusCard = 20.0;
  static const double radiusBar = 28.0;
  static const double radiusPill = 9999.0;

  // Spacing scale (4 / 8 / 12 / 16 / 24 / 32)
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  // Typography: Figtree for English & numbers, bundled Noto fallbacks for
  // Gujarati and Hindi.
  static const String fontFamily = 'Figtree';
  static const List<String> fontFamilyFallback = [
    'NotoSans',
    'NotoSansGujarati',
    'NotoSansDevanagari',
  ];
}
