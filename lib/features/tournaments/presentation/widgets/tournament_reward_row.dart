import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_text_field.dart';
import '../../domain/entities/tournament_prize_reward_entity.dart';

class TournamentRewardRow extends StatelessWidget {
  final TournamentPrizeRewardEntity reward;
  final int placementIndex;
  final int rewardIndex;
  final bool canDelete;
  final ValueChanged<TournamentPrizeRewardEntity> onUpdate;
  final VoidCallback onDelete;

  const TournamentRewardRow({
    super.key,
    required this.reward,
    required this.placementIndex,
    required this.rewardIndex,
    required this.canDelete,
    required this.onUpdate,
    required this.onDelete,
  });

  DropdownMenuItem<TournamentPrizeType> _buildTypeItem(
    BuildContext context, {
    required TournamentPrizeType value,
    required IconData icon,
    required String label,
  }) {
    final tokens = AppColorTokens.of(context);
    return DropdownMenuItem<TournamentPrizeType>(
      value: value,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: tokens.accentInk),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: tokens.border.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.prizeType,
                      style: TextStyle(
                        color: tokens.ink2,
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    DropdownButtonFormField<TournamentPrizeType>(
                      initialValue: reward.type,
                      isExpanded: true,
                      dropdownColor: tokens.surface,
                      style: TextStyle(
                        color: tokens.ink,
                        fontSize: 13.sp,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: tokens.surface,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 8.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: tokens.border),
                        ),
                      ),
                      items: [
                        _buildTypeItem(
                          context,
                          value: TournamentPrizeType.trophy,
                          icon: Icons.emoji_events_outlined,
                          label: AppStrings.prizeTrophy,
                        ),
                        _buildTypeItem(
                          context,
                          value: TournamentPrizeType.cash,
                          icon: Icons.payments_outlined,
                          label: AppStrings.prizeCash,
                        ),
                        _buildTypeItem(
                          context,
                          value: TournamentPrizeType.points,
                          icon: Icons.stars_rounded,
                          label: AppStrings.prizePoints,
                        ),
                        _buildTypeItem(
                          context,
                          value: TournamentPrizeType.voucher,
                          icon: Icons.confirmation_number_outlined,
                          label: AppStrings.prizeVoucher,
                        ),
                        _buildTypeItem(
                          context,
                          value: TournamentPrizeType.custom,
                          icon: Icons.card_giftcard_outlined,
                          label: AppStrings.prizeCustom,
                        ),
                      ],
                      onChanged: (newType) {
                        if (newType != null) {
                          onUpdate(reward.copyWith(type: newType));
                        }
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: AppTextField(
                  textLanguage: TextFieldLanguage.arabic,
                  initialValue: reward.titleAr ?? reward.title ?? '',
                  label: AppStrings.titleAr,
                  onChanged: (val) {
                    onUpdate(reward.copyWith(titleAr: val, title: val));
                  },
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: AppTextField(
                  textLanguage: TextFieldLanguage.english,
                  initialValue: reward.titleEn ?? '',
                  label: AppStrings.titleEn,
                  onChanged: (val) {
                    onUpdate(reward.copyWith(titleEn: val));
                  },
                ),
              ),
              if (canDelete) ...[
                SizedBox(width: 8.w),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: tokens.danger,
                    size: 20,
                  ),
                  tooltip: AppStrings.cancel,
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              if (reward.isCash || reward.isPoints || reward.isVoucher) ...[
                Expanded(
                  flex: 2,
                  child: AppTextField(
                    initialValue: reward.value != null
                        ? reward.value.toString()
                        : '',
                    label: reward.isCash
                        ? '${AppStrings.prizeValue} (${reward.currency ?? "EGP"})'
                        : reward.isPoints
                        ? 'reward_points_count'.tr()
                        : 'reward_discount_value'.tr(),
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      final parsed = double.tryParse(val.trim());
                      onUpdate(reward.copyWith(value: parsed));
                    },
                  ),
                ),
                SizedBox(width: 12.w),
              ],
              if (reward.isCash) ...[
                Expanded(
                  flex: 2,
                  child: AppTextField(
                    initialValue: reward.currency ?? 'EGP',
                    label: AppStrings.currency,
                    onChanged: (val) {
                      onUpdate(reward.copyWith(currency: val));
                    },
                  ),
                ),
                SizedBox(width: 12.w),
              ],
              Expanded(
                flex: 3,
                child: AppTextField(
                  textLanguage: TextFieldLanguage.arabic,
                  initialValue:
                      reward.descriptionAr ?? reward.description ?? '',
                  label: AppStrings.descriptionAr,
                  onChanged: (val) {
                    onUpdate(
                      reward.copyWith(descriptionAr: val, description: val),
                    );
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 3,
                child: AppTextField(
                  textLanguage: TextFieldLanguage.english,
                  initialValue: reward.descriptionEn ?? '',
                  label: AppStrings.descriptionEn,
                  onChanged: (val) {
                    onUpdate(reward.copyWith(descriptionEn: val));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
