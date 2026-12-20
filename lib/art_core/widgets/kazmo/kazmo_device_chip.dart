import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

enum KazmoDeviceKind { console, pc, billiard, vr, room }

IconData kazmoDeviceIcon(KazmoDeviceKind kind) {
  return switch (kind) {
    KazmoDeviceKind.console => Icons.sports_esports_rounded,
    KazmoDeviceKind.pc => Icons.desktop_windows_rounded,
    KazmoDeviceKind.billiard => Icons.sports_baseball_outlined,
    KazmoDeviceKind.vr => Icons.view_in_ar_rounded,
    KazmoDeviceKind.room => Icons.meeting_room_outlined,
  };
}

/// Platform line chip with device icon, platform name, and optional Open Area badge.
class KazmoDeviceChip extends StatelessWidget {
  const KazmoDeviceChip({
    super.key,
    required this.kind,
    required this.platformLabel,
    this.openAreaLabel,
  });

  final KazmoDeviceKind kind;
  final String platformLabel;
  final String? openAreaLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final areaLabel = openAreaLabel;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacingTokens.s8,
      runSpacing: AppSpacingTokens.s4,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(kazmoDeviceIcon(kind), size: 15, color: tokens.ink2),
            const SizedBox(width: AppSpacingTokens.s4),
            Text(
              platformLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypographyTokens.caption(
                color: tokens.ink2,
                isArabic: isArabic,
              ),
            ),
          ],
        ),
        if (areaLabel != null && areaLabel.isNotEmpty)
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 6,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: AppRadiusTokens.pillBorderRadius,
              border: Border.all(color: tokens.border),
            ),
            child: Text(
              areaLabel,
              maxLines: 1,
              softWrap: false,
              style: AppTypographyTokens.overline(
                color: tokens.ink2,
                isArabic: isArabic,
              ).copyWith(fontSize: 10.5),
            ),
          ),
      ],
    );
  }
}
