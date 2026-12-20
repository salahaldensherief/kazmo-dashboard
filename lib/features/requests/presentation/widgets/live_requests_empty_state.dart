import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

class LiveRequestsEmptyState extends StatelessWidget {
  const LiveRequestsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: AppSpacingTokens.s24,
        horizontal: AppSpacingTokens.s16,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 36, color: tokens.inkMuted),
            const SizedBox(height: AppSpacingTokens.s8),
            Text(
              AppStrings.noActiveRequests,
              textAlign: TextAlign.center,
              style: AppTypographyTokens.caption(
                color: tokens.ink2,
                isArabic: isArabic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
