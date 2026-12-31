import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../domain/entities/pricing_rule_entity.dart';
import '../pricing_state.dart';

class PricingGroupedRulesList extends StatelessWidget {
  final List<PricingRuleEntity> rules;
  final PricingGroupBy groupBy;
  final Function(PricingRuleEntity rule) onEdit;
  final Function(PricingRuleEntity rule) onDelete;

  const PricingGroupedRulesList({
    super.key,
    required this.rules,
    required this.groupBy,
    required this.onEdit,
    required this.onDelete,
  });

  String _getGroupTitle(PricingRuleEntity rule) {
    switch (groupBy) {
      case PricingGroupBy.lounge:
        return 'pricing_entire_lounge'.tr();
      case PricingGroupBy.spaceType:
        return rule.spaceTypeId?.isNotEmpty == true
            ? 'pricing_space_type_scope'.tr(
                args: [(rule.spaceTypeId).toString()],
              )
            : 'pricing_all_spaces'.tr();
      case PricingGroupBy.room:
        return rule.roomId?.isNotEmpty == true
            ? 'pricing_room_scope'.tr(args: [(rule.roomId).toString()])
            : 'pricing_all_rooms'.tr();
    }
  }

  Widget _buildStatusChip(BuildContext context, PricingRuleStatus status) {
    Color color;
    String label;

    switch (status) {
      case PricingRuleStatus.active:
        color = AppColorTokens.of(context).success;
        label = AppStrings.activeStatus;
        break;
      case PricingRuleStatus.scheduled:
        color = AppColorTokens.of(context).warning;
        label = AppStrings.scheduledStatus;
        break;
      case PricingRuleStatus.expired:
        color = AppColorTokens.of(context).ink2;
        label = AppStrings.expiredStatus;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (rules.isEmpty) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(24.r),
          decoration: BoxDecoration(
            color: AppColorTokens.of(context).surface,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColorTokens.of(context).border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.style_outlined,
                size: 48.r,
                color: AppColorTokens.of(context).ink2,
              ),
              SizedBox(height: 12.h),
              Text(
                'pricing_rules_empty'.tr(),
                style: TextStyle(
                  color: AppColorTokens.of(context).ink,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Group rules
    final Map<String, List<PricingRuleEntity>> groupedMap = {};
    for (final rule in rules) {
      final groupKey = _getGroupTitle(rule);
      groupedMap.putIfAbsent(groupKey, () => []).add(rule);
    }

    return ListView.builder(
      itemCount: groupedMap.keys.length,
      itemBuilder: (context, index) {
        final groupKey = groupedMap.keys.elementAt(index);
        final groupRules = groupedMap[groupKey] ?? const <PricingRuleEntity>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                children: [
                  Icon(
                    Icons.folder_open_rounded,
                    size: 18.r,
                    color: AppColorTokens.of(context).accentInk,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      groupKey,
                      style: TextStyle(
                        color: AppColorTokens.of(context).accentInk,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: groupRules.length,
              separatorBuilder: (ctx, i) => SizedBox(height: 8.h),
              itemBuilder: (ctx, i) {
                final rule = groupRules[i];
                return Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColorTokens.of(context).surface,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppColorTokens.of(context).border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              children: [
                                Text(
                                  context.locale.languageCode == 'en' &&
                                          rule.nameEn.isNotEmpty
                                      ? rule.nameEn
                                      : rule.nameAr,
                                  style: TextStyle(
                                    color: AppColorTokens.of(context).ink,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                _buildStatusChip(context, rule.status),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'pricing_rule_summary'.tr(
                                args: [
                                  (rule.startTime).toString(),
                                  (rule.endTime).toString(),
                                  (rule.adjustmentValue).toString(),
                                  (rule.adjustmentType).toString(),
                                ],
                              ),
                              style: TextStyle(
                                color: AppColorTokens.of(context).ink2,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 18.r,
                          color: AppColorTokens.of(context).accentInk,
                        ),
                        onPressed: () => onEdit(rule),
                      ),
                      AppButton(
                        text: AppStrings.delete,
                        variant: AppButtonVariant.danger,
                        onPressed: () => onDelete(rule),
                      ),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: 16.h),
          ],
        );
      },
    );
  }
}
