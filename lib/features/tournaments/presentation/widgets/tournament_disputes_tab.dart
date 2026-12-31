import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../domain/entities/tournament_match_entity.dart';

class TournamentDisputesTab extends StatelessWidget {
  final List<TournamentMatchEntity> disputedMatches;
  final ValueChanged<TournamentMatchEntity> onResolveDispute;

  const TournamentDisputesTab({
    super.key,
    required this.disputedMatches,
    required this.onResolveDispute,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    if (disputedMatches.isEmpty) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(32.r),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 48,
                color: tokens.success,
              ),
              SizedBox(height: 12.h),
              Text(
                AppStrings.noPendingDisputes,
                style: TextStyle(
                  color: tokens.ink,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: disputedMatches.length,
      itemBuilder: (context, index) {
        final m = disputedMatches[index];
        final matchLabel = 'tournament_match_number'.tr(
          args: ['${m.matchNumber}'],
        );
        return Card(
          color: tokens.danger.withAlpha(20),
          margin: EdgeInsets.only(bottom: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
            side: BorderSide(color: tokens.danger),
          ),
          child: ListTile(
            title: Text(
              '${AppStrings.roundLabel} ${m.round} — $matchLabel',
              style: TextStyle(
                color: tokens.danger,
                fontWeight: FontWeight.bold,
                fontSize: 15.sp,
              ),
            ),
            subtitle: Text(
              '${m.player1Name ?? AppStrings.tbdSlot} ${AppStrings.vs} ${m.player2Name ?? AppStrings.tbdSlot}\n${m.disputeReason ?? ""}',
              style: TextStyle(color: tokens.ink, fontSize: 13.sp),
            ),
            trailing: AppButton(
              text: AppStrings.resolveDispute,
              variant: AppButtonVariant.danger,
              onPressed: () => onResolveDispute(m),
            ),
          ),
        );
      },
    );
  }
}
