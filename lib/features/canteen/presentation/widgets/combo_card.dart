import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_cached_image.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import '../../domain/entities/canteen_combo_entity.dart';

class ComboCard extends StatelessWidget {
  final CanteenComboEntity combo;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleActive;

  const ComboCard({
    super.key,
    required this.combo,
    this.canManage = false,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: combo.isActive
              ? colors.border
              : colors.border.withValues(alpha: 0.4),
        ),
        boxShadow: colors.cardShadow,
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Image + Title + Actions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child:
                    combo.imageUrl != null &&
                        (combo.imageUrl?.isNotEmpty ?? false)
                    ? AppCachedImage(
                        imageUrl: combo.imageUrl ?? '',
                        width: 60.w,
                        height: 60.w,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 60.w,
                        height: 60.w,
                        color: colors.accentSoft,
                        child: Icon(
                          Icons.fastfood_rounded,
                          color: colors.accent,
                          size: 28.r,
                        ),
                      ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppText.subHeading(
                            combo.nameAr,
                            fontSize: 15.sp,
                            color: colors.ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Active Switch
                        Switch(
                          value: combo.isActive,
                          activeThumbColor: AppColorTokens.of(context).success,
                          inactiveThumbColor: AppColorTokens.of(context).danger,
                          onChanged: canManage
                              ? (val) async {
                                  if (!val) {
                                    final ok = await AppDialog.confirm(
                                      context: context,
                                      title: AppStrings.inactive,
                                      message: AppStrings.confirmDeactivateItem,
                                      confirmText: AppStrings.inactive,
                                      confirmColor: AppColorTokens.of(
                                        context,
                                      ).danger,
                                    );
                                    if (!context.mounted || ok != true) return;
                                  }
                                  onToggleActive(val);
                                }
                              : null,
                        ),
                      ],
                    ),
                    if (combo.nameEn != null &&
                        (combo.nameEn?.isNotEmpty ?? false)) ...[
                      SizedBox(height: 2.h),
                      AppText.body(
                        combo.nameEn ?? '',
                        fontSize: 12.sp,
                        color: colors.inkSecondary,
                      ),
                    ],
                    if (combo.descriptionAr != null &&
                        (combo.descriptionAr?.isNotEmpty ?? false)) ...[
                      SizedBox(height: 4.h),
                      AppText.body(
                        combo.descriptionAr ?? '',
                        fontSize: 11.sp,
                        color: colors.inkMuted,
                        maxLines: 2,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Price & Savings Row
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: AppText.subHeading(
                  '${combo.price.toStringAsFixed(0)} ${AppStrings.egp}',
                  fontSize: 14.sp,
                  color: colors.accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8.w),
              if (combo.separateItemsTotal > combo.price) ...[
                Text(
                  '${combo.separateItemsTotal.toStringAsFixed(0)} ${AppStrings.egp}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: colors.inkMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: AppText.body(
                    'combo_savings_label'.tr(
                      args: [
                        (combo.savings.toStringAsFixed(0)).toString(),
                        (AppStrings.egp).toString(),
                      ],
                    ),
                    fontSize: 11.sp,
                    color: colors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const Spacer(),
              if (combo.profitMargin != null)
                AppText.body(
                  'combo_margin_label'.tr(
                    args: [
                      ((combo.profitMargin ?? 0).toStringAsFixed(0)).toString(),
                      (AppStrings.egp).toString(),
                    ],
                  ),
                  fontSize: 11.sp,
                  color: colors.warning,
                  fontWeight: FontWeight.w500,
                ),
            ],
          ),
          SizedBox(height: 12.h),

          // Components Preview List
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: combo.items.map((item) {
              final itemName =
                  item.extraNameAr ?? item.extraNameEn ?? AppStrings.item;
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: colors.surfaceSunken,
                  borderRadius: BorderRadius.circular(6.r),
                  border: Border.all(color: colors.border),
                ),
                child: AppText.body(
                  '${item.quantity}x $itemName',
                  fontSize: 11.sp,
                  color: colors.inkSecondary,
                  fontWeight: FontWeight.w500,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 12.h),

          Divider(color: colors.border, height: 1.h),
          SizedBox(height: 8.h),

          // Action Buttons Footer
          if (canManage)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: colors.inkSecondary),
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
                      message: 'delete_combo_confirmation'.tr(),
                      confirmColor: colors.danger,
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
    );
  }
}
