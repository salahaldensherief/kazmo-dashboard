import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_num_text.dart';

/// Standard KAZMO section header: title + optional count bubble + caption + trailing widget.
class KazmoSectionHeader extends StatelessWidget {
  const KazmoSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.caption,
    this.trailing,
  });

  final String title;
  final int? count;
  final String? caption;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacingTokens.s8,
            runSpacing: AppSpacingTokens.s4,
            children: [
              Text(
                title,
                style: AppTypographyTokens.title(
                  color: tokens.ink,
                  isArabic: isArabic,
                ),
              ),
              if (count != null)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacingTokens.s8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surfaceSubtle,
                    borderRadius: AppRadiusTokens.pillBorderRadius,
                    border: Border.all(color: tokens.border),
                  ),
                  child: KazmoNumText(
                    '$count',
                    size: 12,
                    weight: FontWeight.w700,
                    color: tokens.ink2,
                  ),
                ),
              if (caption != null)
                Text(
                  caption ?? '',
                  style: AppTypographyTokens.caption(
                    color: tokens.ink2,
                    isArabic: isArabic,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacingTokens.s8),
          trailing ?? const SizedBox.shrink(),
        ],
      ],
    );
  }
}
