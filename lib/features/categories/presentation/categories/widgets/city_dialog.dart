import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/core/utils/app_validator.dart';
import 'package:uuid/uuid.dart';
import '../../../domain/entities/city_entity.dart';

class CityDialog extends StatefulWidget {
  final CityEntity? city;
  final Function(CityEntity) onSave;

  const CityDialog({super.key, this.city, required this.onSave});

  @override
  State<CityDialog> createState() => _CityDialogState();
}

class _CityDialogState extends State<CityDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameArController;
  late TextEditingController _nameEnController;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _nameArController = TextEditingController(text: widget.city?.nameAr);
    _nameEnController = TextEditingController(text: widget.city?.nameEn);
    _isActive = widget.city?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() == true) {
      widget.onSave(
        CityEntity(
          id: widget.city?.id ?? const Uuid().v4(),
          nameAr: _nameArController.text,
          nameEn: _nameEnController.text,
          isActive: _isActive,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return AppDialog(
      title: widget.city == null ? AppStrings.addCity : AppStrings.edit,
      width: 480.w,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        SizedBox(width: AppSpacingTokens.s16.w),
        AppButton(text: AppStrings.saveChanges, onPressed: _submit),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              textLanguage: TextFieldLanguage.arabic,
              label: AppStrings.nameAr,
              hintText: AppStrings.nameAr,
              controller: _nameArController,
              validator: AppValidator.validateRequired,
            ),
            SizedBox(height: AppSpacingTokens.s16.h),
            AppTextField(
              textLanguage: TextFieldLanguage.english,
              label: AppStrings.nameEn,
              hintText: AppStrings.nameEn,
              controller: _nameEnController,
              validator: AppValidator.validateRequired,
            ),
            SizedBox(height: AppSpacingTokens.s16.h),
            Row(
              children: [
                Checkbox(
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v ?? true),
                  activeColor: AppColorTokens.of(context).accentInk,
                ),
                Text(
                  AppStrings.isActive,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
