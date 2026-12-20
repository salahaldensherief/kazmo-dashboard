import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/section_container.dart';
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
    if (disputedMatches.isEmpty) {
      return SectionContainer(
        title: AppStrings.disputesRoom,
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 48,
                  color: AppColorTokens.of(context).success,
                ),
                SizedBox(height: 12.h),
                Text(
                  AppStrings.disputesRoom,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      itemCount: disputedMatches.length,
      itemBuilder: (context, index) {
        final m = disputedMatches[index];
        return Card(
          color: AppColorTokens.of(context).danger.withAlpha(20),
          margin: EdgeInsets.only(bottom: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
            side: BorderSide(color: AppColorTokens.of(context).danger),
          ),
          child: ListTile(
            title: Text(
              '${AppStrings.disputesRoom} #${m.matchNumber}',
              style: TextStyle(
                color: AppColorTokens.of(context).danger,
                fontWeight: FontWeight.bold,
                fontSize: 15.sp,
              ),
            ),
            subtitle: Text(
              '${m.player1Name ?? "P1"} vs ${m.player2Name ?? "P2"}\n${m.disputeReason ?? ""}',
              style: TextStyle(color: AppColorTokens.of(context).ink, fontSize: 13.sp),
            ),
            trailing: AppButton(
              text: AppStrings.resolveDispute,
              backgroundColor: AppColorTokens.of(context).danger,
              onPressed: () => onResolveDispute(m),
            ),
          ),
        );
      },
    );
  }
}
