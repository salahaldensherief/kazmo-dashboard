import 'package:easy_localization/easy_localization.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';

class PayoutStatusBadge extends StatelessWidget {
  final String status;

  const PayoutStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    switch (status) {
      case 'pending':
        return StatusBadge.warning(AppStrings.pending);
      case 'approved':
        return StatusBadge.info(AppStrings.approved);
      case 'processing':
        return StatusBadge(text: AppStrings.inProgress, color: tokens.purple);
      case 'paid':
        return StatusBadge.success(AppStrings.paid);
      case 'failed':
        return StatusBadge.danger(AppStrings.actionFailed);
      case 'cancelled':
        return StatusBadge.neutral(AppStrings.cancelled);
      case 'reversed':
        return StatusBadge(
          text: AppStrings.payoutReversed,
          color: tokens.warning,
        );
      case 'needs_review':
        return StatusBadge.danger(AppStrings.needsAttention);
      default:
        return StatusBadge(text: status.toUpperCase(), color: tokens.ink);
    }
  }
}
