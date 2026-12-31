import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';

/// Jitter-free live timer rendered with fixed-width LTR glyph boxes.
/// Avoids horizontal shake in RTL regardless of platform font metrics.
class KazmoTimerText extends StatelessWidget {
  const KazmoTimerText(
    this.formatted, {
    super.key,
    this.size = 20,
    this.weight = FontWeight.w700,
    this.color,
  });

  final String formatted;
  final double size;
  final FontWeight weight;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final effectiveColor = color ?? tokens.ink;
    final style = AppTypographyTokens.mono(
      color: effectiveColor,
      size: size,
      weight: weight,
      letterSpacing: 0,
    ).copyWith(
      height: 1.05,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        formatted,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        style: style,
      ),
    );
  }
}
