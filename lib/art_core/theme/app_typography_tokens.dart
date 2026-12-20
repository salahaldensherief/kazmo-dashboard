import 'package:flutter/material.dart';

/// Canonical KAZMO Dashboard business typography scale:
/// `IBMPlexSansArabic` for UI, `IBMPlexMono` for timers/codes/tabular numbers,
/// and `Orbitron` for the wordmark only.
abstract final class AppTypographyTokens {
  static const String uiFontFamily = 'IBMPlexSansArabic';
  static const String monoFontFamily = 'IBMPlexMono';
  static const String wordmarkFontFamily = 'Orbitron';

  static TextStyle display({required Color color, bool isArabic = false}) =>
      _role(28, isArabic ? 38 : 36, FontWeight.w700, color, tabular: true);

  static TextStyle heading({required Color color, bool isArabic = false}) =>
      _role(20, isArabic ? 30 : 28, FontWeight.w700, color);

  static TextStyle title({required Color color, bool isArabic = false}) =>
      _role(16, isArabic ? 24 : 22, FontWeight.w600, color);

  static TextStyle price({required Color color, bool isArabic = false}) =>
      _role(18, isArabic ? 26 : 24, FontWeight.w700, color, tabular: true);

  static TextStyle mono({
    required Color color,
    double size = 14,
    FontWeight weight = FontWeight.w600,
    double letterSpacing = -0.3,
  }) => TextStyle(
    fontFamily: monoFontFamily,
    fontSize: size,
    height: (size + 6) / size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle body({required Color color, bool isArabic = false}) =>
      _role(14, isArabic ? 22 : 20, FontWeight.w400, color);

  static TextStyle bodyStrong({required Color color, bool isArabic = false}) =>
      _role(14, isArabic ? 22 : 20, FontWeight.w600, color);

  static TextStyle label({required Color color, bool isArabic = false}) =>
      _role(13, isArabic ? 18 : 16, FontWeight.w600, color);

  static TextStyle caption({required Color color, bool isArabic = false}) =>
      _role(12, isArabic ? 20 : 18, FontWeight.w400, color);

  static TextStyle chip({required Color color, bool isArabic = false}) =>
      _role(12, isArabic ? 18 : 16, FontWeight.w600, color);

  static TextStyle overline({required Color color, bool isArabic = false}) =>
      _role(
        11,
        isArabic ? 16 : 14,
        FontWeight.w700,
        color,
        letterSpacing: isArabic ? 0 : 0.6,
      );

  static TextStyle _role(
    double size,
    double lineHeight,
    FontWeight weight,
    Color color, {
    double? letterSpacing,
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: uiFontFamily,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      leadingDistribution: TextLeadingDistribution.even,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }
}
