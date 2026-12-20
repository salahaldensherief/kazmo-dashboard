import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import '../../../domain/entities/cashier_performance_entity.dart';

class CashierPerformanceWidget extends StatelessWidget {
  final List<CashierPerformanceEntity> performances;

  const CashierPerformanceWidget({super.key, required this.performances});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (performances.isEmpty) {
      return Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: AppColorTokens.of(context).surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColorTokens.of(context).border),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.badge_outlined,
                size: 40.r,
                color: AppColorTokens.of(context).ink2,
              ),
              SizedBox(height: 8.h),
              AppText.body(
                AppStrings.noDataFound,
                color: AppColorTokens.of(context).ink2,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorTokens.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_pin_rounded,
                color: AppColorTokens.of(context).accentInk,
                size: 22.r,
              ),
              SizedBox(width: 8.w),
              AppText.heading(
                AppStrings.cashierPerformanceTitle,
                fontSize: 16.sp,
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                AppColorTokens.of(context).surfaceSubtle,
              ),
              columnSpacing: 16.w,
              columns: [
                DataColumn(
                  label: Text(
                    AppStrings.cashier,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierShiftCountCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierClosedCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierApprovedCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierTotalSalesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierCashSalesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierDigitalSalesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierExpensesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierDiscrepancyCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.cashierAvgSalesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
              ],
              rows: performances.map((p) {
                final isHealthy = p.totalDifference >= 0;
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        p.cashierName,
                        style: TextStyle(
                          color: AppColorTokens.of(context).ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        p.shiftCount.toString(),
                        style: TextStyle(color: AppColorTokens.of(context).ink),
                      ),
                    ),
                    DataCell(
                      Text(
                        p.closedShiftCount.toString(),
                        style: TextStyle(color: AppColorTokens.of(context).ink2),
                      ),
                    ),
                    DataCell(
                      Text(
                        p.approvedShiftCount.toString(),
                        style: TextStyle(color: AppColorTokens.of(context).success),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${p.totalSales.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(
                          color: AppColorTokens.of(context).accentInk,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${p.cashSales.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(color: AppColorTokens.of(context).success),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${p.digitalSales.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(color: AppColorTokens.of(context).warning),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${p.totalExpenses.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(color: AppColorTokens.of(context).danger),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${p.totalDifference.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(
                          color: isHealthy
                              ? AppColorTokens.of(context).success
                              : AppColorTokens.of(context).danger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${p.averageShiftSales.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(color: AppColorTokens.of(context).ink),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
