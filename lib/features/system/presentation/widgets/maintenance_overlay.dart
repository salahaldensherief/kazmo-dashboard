import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';

class MaintenanceOverlayWidget extends StatelessWidget {
  final String messageAr;
  final String messageEn;

  const MaintenanceOverlayWidget({
    super.key,
    required this.messageAr,
    required this.messageEn,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final preferredMessage = isArabic ? messageAr : messageEn;
    final alternateMessage = isArabic ? messageEn : messageAr;
    final activeMessage = preferredMessage.trim().isNotEmpty
        ? preferredMessage
        : (alternateMessage.trim().isNotEmpty
              ? alternateMessage
              : 'maintenance_default_message'.tr());

    return Material(
      color: AppColorTokens.of(context).canvas.withAlpha(242),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Container(
            constraints: BoxConstraints(maxWidth: 480.w),
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: AppColorTokens.of(context).surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: AppColorTokens.of(context).danger.withAlpha(100),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColorTokens.of(context).danger.withAlpha(38),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: AppColorTokens.of(context).danger.withAlpha(25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.build_circle_outlined,
                    color: AppColorTokens.of(context).danger,
                    size: 56.r,
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  AppStrings.maintenanceModeSystem,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  activeMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink2,
                    fontSize: 14.sp,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 24.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorTokens.of(context).surfaceSubtle,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColorTokens.of(context).border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 12.r,
                        height: 12.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColorTokens.of(context).warning,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Flexible(
                        child: Text(
                          'maintenance_updates_in_progress'.tr(),
                          style: TextStyle(
                            color: AppColorTokens.of(context).warning,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
