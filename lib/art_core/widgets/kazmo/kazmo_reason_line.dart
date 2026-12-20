import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

/// Single-line reason paired with a disabled control so actions stay honest and visible.
class KazmoReasonLine extends StatelessWidget {
  const KazmoReasonLine({
    super.key,
    required this.message,
    this.icon = Icons.lock_outline_rounded,
    this.isDanger = false,
  });

  final String message;
  final IconData icon;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final color = isDanger ? tokens.danger : tokens.ink2;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: AppSpacingTokens.s4),
        Flexible(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypographyTokens.caption(
              color: color,
              isArabic: isArabic,
            ),
          ),
        ),
      ],
    );
  }
}
