import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/logo/impact_painter.dart';

/// Shared wordmark (with optional IMPACT K.O emblem) for navigation and branding.
class LogoWidget extends StatelessWidget {
  const LogoWidget({
    super.key,
    required this.fontSize,
    required this.color,
    this.showMark = false,
  });

  final double fontSize;
  final Color color;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final wordmark = Text(
      'KAZMO',
      textDirection: TextDirection.ltr,
      style: TextStyle(
        fontFamily: AppTypographyTokens.wordmarkFontFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
    if (!showMark) {
      return FittedBox(fit: BoxFit.scaleDown, child: wordmark);
    }
    final tokens = AppColorTokens.of(context);
    final markHeight = fontSize * 1.05;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              key: const ValueKey('kazmo-logo-mark'),
              width: markHeight * 1.85,
              height: markHeight,
              child: CustomPaint(
                painter: ImpactPainter(ink: color, accent: tokens.accent),
              ),
            ),
            const SizedBox(width: AppSpacingTokens.s8),
            wordmark,
          ],
        ),
      ),
    );
  }
}
