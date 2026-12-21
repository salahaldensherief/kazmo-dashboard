import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';

class OperatingHoursStep extends StatelessWidget {
  final TextEditingController opensAtController;
  final TextEditingController closesAtController;

  const OperatingHoursStep({
    super.key,
    required this.opensAtController,
    required this.closesAtController,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final opensField = AppTextField(
      fontSize: 15,
      label: AppStrings.opensAt,
      hintText: AppStrings.timeHint,
      controller: opensAtController,
    );
    final closesField = AppTextField(
      fontSize: 15,
      label: AppStrings.closesAt,
      hintText: AppStrings.timeHint,
      controller: closesAtController,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 480) {
          return Column(
            children: [
              opensField,
              const SizedBox(height: AppSpacingTokens.s16),
              closesField,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: opensField),
            const SizedBox(width: AppSpacingTokens.s16),
            Expanded(child: closesField),
          ],
        );
      },
    );
  }
}
