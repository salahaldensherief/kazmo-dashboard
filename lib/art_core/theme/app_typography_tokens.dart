import 'package:flutter/material.dart';

/// Canonical KAZMO Dashboard business typography scale:
/// `IBMPlexSansArabic` for UI and headings, `IBMPlexMono` for timers/codes/tabular numbers.
abstract final class AppTypographyTokens {
  static const String uiFontFamily = 'IBMPlexSansArabic';
  static const String monoFontFamily = 'IBMPlexMono';
  static const String wordmarkFontFamily = 'IBMPlexSansArabic';

  static TextStyle display({required Color color, bool isArabic = false}) =>
      _role(30, isArabic ? 40 : 38, FontWeight.w700, color, tabular: true);

  static TextStyle heading({required Color color, bool isArabic = false}) =>
      _role(22, isArabic ? 32 : 30, FontWeight.w700, color);

  static TextStyle title({required Color color, bool isArabic = false}) =>
      _role(17.5, isArabic ? 26 : 24, FontWeight.w600, color);

  static TextStyle price({required Color color, bool isArabic = false}) =>
      _role(19.5, isArabic ? 28 : 26, FontWeight.w700, color, tabular: true);

  static TextStyle mono({
    required Color color,
    double size = 15,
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
      _role(15, isArabic ? 24 : 22, FontWeight.w400, color);

  static TextStyle bodyStrong({required Color color, bool isArabic = false}) =>
      _role(15, isArabic ? 24 : 22, FontWeight.w600, color);

  static TextStyle label({required Color color, bool isArabic = false}) =>
      _role(14, isArabic ? 20 : 18, FontWeight.w600, color);

  static TextStyle caption({required Color color, bool isArabic = false}) =>
      _role(13, isArabic ? 21 : 19, FontWeight.w400, color);

  static TextStyle chip({required Color color, bool isArabic = false}) =>
      _role(13, isArabic ? 19 : 17, FontWeight.w600, color);

  static TextStyle overline({required Color color, bool isArabic = false}) =>
      _role(
        12,
        isArabic ? 18 : 16,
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
