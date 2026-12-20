import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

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
    final digitWidth = size * 0.62;
    final colonWidth = size * 0.34;
    final style = AppTypographyTokens.mono(
      color: effectiveColor,
      size: size,
      weight: weight,
      letterSpacing: 0,
    ).copyWith(height: 1.05);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < formatted.length; i++)
            SizedBox(
              width: formatted[i] == ':' ? colonWidth : digitWidth,
              child: Center(
                child: Text(
                  formatted[i],
                  maxLines: 1,
                  softWrap: false,
                  style: style,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
