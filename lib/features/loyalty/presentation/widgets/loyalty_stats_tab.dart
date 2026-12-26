import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_text.dart';
import '../../../../art_core/widgets/kazmo/kazmo_stat_tile.dart';
import '../../data/models/loyalty_stats_model.dart';

class LoyaltyStatsTab extends StatelessWidget {
  final LoyaltyStatsModel stats;

  const LoyaltyStatsTab({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          // Top Stat Cards Grid
          Builder(
            builder: (context) {
              final colors = AppColorTokens.of(context);
              final formatter = NumberFormat('#,##0');
              return KazmoStatStrip(
                tiles: [
                  KazmoStatTile(
                    label: AppStrings.totalAddedPoints,
                    value: formatter.format(stats.totalAddedPoints),
                    unit: AppStrings.pointsUnit,
                    icon: Icons.stars_rounded,
                    accentColor: colors.accentInk,
                  ),
                  KazmoStatTile(
                    label: AppStrings.totalReferrals,
                    value: formatter.format(stats.totalReferrals),
                    icon: Icons.people_outline_rounded,
                    accentColor: colors.cyan,
                  ),
                  KazmoStatTile(
                    label: AppStrings.completedReferrals,
                    value: formatter.format(stats.completedReferrals),
                    icon: Icons.task_alt_rounded,
                    accentColor: colors.success,
                  ),
                  KazmoStatTile(
                    label: AppStrings.totalReferralPoints,
                    value: formatter.format(stats.totalReferralPoints),
                    unit: AppStrings.pointsUnit,
                    icon: Icons.card_giftcard_rounded,
                    accentColor: colors.warning,
                  ),
                  KazmoStatTile(
                    label: AppStrings.totalVouchersIssued,
                    value: formatter.format(stats.totalVouchersIssued),
                    icon: Icons.confirmation_number_outlined,
                    accentColor: colors.purple,
                  ),
                ],
              );
            },
          ),
          SizedBox(height: 24.h),

          // User Distribution Per Level Section
          Container(
            padding: EdgeInsets.all(24.r),
            decoration: BoxDecoration(
              color: AppColorTokens.of(context).surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColorTokens.of(context).border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.subHeading(AppStrings.usersPerLevel, fontSize: 20.sp),
                SizedBox(height: 16.h),
                if (stats.userCountByLevel.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.h),
                      child: AppText.body(
                        AppStrings.noResultsMatching,
                        color: AppColorTokens.of(context).ink2,
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 24.w,
                    runSpacing: 16.h,
                    children: stats.userCountByLevel.entries.map((entry) {
                      return _buildLevelBadge(context, entry.key, entry.value);
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelBadge(
    BuildContext context,
    String levelName,
    int userCount,
  ) {
    Color badgeColor = AppColorTokens.of(context).accentInk;
    String localizedName = levelName;

    if (levelName.contains('برونزي') ||
        levelName.toLowerCase().contains('bronze')) {
      badgeColor = AppColorTokens.bronzeTier;
      localizedName = AppStrings.levelBronze;
    } else if (levelName.contains('فضي') ||
        levelName.toLowerCase().contains('silver')) {
      badgeColor = AppColorTokens.silverTier;
      localizedName = AppStrings.levelSilver;
    } else if (levelName.contains('ذهبي') ||
        levelName.toLowerCase().contains('gold')) {
      badgeColor = AppColorTokens.goldTier;
      localizedName = AppStrings.levelGold;
    } else if (levelName.contains('بلاتيني') ||
        levelName.toLowerCase().contains('platinum')) {
      badgeColor = AppColorTokens.platinumTier;
      localizedName = AppStrings.levelPlatinum;
    }

    return Container(
      width: 200.w,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                color: badgeColor,
                size: 24.r,
              ),
              SizedBox(width: 8.w),
              AppText.body(
                localizedName,
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          AppText.heading('$userCount', fontSize: 24.sp, color: badgeColor),
          AppText.body(
            AppStrings.usersInLevel,
            fontSize: 12.sp,
            color: AppColorTokens.of(context).ink2,
          ),
        ],
      ),
    );
  }
}
