import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import '../../../domain/entities/shift_entity.dart';

class ShiftSummaryModal extends StatelessWidget {
  final ShiftEntity shift;
  final VoidCallback onFinish;

  const ShiftSummaryModal({
    super.key,
    required this.shift,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final discrepancy = shift.discrepancy;
    String amount(num? value) => value == null
        ? AppStrings.notAvailable
        : '${value.toStringAsFixed(2)} ${AppStrings.egp}';
    return AppDialog(
      title: AppStrings.zReport,
      icon: Icons.receipt_long_outlined,
      maxWidth: 440.w,
      actions: [
        AppButton(text: AppStrings.logoutAfterClose, onPressed: onFinish),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRow(
            context,
            AppStrings.cashier,
            shift.cashierName ?? AppStrings.notAvailable,
          ),
          _buildRow(
            context,
            AppStrings.startTimeLabel,
            DateFormat('yyyy-MM-dd hh:mm a').format(shift.startTime),
          ),
          Divider(color: AppColorTokens.of(context).border),
          if (shift.financialsVisible) ...[
            _buildRow(
              context,
              AppStrings.startingCash,
              '${shift.startingCash.toStringAsFixed(2)} ${AppStrings.egp}',
            ),
            _buildRow(
              context,
              AppStrings.cashRevenue,
              amount(shift.cashRevenue),
            ),
            _buildRow(
              context,
              AppStrings.digitalRevenue,
              amount(shift.digitalRevenue),
              isInfo: true,
            ),
            Divider(color: AppColorTokens.of(context).border),
            _buildRow(
              context,
              AppStrings.expectedCash,
              amount(shift.expectedCash),
              isBold: true,
            ),
          ] else
            Text(AppStrings.shiftFinancialsWithheld),
          _buildRow(
            context,
            AppStrings.actualCash,
            amount(shift.actualCash),
            isBold: true,
          ),
          Divider(color: AppColorTokens.of(context).border),
          if (shift.financialsVisible && discrepancy != null)
            _buildDiscrepancyRow(context, discrepancy),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
    bool isInfo = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColorTokens.of(context).ink2,
              fontSize: 14.sp,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isInfo
                  ? AppColorTokens.of(context).accentInk
                  : AppColorTokens.of(context).ink,
              fontSize: 14.sp,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscrepancyRow(BuildContext context, double val) {
    final color = val == 0
        ? AppColorTokens.of(context).success
        : (val < 0
              ? AppColorTokens.of(context).danger
              : AppColorTokens.of(context).warning);
    final statusText = val == 0
        ? AppStrings.matched
        : (val < 0 ? AppStrings.deficit : AppStrings.surplus);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 4,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.discrepancy,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                Text(
                  statusText,
                  style: TextStyle(color: color, fontSize: 12.sp),
                ),
              ],
            ),
            Text(
              '${val.toStringAsFixed(2)} ${AppStrings.egp}',
              style: TextStyle(
                color: color,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
