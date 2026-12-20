import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/requests/domain/entities/notification_metadata.dart';

class ExtensionDetailsRow extends StatelessWidget {
  final NotificationMetadata metadata;

  const ExtensionDetailsRow({super.key, required this.metadata});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final firstMetadataItem = metadata.items.isNotEmpty
        ? metadata.items.first
        : <String, dynamic>{};

    final int requestedMinutes =
        (firstMetadataItem['requested_minutes'] ??
                firstMetadataItem['minutes'] as num?)
            ?.toInt() ??
        30;

    final int currentDuration =
        (firstMetadataItem['current_duration'] as num?)?.toInt() ?? 60;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColorTokens.of(context).surfaceSubtle,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: AppColorTokens.of(context).border),
          ),
          child: Row(
            children: [
              Icon(
                Icons.add_circle_outline,
                size: 14.r,
                color: AppColorTokens.of(context).accentInk,
              ),
              SizedBox(width: 4.w),
              AppText.subHeading(
                '+$requestedMinutes ${AppStrings.minutesUnit}',
                fontSize: 12.sp,
                color: AppColorTokens.of(context).accentInk,
                fontWeight: FontWeight.bold,
              ),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        AppText.body(
          '${AppStrings.remainingTime}: $currentDuration ${AppStrings.minutesUnit}',
          fontSize: 11.sp,
          color: AppColorTokens.of(context).inkMuted,
        ),
      ],
    );
  }
}
