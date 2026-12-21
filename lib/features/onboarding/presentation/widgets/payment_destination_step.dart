import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';

class PaymentDestinationStep extends StatelessWidget {
  final TextEditingController walletPhoneController;
  final TextEditingController instapayAccountController;

  const PaymentDestinationStep({
    super.key,
    required this.walletPhoneController,
    required this.instapayAccountController,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'onboarding_payment.title'.tr(),
          style: AppTypographyTokens.heading(
            color: tokens.ink,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s8),
        Text(
          'onboarding_payment.description'.tr(),
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        AppTextField(
          fontSize: 15,
          controller: walletPhoneController,
          label: 'onboarding_payment.wallet'.tr(),
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        AppTextField(
          fontSize: 15,
          controller: instapayAccountController,
          label: 'onboarding_payment.instapay'.tr(),
        ),
      ],
    );
  }
}
