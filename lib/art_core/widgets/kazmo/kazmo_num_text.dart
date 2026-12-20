import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

/// Displays Western tabular digits inside an LTR isolate using [AppTypographyTokens.monoFontFamily].
class KazmoNumText extends StatelessWidget {
  const KazmoNumText(
    this.value, {
    super.key,
    this.size = 14,
    this.weight = FontWeight.w600,
    this.color,
    this.letterSpacing = -0.3,
    this.maxLines = 1,
  });

  final String value;
  final double size;
  final FontWeight weight;
  final Color? color;
  final double letterSpacing;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        value,
        maxLines: maxLines,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: AppTypographyTokens.mono(
          color: color ?? tokens.ink,
          size: size,
          weight: weight,
          letterSpacing: letterSpacing,
        ),
      ),
    );
  }
}
