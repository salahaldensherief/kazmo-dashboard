import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import '../../../domain/entities/lounge_comparison_entity.dart';

class LoungeComparisonWidget extends StatelessWidget {
  final List<LoungeComparisonEntity> comparisons;

  const LoungeComparisonWidget({super.key, required this.comparisons});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (comparisons.isEmpty) {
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
                Icons.store_mall_directory_outlined,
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
                Icons.compare_arrows_rounded,
                color: AppColorTokens.of(context).accentInk,
                size: 22.r,
              ),
              SizedBox(width: 8.w),
              AppText.heading(
                AppStrings.loungeComparisonTitle,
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
              columnSpacing: 20.w,
              columns: [
                DataColumn(
                  label: Text(
                    AppStrings.loungeName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.comparisonTotalShiftsCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.comparisonOpenNowCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.comparisonTotalSalesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.comparisonTotalExpensesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.comparisonTotalDifferencesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.comparisonAvgShiftSalesCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
                DataColumn(
                  label: Text(
                    AppStrings.comparisonPendingApprovalCol,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColorTokens.of(context).ink,
                    ),
                  ),
                ),
              ],
              rows: comparisons.map((c) {
                final isHealthy = c.totalDifference >= 0;
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        c.loungeName,
                        style: TextStyle(
                          color: AppColorTokens.of(context).ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        c.shiftCount.toString(),
                        style: TextStyle(color: AppColorTokens.of(context).ink),
                      ),
                    ),
                    DataCell(
                      Text(
                        c.openShiftCount.toString(),
                        style: TextStyle(
                          color: AppColorTokens.of(context).success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${c.totalSales.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(
                          color: AppColorTokens.of(context).accentInk,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${c.totalExpenses.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(color: AppColorTokens.of(context).danger),
                      ),
                    ),
                    DataCell(
                      Text(
                        '${c.totalDifference.toStringAsFixed(0)} ${AppStrings.egp}',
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
                        '${c.averageShiftSales.toStringAsFixed(0)} ${AppStrings.egp}',
                        style: TextStyle(color: AppColorTokens.of(context).ink),
                      ),
                    ),
                    DataCell(
                      Text(
                        c.pendingApprovalCount.toString(),
                        style: TextStyle(color: AppColorTokens.of(context).warning),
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
