import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_image_picker.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_multi_image_picker.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';

class BasicInfoStep extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController nameEnController;
  final TextEditingController descriptionController;
  final TextEditingController descriptionEnController;
  final TextEditingController contactPhoneController;
  final String? initialMainImageUrl;
  final Function(Uint8List? bytes, String? name) onMainImageSelected;
  final Function(List<SelectedImage> images) onGallerySelected;

  const BasicInfoStep({
    super.key,
    required this.nameController,
    required this.nameEnController,
    required this.descriptionController,
    required this.descriptionEnController,
    required this.contactPhoneController,
    this.initialMainImageUrl,
    required this.onMainImageSelected,
    required this.onGallerySelected,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Column(
      children: [
        AppImagePicker(
          fontSize: 15,
          height: 180,
          initialImageUrl: initialMainImageUrl,
          label: AppStrings.mainImage,
          onImageSelected: onMainImageSelected,
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        AppTextField(
          fontSize: 15,
          label: AppStrings.nameAr,
          controller: nameController,
          textLanguage: TextFieldLanguage.arabic,
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        AppTextField(
          fontSize: 15,
          label: AppStrings.nameEn,
          controller: nameEnController,
          textLanguage: TextFieldLanguage.english,
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        AppTextField(
          fontSize: 15,
          label: AppStrings.descriptionArLabel,
          controller: descriptionController,
          textLanguage: TextFieldLanguage.arabic,
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        AppTextField(
          fontSize: 15,
          label: AppStrings.descriptionEnLabel,
          controller: descriptionEnController,
          textLanguage: TextFieldLanguage.english,
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        AppTextField(
          fontSize: 15,
          label: AppStrings.phoneNumber,
          controller: contactPhoneController,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        AppMultiImagePicker(
          label: AppStrings.galleryImages,
          onImagesSelected: onGallerySelected,
        ),
      ],
    );
  }
}
