import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_component_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';

class StatCard extends StatefulWidget {
  final String title;
  final String value;
  final double? trendValue;
  final IconData icon;
  final Color iconColor;
  final String? subtitle;
  final TextDirection? valueTextDirection;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.trendValue,
    required this.icon,
    required this.iconColor,
    this.subtitle,
    this.valueTextDirection,
  });

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final ar = Directionality.of(context) == TextDirection.rtl;
    final compact =
        MediaQuery.sizeOf(context).width < AppComponentTokens.inlineHeaderWidth;
    final detail = widget.subtitle;
    final trend = widget.trendValue;
    final bool isPositive = (trend ?? 0) >= 0;
    final String trendText = trend != null
        ? '${isPositive ? '+' : ''}${trend.toStringAsFixed(1)}%'
        : '';
    final accent = widget.iconColor;
    final isMutedMetric = accent == colors.inkMuted;

    return MouseRegion(
      onEnter: (_) {
        if (mounted && !_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (mounted && _hovered) setState(() => _hovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadiusTokens.card),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color.alphaBlend(
                accent.withValues(
                  alpha: isMutedMetric
                      ? (colors.isDark ? 0.04 : 0.02)
                      : (colors.isDark ? 0.13 : 0.065),
                ),
                colors.surface,
              ),
              colors.surface,
            ],
          ),
          border: Border.all(
            color: _hovered
                ? accent.withValues(alpha: isMutedMetric ? 0.45 : 0.6)
                : (isMutedMetric
                      ? colors.border
                      : Color.alphaBlend(
                          accent.withValues(alpha: colors.isDark ? 0.22 : 0.16),
                          colors.border,
                        )),
            width: _hovered ? 1.25 : 1.0,
          ),
          boxShadow: [
            ...colors.cardShadow,
            if (_hovered && !isMutedMetric)
              BoxShadow(
                color: accent.withValues(alpha: colors.isDark ? 0.18 : 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 2.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    accent.withValues(alpha: isMutedMetric ? 0.3 : 0.9),
                    accent.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacingTokens.s16,
                compact ? AppSpacingTokens.s8 : AppSpacingTokens.s12,
                AppSpacingTokens.s16,
                compact ? AppSpacingTokens.s8 : AppSpacingTokens.s12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: compact ? 30 : 36,
                        height: compact ? 30 : 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: [
                              accent.withValues(
                                alpha: colors.isDark ? 0.22 : 0.15,
                              ),
                              accent.withValues(
                                alpha: colors.isDark ? 0.08 : 0.05,
                              ),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(compact ? 8 : 10),
                          border: Border.all(
                            color: accent.withValues(
                              alpha: colors.isDark ? 0.34 : 0.26,
                            ),
                          ),
                        ),
                        child: Icon(
                          widget.icon,
                          color: accent,
                          size: compact ? 15 : 18,
                        ),
                      ),
                      SizedBox(width: compact ? 8 : AppSpacingTokens.s12),
                      Expanded(
                        child: Tooltip(
                          message: widget.title,
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypographyTokens.label(
                              color: colors.ink2,
                              isArabic: ar,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      if (detail == null && trend != null) ...[
                        const SizedBox(width: AppSpacingTokens.s8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isPositive
                                ? colors.successSoft
                                : colors.dangerSoft,
                            borderRadius: AppRadiusTokens.pillBorderRadius,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isPositive
                                    ? Icons.trending_up_rounded
                                    : Icons.trending_down_rounded,
                                color: isPositive
                                    ? colors.success
                                    : colors.danger,
                                size: 13,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                trendText,
                                style: TextStyle(
                                  color: isPositive
                                      ? colors.success
                                      : colors.danger,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: compact ? 6 : AppSpacingTokens.s12),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      widget.value,
                      maxLines: 1,
                      textDirection: widget.valueTextDirection,
                      style:
                          AppTypographyTokens.display(
                            color: colors.ink,
                            isArabic: ar,
                          ).copyWith(
                            fontSize: compact ? 22 : 26,
                            letterSpacing: -0.5,
                          ),
                    ),
                  ),
                  if (detail != null || trend != null) ...[
                    SizedBox(height: compact ? 4 : 6),
                    if (detail != null)
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: accent.withValues(
                                alpha: isMutedMetric ? 0.55 : 0.9,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypographyTokens.caption(
                                color: colors.inkMuted,
                                isArabic: ar,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        AppStrings.vsLastMonth,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypographyTokens.caption(
                          color: colors.inkMuted,
                          isArabic: ar,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
