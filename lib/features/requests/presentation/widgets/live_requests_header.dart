import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';

class LiveRequestsHeader extends StatelessWidget {
  final int unreadCount;
  final bool isLoading;

  const LiveRequestsHeader({
    super.key,
    required this.unreadCount,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s8),
                decoration: BoxDecoration(
                  color: tokens.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  unreadCount > 0
                      ? Icons.notifications_active_rounded
                      : Icons.notifications_none_rounded,
                  color: tokens.accentInk,
                  size: 18,
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Flexible(
                child: Text(
                  AppStrings.requestsFeed,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypographyTokens.title(
                    color: tokens.ink,
                    isArabic: isArabic,
                  ),
                ),
              ),
              if (unreadCount > 0) ...[
                const SizedBox(width: AppSpacingTokens.s8),
                KazmoTag(
                  label: '$unreadCount',
                  tone: KazmoTone.warning,
                ),
              ],
            ],
          ),
        ),
        if (isLoading)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }
}
