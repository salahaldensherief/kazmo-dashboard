import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/data_table_widget.dart';
import '../../../../art_core/widgets/app_text.dart';
import '../../../../art_core/widgets/status_badge.dart';

import '../../domain/entities/referral_entity.dart';

class ReferralsTab extends StatelessWidget {
  final List<ReferralEntity> referrals;

  const ReferralsTab({super.key, required this.referrals});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (referrals.isEmpty) {
      return _buildEmptyState(context);
    }

    return SingleChildScrollView(
      child: DataTableWidget(
        columns: [
          AppStrings.inviter,
          AppStrings.invitee,
          AppStrings.referralDate,
          AppStrings.referralStatus,
          AppStrings.rewardIssued,
          AppStrings.inviterPoints,
          AppStrings.inviteePoints,
        ],
        rows: referrals.map((ref) {
          final date = ref.createdAt;
          final formattedDate = date != null
              ? DateFormat('yyyy-MM-dd hh:mm a').format(date)
              : '--';

          final isCompleted = ref.status == 'completed';

          return DataRow(
            cells: [
              DataCell(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.body(ref.inviterName, fontWeight: FontWeight.bold),
                    AppText.body(
                      ref.inviterEmail,
                      fontSize: 12.sp,
                      color: AppColorTokens.of(context).ink2,
                    ),
                  ],
                ),
              ),
              DataCell(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.body(ref.inviteeName, fontWeight: FontWeight.bold),
                    AppText.body(
                      ref.inviteeEmail,
                      fontSize: 12.sp,
                      color: AppColorTokens.of(context).ink2,
                    ),
                  ],
                ),
              ),
              DataCell(AppText.body(formattedDate, fontSize: 13.sp)),
              DataCell(
                StatusBadge(
                  text: isCompleted ? AppStrings.completed : AppStrings.pending,
                  color: isCompleted
                      ? AppColorTokens.of(context).success
                      : AppColorTokens.of(context).warning,
                ),
              ),
              DataCell(
                StatusBadge(
                  text: ref.rewardIssued
                      ? AppStrings.rewardIssuedYes
                      : AppStrings.rewardIssuedNo,
                  color: ref.rewardIssued
                      ? AppColorTokens.of(context).accentInk
                      : AppColorTokens.of(context).ink2,
                ),
              ),
              DataCell(
                AppText.body(
                  ref.inviterPoints == null
                      ? '—'
                      : '+${ref.inviterPoints} ${AppStrings.pointsUnit}',
                  color: AppColorTokens.of(context).success,
                  fontWeight: FontWeight.bold,
                ),
              ),
              DataCell(
                AppText.body(
                  ref.inviteePoints == null
                      ? '—'
                      : '+${ref.inviteePoints} ${AppStrings.pointsUnit}',
                  color: AppColorTokens.of(context).accentInk,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            color: AppColorTokens.of(context).ink2,
            size: 64.r,
          ),
          SizedBox(height: 16.h),
          AppText.body(AppStrings.noResultsMatching, fontSize: 18.sp),
        ],
      ),
    );
  }
}
