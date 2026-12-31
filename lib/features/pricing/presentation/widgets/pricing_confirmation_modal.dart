import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_dialog.dart';

class PricingConfirmationModal extends StatelessWidget {
  final VoidCallback onConfirm;

  const PricingConfirmationModal({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return AppDialog(
      title: AppStrings.confirmSaveRule,
      width: 450.w,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        SizedBox(width: 12.w),
        AppButton(
          text: AppStrings.confirm,
          backgroundColor: AppColorTokens.of(context).accentInk,
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 28.r,
                color: AppColorTokens.of(context).accentInk,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  AppStrings.pricingFutureScopeNotice,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppColorTokens.of(context).surfaceSubtle,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColorTokens.of(context).border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 20.r,
                  color: AppColorTokens.of(context).success,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    AppStrings.existingBookingsUnaffected,
                    style: TextStyle(
                      color: AppColorTokens.of(context).ink2,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
