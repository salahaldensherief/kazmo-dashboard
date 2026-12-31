import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/core/responsive/app_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/art_core/widgets/custom_dropdown.dart';
import 'package:kazmo_dashboard/core/utils/app_validator.dart';

import 'package:kazmo_dashboard/features/rooms/domain/entities/room_entity.dart';

class RoomSpecsForm extends StatelessWidget {
  final TextEditingController capacityController;
  final TextEditingController controllersController;
  final TextEditingController screenSizeController;
  final TextEditingController extraPriceController;
  final String? selectedSpaceTypeId;
  final bool requiresControllers;
  final bool requiresScreen;
  final RoomStatusEnum status;
  final Function(RoomStatusEnum?)? onStatusChanged;
  final List<String> featuresEn;
  final Function(String, bool) onFeatureChanged;

  const RoomSpecsForm({
    super.key,
    required this.capacityController,
    required this.controllersController,
    required this.screenSizeController,
    required this.extraPriceController,
    this.selectedSpaceTypeId,
    this.requiresControllers = true,
    this.requiresScreen = true,
    required this.status,
    this.onStatusChanged,
    required this.featuresEn,
    required this.onFeatureChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isOpenArea = selectedSpaceTypeId == 'open_area';
    final isCompact = AppBreakpoints.isMobile(context);

    final statusDropdown = CustomDropdown<RoomStatusEnum>(
      label: AppStrings.status,
      value: status,
      items: status == RoomStatusEnum.occupied
          ? [RoomStatusEnum.occupied]
          : [RoomStatusEnum.available, RoomStatusEnum.maintenance],
      itemLabel: (s) => switch (s) {
        RoomStatusEnum.available => AppStrings.availableStatus,
        RoomStatusEnum.maintenance => AppStrings.maintenanceStatus,
        RoomStatusEnum.occupied => AppStrings.occupiedStatus,
      },
      onChanged: status == RoomStatusEnum.occupied || onStatusChanged == null
          ? null
          : onStatusChanged,
    );

    final extraPriceField = AppTextField(
      label: AppStrings.extraControllerPrice,
      hintText: AppStrings.pricePerHourHint,
      controller: extraPriceController,
      keyboardType: TextInputType.number,
      validator: AppValidator.validateNumber,
    );

    final capacityField = AppTextField(
      label: isOpenArea ? AppStrings.capacity : AppStrings.roomCapacityLabel,
      hintText: AppStrings.capacityHint,
      controller: capacityController,
      keyboardType: TextInputType.number,
      validator: AppValidator.validateNumber,
    );

    final controllersField = AppTextField(
      label: AppStrings.controllers,
      hintText: AppStrings.controllersHint,
      controller: controllersController,
      keyboardType: TextInputType.number,
      validator: AppValidator.validateOptionalNumber,
    );

    final screenSizeField = AppTextField(
      label: AppStrings.specs,
      hintText: AppStrings.screenSizeHint,
      controller: screenSizeController,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isCompact) ...[
          statusDropdown,
          SizedBox(height: AppSpacingTokens.s16.h),
          if (requiresControllers) ...[
            extraPriceField,
            SizedBox(height: AppSpacingTokens.s16.h),
          ],
          capacityField,
          if (requiresControllers) ...[
            SizedBox(height: AppSpacingTokens.s16.h),
            controllersField,
          ],
          if (requiresScreen) ...[
            SizedBox(height: AppSpacingTokens.s16.h),
            screenSizeField,
          ],
        ] else ...[
          Row(
            children: [
              Expanded(child: statusDropdown),
              if (requiresControllers) ...[
                SizedBox(width: AppSpacingTokens.s16.w),
                Expanded(child: extraPriceField),
              ],
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(child: capacityField),
              if (requiresControllers) ...[
                SizedBox(width: AppSpacingTokens.s16.w),
                Expanded(child: controllersField),
              ],
              if (requiresScreen) ...[
                SizedBox(width: AppSpacingTokens.s16.w),
                Expanded(child: screenSizeField),
              ],
            ],
          ),
        ],
        if (!isOpenArea) ...[
          SizedBox(height: AppSpacingTokens.s24.h),
          Text(
            AppStrings.specs,
            style: TextStyle(
              color: AppColorTokens.of(context).ink,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: AppSpacingTokens.s12.h),
          Wrap(
            spacing: 24.w,
            runSpacing: 12.h,
            children: [
              _buildFeatureCheckbox(
                context,
                AppStrings.airConditioning,
                'Air Conditioning',
              ),
              _buildFeatureCheckbox(
                context,
                AppStrings.soundproof,
                'Soundproof',
              ),
              _buildFeatureCheckbox(
                context,
                AppStrings.soundSystem,
                'Sound System',
              ),
              if (requiresScreen)
                _buildFeatureCheckbox(
                  context,
                  AppStrings.screen4k,
                  '4K Screen',
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFeatureCheckbox(
    BuildContext context,
    String label,
    String value,
  ) {
    final isSelected = featuresEn.contains(value);
    return InkWell(
      onTap: () => onFeatureChanged(value, !isSelected),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: isSelected,
            onChanged: (v) => onFeatureChanged(value, v ?? false),
            activeColor: AppColorTokens.of(context).accentInk,
          ),
          Text(
            label,
            style: TextStyle(
              color: AppColorTokens.of(context).ink,
              fontSize: 13.sp,
            ),
          ),
        ],
      ),
    );
  }
}
