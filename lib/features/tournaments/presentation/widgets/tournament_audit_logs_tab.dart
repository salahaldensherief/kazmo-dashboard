import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../domain/entities/tournament_audit_log_entity.dart';

class TournamentAuditLogsTab extends StatelessWidget {
  final List<TournamentAuditLogEntity> auditLogs;

  const TournamentAuditLogsTab({super.key, required this.auditLogs});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);

    if (auditLogs.isEmpty) {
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
                Icons.history_edu_outlined,
                size: 44.r,
                color: tokens.ink2,
              ),
              SizedBox(height: 12.h),
              Text(
                AppStrings.tournamentNoAuditLogs,
                style: TextStyle(
                  color: tokens.ink2,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final dateFormat = DateFormat('yyyy/MM/dd hh:mm a');
    return ListView.separated(
      itemCount: auditLogs.length,
      separatorBuilder: (_, _) => Divider(color: tokens.border, height: 1),
      itemBuilder: (context, index) {
        final log = auditLogs[index];
        return Container(
          color: tokens.surface,
          child: ListTile(
            leading: Icon(
              Icons.history_rounded,
              color: tokens.accentInk,
              size: 20,
            ),
            title: Text(
              log.actionType,
              style: TextStyle(
                color: tokens.ink,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              log.performedByName ?? log.performedBy,
              style: TextStyle(
                color: tokens.ink2,
                fontSize: 12.sp,
              ),
            ),
            trailing: Text(
              dateFormat.format(log.createdAt.toLocal()),
              style: TextStyle(
                color: tokens.ink2,
                fontSize: 12.sp,
              ),
            ),
          ),
        );
      },
    );
  }
}
