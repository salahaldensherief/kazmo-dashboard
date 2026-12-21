import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_num_text.dart';

/// Filter pill with optional dynamic count badge used in Live Ops and Requests headers.
class KazmoPill extends StatelessWidget {
  const KazmoPill({
    super.key,
    required this.label,
    required this.onTap,
    this.count,
    this.selected = false,
    this.dotColor,
  });

  final String label;
  final VoidCallback onTap;
  final int? count;
  final bool selected;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final foreground = selected ? tokens.onAccent : tokens.ink2;
    final background = selected ? tokens.accent : tokens.surface;
    final border = selected ? tokens.accent : tokens.border;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: background,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadiusTokens.pillBorderRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacingTokens.s48,
              minWidth: AppSpacingTokens.s48,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacingTokens.s12,
                  vertical: AppSpacingTokens.s4,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadiusTokens.pillBorderRadius,
                  border: Border.all(color: border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dotColor != null) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacingTokens.s8),
                    ],
                    Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypographyTokens.label(
                        color: foreground,
                        isArabic: isArabic,
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(width: AppSpacingTokens.s8),
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? tokens.onAccent.withValues(alpha: 0.22)
                              : tokens.surfaceSubtle,
                          borderRadius: AppRadiusTokens.pillBorderRadius,
                        ),
                        child: KazmoNumText(
                          '$count',
                          size: 11,
                          weight: FontWeight.w700,
                          color: selected ? tokens.onAccent : tokens.ink2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
