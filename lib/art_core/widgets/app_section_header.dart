import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_component_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_icon_badge.dart';

/// Reusable section header with standardized icon badge, title, count badge, subtitle, and action.
class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final int? badgeCount;
  final Color? badgeColor;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.badgeCount,
    this.badgeColor,
    this.trailing,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final effectiveColor = iconColor ?? colors.accent;
    final effectiveBadgeColor = badgeColor ?? effectiveColor;

    final ar = Directionality.of(context) == TextDirection.rtl;
    final info = subtitle?.trim();
    final action = trailing;
    final heading = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacingTokens.s12,
      children: [
        if (icon case final glyph?)
          AppIconBadge(
            icon: glyph,
            color: effectiveColor,
            size: AppSpacingTokens.s32,
            borderRadius: AppRadiusTokens.control,
          ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacingTokens.s4,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacingTokens.s8,
                runSpacing: AppSpacingTokens.s4,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppTypographyTokens.title(
                        color: colors.ink,
                        isArabic: ar,
                      ),
                    ),
                  ),
                  if (badgeCount case final count?)
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacingTokens.s8,
                        vertical: AppSpacingTokens.s4,
                      ),
                      decoration: BoxDecoration(
                        color: effectiveBadgeColor.withValues(alpha: 0.13),
                        borderRadius: AppRadiusTokens.pillBorderRadius,
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '$count',
                          style: AppTypographyTokens.mono(
                            color: effectiveBadgeColor,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (info != null && info.isNotEmpty)
                Text(
                  info,
                  style: AppTypographyTokens.body(
                    color: colors.ink2,
                    isArabic: ar,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: action == null
          ? heading
          : LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth <
                    AppComponentTokens.drawerWidth *
                        (MediaQuery.textScalerOf(context).scale(16) / 16)) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacingTokens.s12,
                    children: [heading, action],
                  );
                }
                return Row(
                  spacing: AppSpacingTokens.s12,
                  children: [
                    Expanded(child: heading),
                    Flexible(fit: FlexFit.loose, child: action),
                  ],
                );
              },
            ),
    );
  }
}
