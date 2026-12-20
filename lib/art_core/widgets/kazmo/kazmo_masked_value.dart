import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_num_text.dart';

/// Blind-close masked cash value with an explicit lock note.
class KazmoMaskedValue extends StatelessWidget {
  const KazmoMaskedValue({
    super.key,
    required this.note,
    this.mask = '••••••',
    this.size = 18,
  });

  final String note;
  final String mask;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline_rounded, size: 15, color: tokens.ink2),
            const SizedBox(width: AppSpacingTokens.s4),
            KazmoNumText(
              mask,
              size: size,
              weight: FontWeight.w700,
              color: tokens.ink,
              letterSpacing: 1.5,
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          note,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypographyTokens.caption(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
      ],
    );
  }
}
