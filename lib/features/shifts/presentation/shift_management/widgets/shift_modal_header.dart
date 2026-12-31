import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import '../../../domain/entities/shift_entity.dart';

class ShiftModalHeader extends StatelessWidget {
  final ShiftEntity shift;

  const ShiftModalHeader({super.key, required this.shift});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final locale = context.locale.languageCode;
    final formattedStart = DateFormat(
      'yyyy-MM-dd hh:mm a',
      locale,
    ).format(shift.startTime);
    final endTime = shift.endTime;
    final formattedEnd = endTime != null
        ? DateFormat('yyyy-MM-dd hh:mm a', locale).format(endTime)
        : AppStrings.currentShiftOngoing;
    final shortId = shift.id.length > 8
        ? shift.id.substring(0, 8).toUpperCase()
        : shift.id.toUpperCase();

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            color: AppColorTokens.of(context).accentInk.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.query_stats_rounded,
            color: AppColorTokens.of(context).accentInk,
            size: 24.r,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12.w,
                runSpacing: 4.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppText.heading(
                    AppStrings.shiftDetailsTitle('\u2066$shortId\u2069'),
                    fontSize: 18.sp,
                  ),
                  shift.status == 'open'
                      ? StatusBadge.info(AppStrings.active)
                      : shift.isApproved
                      ? StatusBadge.success(AppStrings.approved)
                      : StatusBadge.warning(AppStrings.pendingApproval),
                ],
              ),
              SizedBox(height: 4.h),
              AppText.body(
                AppStrings.shiftFromTo(
                  shift.cashierName ?? AppStrings.system,
                  formattedStart,
                  formattedEnd,
                ),
                color: AppColorTokens.of(context).ink2,
                fontSize: 13.sp,
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: AppColorTokens.of(context).ink2),
        ),
      ],
    );
  }
}
