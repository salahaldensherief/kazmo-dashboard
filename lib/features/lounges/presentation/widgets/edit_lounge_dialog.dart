import 'payment_destination_validation.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/core/di/di.dart';
import 'package:kazmo_dashboard/core/services/storage_service.dart';
import '../../domain/entities/lounge.dart';
import 'lounge_info_form.dart';

class EditLoungeDialog extends StatefulWidget {
  final Lounge lounge;
  final bool isLoading;
  final Future<void> Function(Lounge lounge)? onSave;

  const EditLoungeDialog({
    super.key,
    required this.lounge,
    this.isLoading = false,
    this.onSave,
  });

  @override
  State<EditLoungeDialog> createState() => _EditLoungeDialogState();
}

class _EditLoungeDialogState extends State<EditLoungeDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _contactPhoneController;
  late TextEditingController _cityController;
  late TextEditingController _vodafoneCashController;
  late TextEditingController _instapayController;

  Uint8List? _loungeImageBytes;
  String? _loungeImageName;
  bool _isOpen = true;

  bool _isLocalUploading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.lounge.name);
    _contactPhoneController = TextEditingController(
      text: widget.lounge.contactPhone ?? '',
    );
    _cityController = TextEditingController(text: widget.lounge.city);
    _vodafoneCashController = TextEditingController(
      text: widget.lounge.vodafoneCashNumber ?? '',
    );
    _instapayController = TextEditingController(
      text: widget.lounge.instapayAccount ?? '',
    );
    _isOpen = widget.lounge.isOpen;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactPhoneController.dispose();
    _cityController.dispose();
    _vodafoneCashController.dispose();
    _instapayController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLocalUploading || widget.isLoading || widget.onSave == null) return;
    if (_vodafoneCashController.text.trim().isEmpty &&
        _instapayController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.paymentMethodsRequiredError),
          backgroundColor: AppColorTokens.of(context).danger,
        ),
      );
      return;
    }

    if (_formKey.currentState?.validate() == true) {
      setState(() => _isLocalUploading = true);

      try {
        String imageUrl = widget.lounge.imageUrl;
        final bytes = _loungeImageBytes;
        final fileName = _loungeImageName;
        if (bytes != null && fileName != null) {
          imageUrl = await sl<StorageService>().uploadLoungeImage(
            bytes,
            fileName,
            widget.lounge.id,
          );
        }

        if (mounted) {
          final updatedLounge = widget.lounge.copyWith(
            name: _nameController.text,
            contactPhone: _contactPhoneController.text.trim(),
            imageUrl: imageUrl,
            city: _cityController.text,
            isOpen: _isOpen,
            vodafoneCashNumber: _vodafoneCashController.text.trim().isEmpty
                ? null
                : _vodafoneCashController.text.trim(),
            instapayAccount: _instapayController.text.trim().isEmpty
                ? null
                : _instapayController.text.trim(),
          );

          final onSave = widget.onSave;
          if (onSave != null) {
            await onSave(updatedLounge);
          }

          if (mounted) Navigator.pop(context);
        }
      } on Object {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.actionFailed),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLocalUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return AppDialog(
      title: AppStrings.loungeProfile,
      width: 600.w,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        SizedBox(width: 16.w),
        AppButton(
          text: AppStrings.saveChanges,
          isLoading: widget.isLoading || _isLocalUploading,
          onPressed: _submit,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LoungeInfoForm(
              nameController: _nameController,
              contactPhoneController: _contactPhoneController,
              cityController: _cityController,
              onImageSelected: (bytes, name) {
                _loungeImageBytes = bytes;
                _loungeImageName = name;
              },
            ),
            SizedBox(height: 24.h),
            _buildStatusSection(),
            SizedBox(height: 24.h),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColorTokens.of(context).surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColorTokens.of(context).border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.payment_rounded,
                        color: AppColorTokens.of(context).accentInk,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        AppStrings.paymentMethodsTitle,
                        style: TextStyle(
                          color: AppColorTokens.of(context).ink,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    AppStrings.paymentMethodsHint,
                    style: TextStyle(
                      color: AppColorTokens.of(context).ink2,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  AppTextField(
                    controller: _vodafoneCashController,
                    validator: validateWalletNumber,
                    label: AppStrings.vodafoneCashNumberStr,
                    hintText: AppStrings.hintPhoneNumber,
                  ),
                  SizedBox(height: 16.h),
                  AppTextField(
                    controller: _instapayController,
                    validator: validateInstaPayHandle,
                    label: AppStrings.instapayAccountStr,
                    hintText: AppStrings.hintInstapay,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surfaceSubtle.withAlpha(128),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorTokens.of(context).border),
      ),
      child: Row(
        children: [
          Icon(
            _isOpen ? Icons.check_circle_outline : Icons.pause_circle_outline,
            color: _isOpen
                ? AppColorTokens.of(context).success
                : AppColorTokens.of(context).warning,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.status,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _isOpen
                      ? AppStrings.usersCanBookNow
                      : AppStrings.loungeIsClosed,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink2,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isOpen,
            onChanged: (val) => setState(() => _isOpen = val),
            activeThumbColor: AppColorTokens.of(context).accentInk,
          ),
        ],
      ),
    );
  }
}
