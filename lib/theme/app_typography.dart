import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const String headingFontFamily = 'Manrope';
  static const String bodyFontFamily = 'Inter';
  static const String metadataFontFamily = 'JetBrains Mono';

  /// Local system fallbacks keep text available without downloading fonts.
  static const List<String> sansSerifFallback = [
    'Roboto',
    'Arial',
    'sans-serif',
  ];

  static const List<String> monospaceFallback = [
    'Roboto Mono',
    'Courier New',
    'monospace',
  ];

  static TextStyle get metadata => const TextStyle(
    fontFamily: metadataFontFamily,
    fontFamilyFallback: monospaceFallback,
    color: AppColors.secondaryText,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static TextTheme get textTheme => const TextTheme(
    displayLarge: TextStyle(
      fontFamily: headingFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 36,
      height: 42 / 36,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    displayMedium: TextStyle(
      fontFamily: headingFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 28,
      height: 34 / 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
    ),
    headlineLarge: TextStyle(
      fontFamily: headingFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 24,
      height: 30 / 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    headlineMedium: TextStyle(
      fontFamily: headingFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 20,
      height: 26 / 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    titleLarge: TextStyle(
      fontFamily: headingFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.1,
    ),
    titleMedium: TextStyle(
      fontFamily: headingFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      fontFamily: bodyFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.1,
    ),
    labelLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 14,
      height: 18 / 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelSmall: TextStyle(
      fontFamily: bodyFontFamily,
      fontFamilyFallback: sansSerifFallback,
      fontSize: 11,
      height: 14 / 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
    ),
  );
}
