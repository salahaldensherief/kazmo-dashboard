import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';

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
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.warningSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: tokens.warning.withValues(alpha: 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: tokens.warning.withValues(
                      alpha: tokens.isDark ? 0.16 : 0.1,
                    ),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 24,
                color: tokens.warning,
              ),
            ),
            const SizedBox(height: AppSpacingTokens.s12),
            Text(
              AppStrings.noActiveRequests,
              textAlign: TextAlign.center,
              style: AppTypographyTokens.label(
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
