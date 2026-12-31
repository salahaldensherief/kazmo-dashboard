import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import '../../../domain/entities/shift_entity.dart';

class ShiftFinancialSummaryTab extends StatelessWidget {
  final ShiftEntity shift;

  const ShiftFinancialSummaryTab({super.key, required this.shift});

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surfaceSubtle,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColorTokens.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppText.body(
            label,
            color: AppColorTokens.of(context).ink2,
            fontSize: 11.sp,
          ),
          SizedBox(height: 4.h),
          AppText.body(
            value,
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (!shift.financialsVisible) {
      final colors = AppColorTokens.of(context);
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          padding: const EdgeInsets.all(AppSpacingTokens.s16),
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadiusTokens.cardBorderRadius,
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.visibility_off_outlined,
                color: colors.ink2,
                size: AppSpacingTokens.s32,
              ),
              const SizedBox(height: AppSpacingTokens.s12),
              AppText.body(
                AppStrings.shiftFinancialsWithheld,
                color: colors.ink2,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final actualCash = shift.actualCash;
    final hasVariance =
        shift.discrepancy != null ||
        (actualCash != null && shift.expectedCash != null);
    final discrepancy = shift.calculatedDiscrepancy;
    final isHealthy = discrepancy >= 0;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final gap = 12.w;
              final columns = constraints.maxWidth >= 760
                  ? 4
                  : constraints.maxWidth >= 340
                  ? 2
                  : 1;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * gap) / columns;
              final items = <Widget>[
                _buildSummaryItem(
                  context,
                  AppStrings.startingCash,
                  '${shift.startingCash.toStringAsFixed(2)} ${AppStrings.egp}',
                  AppColorTokens.of(context).ink,
                ),
                _buildSummaryItem(
                  context,
                  AppStrings.cashRevenueTitle,
                  '${(shift.cashRevenue ?? 0).toStringAsFixed(2)} ${AppStrings.egp}',
                  AppColorTokens.of(context).success,
                ),
                _buildSummaryItem(
                  context,
                  AppStrings.digitalRevenueTitle,
                  '${(shift.digitalRevenue ?? 0).toStringAsFixed(2)} ${AppStrings.egp}',
                  AppColorTokens.of(context).warning,
                ),
                _buildSummaryItem(
                  context,
                  AppStrings.totalSales,
                  '${shift.totalRevenue.toStringAsFixed(2)} ${AppStrings.egp}',
                  AppColorTokens.of(context).accentInk,
                ),
                _buildSummaryItem(
                  context,
                  AppStrings.expensesAndDrops,
                  '${(shift.expensesTotal ?? 0).toStringAsFixed(2)} ${AppStrings.egp}',
                  AppColorTokens.of(context).danger,
                ),
                _buildSummaryItem(
                  context,
                  AppStrings.expectedCashDrawer,
                  '${shift.calculatedExpectedCash.toStringAsFixed(2)} ${AppStrings.egp}',
                  AppColorTokens.of(context).accentInk,
                ),
                _buildSummaryItem(
                  context,
                  AppStrings.actualCashCounted,
                  actualCash != null
                      ? '${actualCash.toStringAsFixed(2)} ${AppStrings.egp}'
                      : AppStrings.notClosedYet,
                  AppColorTokens.of(context).ink,
                ),
                _buildSummaryItem(
                  context,
                  AppStrings.financialDiscrepancy,
                  !hasVariance
                      ? AppStrings.notAvailable
                      : '${discrepancy.toStringAsFixed(2)} ${AppStrings.egp}',
                  !hasVariance
                      ? AppColorTokens.of(context).ink2
                      : isHealthy
                      ? AppColorTokens.of(context).success
                      : AppColorTokens.of(context).danger,
                ),
              ];
              return Wrap(
                spacing: gap,
                runSpacing: 12.h,
                children: [
                  for (final item in items)
                    SizedBox(width: itemWidth, child: item),
                ],
              );
            },
          ),
          if (hasVariance) ...[
            SizedBox(height: 20.h),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color:
                    (isHealthy
                            ? AppColorTokens.of(context).success
                            : AppColorTokens.of(context).danger)
                        .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isHealthy
                      ? AppColorTokens.of(context).success
                      : AppColorTokens.of(context).danger,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isHealthy
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: isHealthy
                        ? AppColorTokens.of(context).success
                        : AppColorTokens.of(context).danger,
                    size: 28.r,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.body(
                          isHealthy
                              ? AppStrings.healthyFinancialStatus
                              : AppStrings.deficitWarningStatus,
                          fontWeight: FontWeight.bold,
                          color: isHealthy
                              ? AppColorTokens.of(context).success
                              : AppColorTokens.of(context).danger,
                        ),
                        SizedBox(height: 2.h),
                        AppText.body(
                          AppStrings.discrepancyValue(
                            '${discrepancy.toStringAsFixed(2)} ${AppStrings.egp}',
                          ),
                          fontSize: 12.sp,
                          color: AppColorTokens.of(context).ink2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 16.h),
          if (shift.notes case final notes? when notes.isNotEmpty) ...[
            AppText.body(
              AppStrings.cashierNotesTitle,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 4.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColorTokens.of(context).surfaceSubtle,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: AppText.body(
                notes,
                color: AppColorTokens.of(context).ink2,
              ),
            ),
            SizedBox(height: 12.h),
          ],
          if (shift.managerNotes case final managerNotes?
              when managerNotes.isNotEmpty) ...[
            AppText.body(
              AppStrings.approvedManagerNotesTitle,
              fontWeight: FontWeight.bold,
            ),
            SizedBox(height: 4.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColorTokens.of(context).surfaceSubtle,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: AppText.body(
                managerNotes,
                color: AppColorTokens.of(context).ink2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
