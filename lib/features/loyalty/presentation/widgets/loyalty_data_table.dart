import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import '../../../marketing/domain/entities/redemption_option_entity.dart';
import '../cubit/loyalty_cubit.dart';

class LoyaltyDataTable extends StatelessWidget {
  final List<RedemptionOptionEntity> options;
  final LoyaltyCubit cubit;
  final Function(RedemptionOptionEntity) onEdit;

  const LoyaltyDataTable({
    super.key,
    required this.options,
    required this.cubit,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return DataTableWidget(
      columns: [
        AppStrings.nameEn,
        AppStrings.pointsCost,
        AppStrings.revenue, // Or a better string for reward
        AppStrings.status,
        AppStrings.actions,
      ],
      rows: options
          .map(
            (opt) => DataRow(
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText.body(
                        opt.titleEn,
                        color: AppColorTokens.of(context).ink,
                        fontWeight: FontWeight.bold,
                      ),
                      AppText.body(
                        opt.titleAr,
                        color: AppColorTokens.of(context).ink2,
                        fontSize: 11.sp,
                      ),
                    ],
                  ),
                ),
                DataCell(AppText.body(opt.pointsCost.toString())),
                DataCell(
                  AppText.body(
                    opt.rewardType == 'discount_fixed'
                        ? "${opt.rewardValue.toStringAsFixed(0)} ${AppStrings.egp} Off"
                        : "Free Hour",
                    color: AppColorTokens.of(context).accentInk,
                  ),
                ),
                DataCell(
                  opt.isActive
                      ? StatusBadge.success(AppStrings.active.toUpperCase())
                      : StatusBadge.danger(AppStrings.inactive.toUpperCase()),
                ),
                DataCell(
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.edit_outlined,
                          color: AppColorTokens.of(context).ink2,
                          size: 20,
                        ),
                        onPressed: () => onEdit(opt),
                      ),
                      AppButton(
                        text: opt.isActive
                            ? AppStrings.inactive
                            : AppStrings.active,
                        variant: opt.isActive
                            ? AppButtonVariant.danger
                            : AppButtonVariant.success,
                        onPressed: () async {
                          final val = !opt.isActive;
                          if (!val) {
                            final ok = await AppDialog.confirm(
                              context: context,
                              title: AppStrings.inactive,
                              message: AppStrings.confirmDeactivateReward,
                              confirmText: AppStrings.inactive,
                              confirmColor: AppColorTokens.of(context).danger,
                            );
                            if (!context.mounted || ok != true) return;
                          }
                          if (!cubit.isClosed) {
                            await cubit.toggleOptionStatus(opt.id, val);
                          }
                        },
                      ),
                      AppButton(
                        text: AppStrings.delete,
                        variant: AppButtonVariant.danger,
                        onPressed: () => _confirmDelete(context, opt),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }

  void _confirmDelete(BuildContext context, RedemptionOptionEntity option) {
    showDialog(
      context: context,
      builder: (diagContext) => AppDialog(
        title: AppStrings.deleteConfirmation,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(diagContext),
          ),
          AppButton(
            text: AppStrings.delete,
            variant: AppButtonVariant.danger,
            onPressed: () {
              cubit.deleteOption(option.id);
              Navigator.pop(diagContext);
            },
          ),
        ],
        child: Text('${AppStrings.deleteWarning} "${option.titleEn}"?'),
      ),
    );
  }
}
