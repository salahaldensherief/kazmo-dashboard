import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import '../theme/app_color_tokens.dart';

enum _StatusBadgeVariant { success, warning, danger, info, neutral, secondary }

class StatusBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final _StatusBadgeVariant? _variant;

  const StatusBadge({super.key, required this.text, required Color this.color})
    : _variant = null;

  const StatusBadge._variant({
    required this.text,
    required _StatusBadgeVariant variant,
  }) : color = null,
       _variant = variant;

  factory StatusBadge.success(String text) =>
      StatusBadge._variant(text: text, variant: _StatusBadgeVariant.success);
  factory StatusBadge.warning(String text) =>
      StatusBadge._variant(text: text, variant: _StatusBadgeVariant.warning);
  factory StatusBadge.danger(String text) =>
      StatusBadge._variant(text: text, variant: _StatusBadgeVariant.danger);
  factory StatusBadge.info(String text) =>
      StatusBadge._variant(text: text, variant: _StatusBadgeVariant.info);
  factory StatusBadge.neutral(String text) =>
      StatusBadge._variant(text: text, variant: _StatusBadgeVariant.neutral);
  factory StatusBadge.secondary(String text) =>
      StatusBadge._variant(text: text, variant: _StatusBadgeVariant.secondary);

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final resolvedColor =
        color ??
        switch (_variant) {
          null => colors.ink,
          _StatusBadgeVariant.success => colors.success,
          _StatusBadgeVariant.warning => colors.warning,
          _StatusBadgeVariant.danger => colors.danger,
          _StatusBadgeVariant.info => colors.accent,
          _StatusBadgeVariant.neutral => colors.inkSecondary,
          _StatusBadgeVariant.secondary => colors.purple,
        };
    final bgColor = switch (_variant) {
      _StatusBadgeVariant.success => colors.successSoft,
      _StatusBadgeVariant.warning => colors.warningSoft,
      _StatusBadgeVariant.danger => colors.dangerSoft,
      _StatusBadgeVariant.info => colors.infoSoft,
      _StatusBadgeVariant.neutral => colors.surfaceSunken,
      _StatusBadgeVariant.secondary => colors.purpleSoft,
      null => resolvedColor.withValues(alpha: 0.12),
    };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s8,
        vertical: AppSpacingTokens.s4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        border: Border.all(color: resolvedColor.withValues(alpha: 0.4)),
      ),
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypographyTokens.chip(
          color: resolvedColor,
          isArabic: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}
