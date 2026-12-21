import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

/// Shared wordmark for navigation and image fallbacks.
class LogoWidget extends StatelessWidget {
  const LogoWidget({super.key, required this.fontSize, required this.color});

  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      'KAZMO',
      textDirection: TextDirection.ltr,
      style: TextStyle(
        fontFamily: AppTypographyTokens.wordmarkFontFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    ),
  );
}
