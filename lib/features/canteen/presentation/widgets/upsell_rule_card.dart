import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import '../../domain/entities/upsell_conversion_entity.dart';
import '../../domain/entities/upsell_rule_entity.dart';

class UpsellRuleCard extends StatelessWidget {
  final UpsellRuleEntity rule;
  final bool canManage;
  final UpsellConversionEntity? conversion;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleActive;

  const UpsellRuleCard({
    super.key,
    required this.rule,
    this.canManage = false,
    this.conversion,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
  });

  String _formatTriggerDescription() {
    switch (rule.triggerType) {
      case 'session_minutes_elapsed':
        final minutes = rule.triggerParams['minutes'] ?? 45;
        return 'upsell_after_minutes'.tr(args: [(minutes).toString()]);
      case 'cart_contains_category':
        final cat = rule.triggerParams['category'] ?? 'سناكس';
        return 'upsell_when_category_in_basket'.tr(args: [(cat).toString()]);
      case 'session_start':
        return 'upsell_at_session_start'.tr();
      case 'time_of_day':
        final start = rule.triggerParams['start_time'] ?? '18:00';
        final end = rule.triggerParams['end_time'] ?? '23:00';
        return 'upsell_during_hours'.tr(
          args: [(start).toString(), (end).toString()],
        );
      default:
        return rule.triggerType;
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final impressions = conversion?.impressions ?? 0;
    final conversionsCount = conversion?.conversions ?? 0;
    final conversionRate = conversion?.conversionRatePercent ?? 0.0;
    final revenue = conversion?.revenueGenerated ?? 0.0;

    final targetName =
        rule.suggestedNameAr ?? rule.suggestedNameEn ?? AppStrings.item;

    return Container(
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: rule.isActive
              ? AppColorTokens.of(context).border
              : AppColorTokens.of(context).border.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorTokens.of(context).scrim.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Trigger Type & Active Toggle
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColorTokens.of(
                    context,
                  ).accentInk.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 14.r,
                      color: AppColorTokens.of(context).accentInk,
                    ),
                    SizedBox(width: AppSpacingTokens.s4.w),
                    AppText.body(
                      _formatTriggerDescription(),
                      fontSize: 12.sp,
                      color: AppColorTokens.of(context).accentInk,
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Switch(
                value: rule.isActive,
                activeThumbColor: AppColorTokens.of(context).success,
                inactiveThumbColor: AppColorTokens.of(context).danger,
                onChanged: canManage
                    ? (val) async {
                        if (!val) {
                          final ok = await AppDialog.confirm(
                            context: context,
                            title: AppStrings.inactive,
                            message: '${AppStrings.inactive}?',
                            confirmText: AppStrings.inactive,
                            confirmColor: AppColorTokens.of(context).danger,
                          );
                          if (!context.mounted || ok != true) return;
                        }
                        onToggleActive(val);
                      }
                    : null,
              ),
            ],
          ),
          SizedBox(height: AppSpacingTokens.s12.h),

          // Suggested Target (Extra or Combo)
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: rule.isCombo
                      ? AppColorTokens.of(
                          context,
                        ).accent.withValues(alpha: 0.15)
                      : AppColorTokens.of(
                          context,
                        ).accentInk.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: AppText.body(
                  rule.isCombo
                      ? AppStrings.combosTab
                      : AppStrings.singleItemsTab,
                  fontSize: 11.sp,
                  color: rule.isCombo
                      ? AppColorTokens.of(context).accent
                      : AppColorTokens.of(context).accentInk,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: AppSpacingTokens.s8.w),
              Expanded(
                child: AppText.subHeading(
                  'upsell_suggests_label'.tr(args: [(targetName).toString()]),
                  fontSize: 14.sp,
                  color: AppColorTokens.of(context).ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (rule.discountPercent != null &&
                  (rule.discountPercent ?? 0) > 0)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppColorTokens.of(
                      context,
                    ).success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: AppText.body(
                    'discount_percent_value'.tr(
                      args: [
                        ((rule.discountPercent ?? 0).toStringAsFixed(
                          0,
                        )).toString(),
                      ],
                    ),
                    fontSize: 11.sp,
                    color: AppColorTokens.of(context).success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          SizedBox(height: 14.h),

          // Conversion Analytics Metrics Card
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppColorTokens.of(context).surfaceSubtle,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: AppColorTokens.of(context).border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _buildMetricColumn(
                    context,
                    AppStrings.impressionsCount,
                    '$impressions',
                    AppColorTokens.of(context).ink2,
                  ),
                ),
                Container(
                  width: 1.w,
                  height: 28.h,
                  color: AppColorTokens.of(context).border,
                ),
                Expanded(
                  child: _buildMetricColumn(
                    context,
                    AppStrings.conversionsCount,
                    '$conversionsCount',
                    AppColorTokens.of(context).success,
                  ),
                ),
                Container(
                  width: 1.w,
                  height: 28.h,
                  color: AppColorTokens.of(context).border,
                ),
                Expanded(
                  child: _buildMetricColumn(
                    context,
                    AppStrings.conversionRate,
                    '${conversionRate.toStringAsFixed(1)}%',
                    AppColorTokens.of(context).accent,
                  ),
                ),
                Container(
                  width: 1.w,
                  height: 28.h,
                  color: AppColorTokens.of(context).border,
                ),
                Expanded(
                  child: _buildMetricColumn(
                    context,
                    AppStrings.revenueGenerated,
                    '${revenue.toStringAsFixed(0)} ${AppStrings.egp}',
                    AppColorTokens.of(context).warning,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          Divider(color: AppColorTokens.of(context).border, height: 1.h),
          SizedBox(height: 6.h),

          // Card Footer Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: AppText.body(
                  'upsell_priority_limits'.tr(
                    args: [
                      (AppStrings.priority).toString(),
                      (rule.priority).toString(),
                      (rule.maxImpressionsPerBooking).toString(),
                    ],
                  ),
                  fontSize: 11.sp,
                  color: AppColorTokens.of(context).inkMuted,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (canManage)
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.edit_outlined,
                        color: AppColorTokens.of(context).ink2,
                      ),
                      tooltip: AppStrings.edit,
                      onPressed: onEdit,
                    ),
                    AppButton(
                      icon: Icons.delete_outline,
                      text: AppStrings.delete,
                      variant: AppButtonVariant.danger,
                      onPressed: () async {
                        final confirmed = await AppDialog.confirm(
                          context: context,
                          title: AppStrings.delete,
                          message: 'delete_upsell_rule_confirmation'.tr(),
                          confirmColor: AppColorTokens.of(context).danger,
                        );
                        if (context.mounted && confirmed == true) {
                          onDelete();
                        }
                      },
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricColumn(
    BuildContext context,
    String label,
    String value,
    Color valueColor,
  ) {
    return Column(
      children: [
        AppText.body(
          label,
          fontSize: 10.sp,
          color: AppColorTokens.of(context).inkMuted,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 2.h),
        AppText.body(
          value,
          fontSize: 12.sp,
          color: valueColor,
          fontWeight: FontWeight.bold,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
