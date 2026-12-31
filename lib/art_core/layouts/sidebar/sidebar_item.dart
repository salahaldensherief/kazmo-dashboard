import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final foreground = isActive ? tokens.accentInk : tokens.ink2;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s12,
        vertical: 2,
      ),
      child: Material(
        color: isActive ? tokens.accentSoft : Colors.transparent,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        child: InkWell(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          hoverColor: isActive ? tokens.accentSoft : tokens.surfaceSubtle,
          onTap: () {
            if (Scaffold.maybeOf(context)?.isDrawerOpen ?? false) {
              Navigator.of(context).pop();
            }
            onTap();
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacingTokens.s12,
              vertical: AppSpacingTokens.s8,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadiusTokens.controlBorderRadius,
              border: Border.all(
                color: isActive ? tokens.accentBorder : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 3,
                  height: isActive ? 18 : 0,
                  margin: const EdgeInsetsDirectional.only(
                    end: AppSpacingTokens.s8,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.accent,
                    borderRadius: AppRadiusTokens.pillBorderRadius,
                  ),
                ),
                Icon(icon, color: foreground, size: 19),
                const SizedBox(width: AppSpacingTokens.s12),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppTypographyTokens.label(
                          color: isActive ? tokens.ink : tokens.ink2,
                          isArabic: isArabic,
                        ).copyWith(
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
