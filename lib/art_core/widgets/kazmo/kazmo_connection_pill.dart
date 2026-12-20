import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

enum KazmoConnectionStatus { online, local, offline }

/// Top-bar connection status pill (online / local workspace / offline).
class KazmoConnectionPill extends StatelessWidget {
  const KazmoConnectionPill({
    super.key,
    required this.status,
    required this.label,
    this.onTap,
  });

  final KazmoConnectionStatus status;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final color = switch (status) {
      KazmoConnectionStatus.online => tokens.success,
      KazmoConnectionStatus.local => tokens.warning,
      KazmoConnectionStatus.offline => tokens.danger,
    };
    final background = switch (status) {
      KazmoConnectionStatus.online => tokens.successSoft,
      KazmoConnectionStatus.local => tokens.warningSoft,
      KazmoConnectionStatus.offline => tokens.dangerSoft,
    };

    return Material(
      color: background,
      borderRadius: AppRadiusTokens.pillBorderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacingTokens.s12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadiusTokens.pillBorderRadius,
            border: Border.all(
              color: color.withValues(alpha: tokens.isDark ? 0.35 : 0.28),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: AppTypographyTokens.chip(
                  color: color,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
