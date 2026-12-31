import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'audit_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../domain/entities/audit_log_entity.dart';
import 'audit_event_details_dialog.dart';
import 'severity_chip.dart';

class AuditMobileList extends StatelessWidget {
  final List<AuditLogEntity> logs;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;

  const AuditMobileList({
    super.key,
    required this.logs,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
  });

  String _formatDateTime(DateTime dt) {
    return DateFormat('dd/MM HH:mm').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels >=
                scrollInfo.metrics.maxScrollExtent - 200 &&
            hasMore &&
            !isLoadingMore) {
          onLoadMore();
        }
        return false;
      },
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: logs.length + (isLoadingMore ? 1 : 0),
        separatorBuilder: (ctx, i) => SizedBox(height: 10.h),
        itemBuilder: (ctx, index) {
          if (index >= logs.length) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: SizedBox(
                  width: 24.r,
                  height: 24.r,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColorTokens.of(context).accentInk,
                  ),
                ),
              ),
            );
          }

          final log = logs[index];

          return Material(
            color: AppColorTokens.of(context).surface.withAlpha(0),
            child: InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => AuditEventDetailsDialog(event: log),
                );
              },
              borderRadius: BorderRadius.circular(8.r),
              child: Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColorTokens.of(context).surface,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppColorTokens.of(context).border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColorTokens.of(context).surfaceSubtle,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            auditEntityLabel(log.entityType),
                            style: TextStyle(
                              color: AppColorTokens.of(context).accentInk,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacingTokens.s8.w),
                        Expanded(
                          child: Text(
                            auditActionLabel(log.action, payload: log.newData),
                            style: TextStyle(
                              color: AppColorTokens.of(context).ink,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SeverityChip(severity: log.severity),
                      ],
                    ),
                    SizedBox(height: AppSpacingTokens.s8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 14.r,
                              color: AppColorTokens.of(context).ink2,
                            ),
                            SizedBox(width: AppSpacingTokens.s4.w),
                            Text(
                              log.actorName ??
                                  log.actorUserId ??
                                  'system_actor'.tr(),
                              style: TextStyle(
                                color: AppColorTokens.of(context).ink2,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 14.r,
                              color: AppColorTokens.of(context).ink2,
                            ),
                            SizedBox(width: AppSpacingTokens.s4.w),
                            Text(
                              _formatDateTime(log.createdAt),
                              style: TextStyle(
                                color: AppColorTokens.of(context).ink2,
                                fontSize: 11.sp,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
