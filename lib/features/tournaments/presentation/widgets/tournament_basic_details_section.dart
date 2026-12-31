import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_text_field.dart';

class TournamentBasicDetailsSection extends StatelessWidget {
  final TextEditingController titleArController;
  final TextEditingController titleEnController;
  final TextEditingController gameTitleController;
  final TextEditingController entryFeeController;
  final TextEditingController prizePoolController;
  final int treeSize;
  final ValueChanged<int?> onTreeSizeChanged;

  const TournamentBasicDetailsSection({
    super.key,
    required this.titleArController,
    required this.titleEnController,
    required this.gameTitleController,
    required this.entryFeeController,
    required this.prizePoolController,
    required this.treeSize,
    required this.onTreeSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: titleArController,
          label: AppStrings.titleAr,
          textLanguage: TextFieldLanguage.arabic,
          validator: (v) =>
              v == null || v.trim().isEmpty ? AppStrings.fieldRequired : null,
        ),
        SizedBox(height: 16.h),
        AppTextField(
          controller: titleEnController,
          label: AppStrings.titleEn,
          textLanguage: TextFieldLanguage.english,
          validator: (v) =>
              v == null || v.trim().isEmpty ? AppStrings.fieldRequired : null,
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: gameTitleController,
                label: AppStrings.gameTitle,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppStrings.fieldRequired
                    : null,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.treeSize,
                    style: TextStyle(
                      color: AppColorTokens.of(context).ink,
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  DropdownButtonFormField<int>(
                    initialValue: treeSize,
                    dropdownColor: AppColorTokens.of(context).surface,
                    style: TextStyle(color: AppColorTokens.of(context).ink),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColorTokens.of(context).surfaceSubtle,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: BorderSide(
                          color: AppColorTokens.of(context).border,
                        ),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 8, child: Text('8')),
                      DropdownMenuItem(value: 16, child: Text('16')),
                      DropdownMenuItem(value: 32, child: Text('32')),
                    ],
                    onChanged: onTreeSizeChanged,
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: entryFeeController,
                label: AppStrings.entryFee,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppStrings.fieldRequired
                    : null,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: AppTextField(
                controller: prizePoolController,
                label: AppStrings.prizePool,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppStrings.fieldRequired
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
