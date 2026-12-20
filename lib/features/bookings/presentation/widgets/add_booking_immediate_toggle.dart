import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';

class AddBookingImmediateToggle extends StatelessWidget {
  final bool isImmediate;
  final ValueChanged<bool> onChanged;

  const AddBookingImmediateToggle({
    super.key,
    required this.isImmediate,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isImmediate
              ? AppColorTokens.of(context).accentInk.withValues(alpha: 0.5)
              : AppColorTokens.of(context).border,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.play_circle_fill_rounded,
                  color: isImmediate ? AppColorTokens.of(context).accentInk : AppColorTokens.of(context).inkMuted,
                  size: 22.r,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.body(
                        AppStrings.startSessionImmediatelyTitle,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.sp,
                      ),
                      AppText.body(
                        AppStrings.startSessionImmediatelySub,
                        fontSize: 11.sp,
                        color: AppColorTokens.of(context).inkMuted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isImmediate,
            activeTrackColor: AppColorTokens.of(context).accentInk.withValues(alpha: 0.4),
            activeThumbColor: AppColorTokens.of(context).accentInk,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
