import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_dialog.dart';

class PayoutDetailsDialog extends StatelessWidget {
  final Map<String, dynamic> details;

  const PayoutDetailsDialog({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final payout = details['payout'] as Map<String, dynamic>? ?? {};
    final reconciliation =
        details['reconciliation'] as Map<String, dynamic>? ?? {};

    return AppDialog(
      title: AppStrings.payoutDetailsAndReconciliation,
      maxWidth: 500.w,
      actions: [
        AppButton(
          text: AppStrings.close,
          backgroundColor: AppColorTokens.of(context).surfaceSubtle,
          foregroundColor: AppColorTokens.of(context).ink,
          onPressed: () => Navigator.pop(context),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${AppStrings.status}: ${payout['status'] ?? '-'}',
            style: TextStyle(
              color: AppColorTokens.of(context).ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${AppStrings.totalAmount}: \$${payout['total_amount'] ?? payout['amount'] ?? '0.00'}',
            style: TextStyle(color: AppColorTokens.of(context).success),
          ),
          Text(
            '${AppStrings.period}: ${payout['period_start'] ?? '-'} to ${payout['period_end'] ?? '-'}',
            style: TextStyle(color: AppColorTokens.of(context).ink2),
          ),
          if (payout['transfer_reference'] != null)
            Text(
              '${AppStrings.transferRef}: ${payout['transfer_reference']} (${payout['transfer_method'] ?? '-'})',
              style: TextStyle(color: AppColorTokens.of(context).ink2),
            ),
          SizedBox(height: 16.h),
          Text(
            AppStrings.reconciliationSummary,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColorTokens.of(context).ink,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '${AppStrings.totalPayments} ${reconciliation['payment_count'] ?? 0}',
            style: TextStyle(color: AppColorTokens.of(context).ink2),
          ),
          Text(
            '${AppStrings.completedCount} ${reconciliation['completed_count'] ?? 0}',
            style: TextStyle(color: AppColorTokens.of(context).ink2),
          ),
          Text(
            '${AppStrings.calculatedNet} \$${reconciliation['calculated_net'] ?? 0}',
            style: TextStyle(color: AppColorTokens.of(context).ink2),
          ),
          Text(
            '${AppStrings.difference} \$${reconciliation['difference'] ?? 0}',
            style: TextStyle(color: AppColorTokens.of(context).ink2),
          ),
        ],
      ),
    );
  }
}
