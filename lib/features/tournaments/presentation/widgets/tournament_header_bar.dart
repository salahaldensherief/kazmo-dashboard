import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/theme/app_spacing_tokens.dart';
import '../../../../art_core/theme/app_typography_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../core/responsive/app_breakpoints.dart';

class TournamentHeaderBar extends StatelessWidget {
  final VoidCallback onRefresh;
  final VoidCallback onCreate;

  const TournamentHeaderBar({
    super.key,
    required this.onRefresh,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    if (AppBreakpoints.isMobile(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.tournamentsHub,
            style: AppTypographyTokens.heading(
              color: tokens.ink,
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: AppSpacingTokens.s4),
          Text(
            AppStrings.tournamentsHubSub,
            style: AppTypographyTokens.body(
              color: tokens.ink2,
              isArabic: isArabic,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: AppStrings.refresh,
                  variant: AppButtonVariant.outlined,
                  icon: Icons.refresh,
                  onPressed: onRefresh,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: AppButton(
                  text: AppStrings.createTournament,
                  icon: Icons.add,
                  onPressed: onCreate,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.tournamentsHub,
                style: AppTypographyTokens.heading(
                  color: tokens.ink,
                  isArabic: isArabic,
                ).copyWith(fontSize: 22),
              ),
              const SizedBox(height: AppSpacingTokens.s4),
              Text(
                AppStrings.tournamentsHubSub,
                style: AppTypographyTokens.body(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        Row(
          children: [
            AppButton(
              text: AppStrings.refresh,
              variant: AppButtonVariant.outlined,
              icon: Icons.refresh,
              onPressed: onRefresh,
            ),
            SizedBox(width: 12.w),
            AppButton(
              text: AppStrings.createTournament,
              icon: Icons.add,
              onPressed: onCreate,
            ),
          ],
        ),
      ],
    );
  }
}
