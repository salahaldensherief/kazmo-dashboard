import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../domain/entities/tournament_prize_entity.dart';
import '../../domain/entities/tournament_prize_reward_entity.dart';
import 'tournament_reward_row.dart';

class TournamentPlacementCard extends StatelessWidget {
  final TournamentPrizeEntity prize;
  final int placementIndex;
  final bool canDeletePlacement;
  final VoidCallback onAddReward;
  final VoidCallback onRemovePlacement;
  final void Function(
    int rewardIndex,
    TournamentPrizeRewardEntity updatedReward,
  )
  onUpdateReward;
  final void Function(int rewardIndex) onRemoveReward;

  const TournamentPlacementCard({
    super.key,
    required this.prize,
    required this.placementIndex,
    required this.canDeletePlacement,
    required this.onAddReward,
    required this.onRemovePlacement,
    required this.onUpdateReward,
    required this.onRemoveReward,
  });

  String _getPlacementLabel(int placement) {
    switch (placement) {
      case 1:
        return AppStrings.firstPlace;
      case 2:
        return AppStrings.secondPlace;
      case 3:
        return AppStrings.thirdPlace;
      case 4:
        return AppStrings.fourthPlace;
      default:
        return '${AppStrings.placement} $placement';
    }
  }

  IconData _getPlacementIcon(int placement) {
    switch (placement) {
      case 1:
        return Icons.emoji_events_rounded;
      case 2:
      case 3:
        return Icons.military_tech_rounded;
      default:
        return Icons.workspace_premium_rounded;
    }
  }

  Color _getPlacementColor(BuildContext context, int placement) {
    final tokens = AppColorTokens.of(context);
    switch (placement) {
      case 1:
        return tokens.warning;
      case 2:
        return tokens.ink2;
      case 3:
        return tokens.accentInk;
      default:
        return tokens.accentInk;
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final rankColor = _getPlacementColor(context, prize.placement);
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getPlacementIcon(prize.placement),
                    color: rankColor,
                    size: 20,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    _getPlacementLabel(prize.placement),
                    style: TextStyle(
                      color: tokens.accentInk,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  AppButton(
                    text: AppStrings.addPrizeReward,
                    icon: Icons.add,
                    variant: AppButtonVariant.outlined,
                    fontSize: 11.sp,
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    onPressed: onAddReward,
                  ),
                  if (canDeletePlacement) ...[
                    SizedBox(width: 8.w),
                    IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: AppColorTokens.of(context).danger,
                        size: 20,
                      ),
                      tooltip: AppStrings.cancel,
                      onPressed: onRemovePlacement,
                    ),
                  ],
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (prize.rewards.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                'tournament_placement_no_prizes'.tr(),
                style: TextStyle(
                  color: AppColorTokens.of(context).ink2,
                  fontSize: 12.sp,
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: prize.rewards.length,
              itemBuilder: (context, rewardIndex) {
                final reward = prize.rewards[rewardIndex];
                return TournamentRewardRow(
                  key: ValueKey(reward.id),
                  reward: reward,
                  placementIndex: placementIndex,
                  rewardIndex: rewardIndex,
                  canDelete: prize.rewards.length > 1,
                  onUpdate: (updated) => onUpdateReward(rewardIndex, updated),
                  onDelete: () => onRemoveReward(rewardIndex),
                );
              },
            ),
        ],
      ),
    );
  }
}
