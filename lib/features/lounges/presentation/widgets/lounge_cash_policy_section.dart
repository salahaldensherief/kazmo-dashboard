import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';

class LoungeCashPolicySection extends StatelessWidget {
  final bool allowCashPayment;
  final bool requirePrepaidFirstTime;
  final TextEditingController gracePeriodController;
  final bool canEdit;
  final ValueChanged<bool> onAllowCashChanged;
  final ValueChanged<bool> onRequirePrepaidChanged;

  const LoungeCashPolicySection({
    super.key,
    required this.allowCashPayment,
    required this.requirePrepaidFirstTime,
    required this.gracePeriodController,
    required this.canEdit,
    required this.onAllowCashChanged,
    required this.onRequirePrepaidChanged,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    final (
      modeIcon,
      modeTitle,
      modeDesc,
      modeFg,
      modeBg,
      modeBorder,
    ) = !allowCashPayment
        ? (
            Icons.account_balance_wallet_outlined,
            AppStrings.cashModePrepaidTitle,
            AppStrings.cashModePrepaidDesc,
            colors.danger,
            colors.dangerSoft,
            colors.danger.withValues(alpha: 0.35),
          )
        : requirePrepaidFirstTime
        ? (
            Icons.verified_user_outlined,
            AppStrings.cashModeStrictTitle,
            AppStrings.cashModeStrictDesc,
            colors.warning,
            colors.warningSoft,
            colors.warning.withValues(alpha: 0.35),
          )
        : (
            Icons.shield_outlined,
            AppStrings.cashModeTrustTitle,
            AppStrings.cashModeTrustDesc,
            colors.success,
            colors.successSoft,
            colors.success.withValues(alpha: 0.35),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacingTokens.s24),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadiusTokens.cardBorderRadius,
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.warningSoft,
                      borderRadius: AppRadiusTokens.controlBorderRadius,
                    ),
                    child: Icon(
                      Icons.payments_outlined,
                      color: colors.warning,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s12),
                  Expanded(
                    child: Text(
                      AppStrings.cashPoliciesTitle,
                      style: AppTypographyTokens.title(
                        color: colors.ink,
                        isArabic: isArabic,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s16),
              Container(
                padding: const EdgeInsets.all(AppSpacingTokens.s12),
                decoration: BoxDecoration(
                  color: modeBg,
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  border: Border.all(color: modeBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(modeIcon, color: modeFg, size: 20),
                    const SizedBox(width: AppSpacingTokens.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            modeTitle,
                            style: AppTypographyTokens.label(
                              color: modeFg,
                              isArabic: isArabic,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: AppSpacingTokens.s4),
                          Text(
                            modeDesc,
                            style: AppTypographyTokens.caption(
                              color: colors.ink2,
                              isArabic: isArabic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s12),
              Material(
                color: AppColorTokens.of(context).surface.withAlpha(0),
                child: SwitchListTile(
                  value: allowCashPayment,
                  onChanged: canEdit ? onAllowCashChanged : null,
                  activeThumbColor: colors.accent,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    AppStrings.allowCashPaymentLabel,
                    style: AppTypographyTokens.bodyStrong(
                      color: colors.ink,
                      isArabic: isArabic,
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.allowCashPaymentHint,
                    style: AppTypographyTokens.caption(
                      color: colors.inkSecondary,
                      isArabic: isArabic,
                    ),
                  ),
                ),
              ),
              Divider(color: colors.border),
              Opacity(
                opacity: allowCashPayment ? 1.0 : 0.55,
                child: Material(
                  color: AppColorTokens.of(context).surface.withAlpha(0),
                  child: SwitchListTile(
                    value: requirePrepaidFirstTime,
                    onChanged: (canEdit && allowCashPayment)
                        ? onRequirePrepaidChanged
                        : null,
                    activeThumbColor: colors.warning,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      AppStrings.requirePrepaidFirstTimeLabel,
                      style: AppTypographyTokens.bodyStrong(
                        color: colors.ink,
                        isArabic: isArabic,
                      ),
                    ),
                    subtitle: Text(
                      AppStrings.requirePrepaidFirstTimeHint,
                      style: AppTypographyTokens.caption(
                        color: colors.inkSecondary,
                        isArabic: isArabic,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        Container(
          padding: const EdgeInsets.all(AppSpacingTokens.s24),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadiusTokens.cardBorderRadius,
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.purpleSoft,
                      borderRadius: AppRadiusTokens.controlBorderRadius,
                    ),
                    child: Icon(
                      Icons.timer_outlined,
                      color: colors.purple,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.cashGracePeriodLabel,
                          style: AppTypographyTokens.title(
                            color: colors.ink,
                            isArabic: isArabic,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.cashGracePeriodHint,
                          style: AppTypographyTokens.caption(
                            color: colors.inkSecondary,
                            isArabic: isArabic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s16),
              AppTextField(
                controller: gracePeriodController,
                label: AppStrings.gracePeriodFieldLabel,
                hintText: AppStrings.hintMinutes,
                keyboardType: TextInputType.number,
                enabled: canEdit,
                prefixIcon: Icons.access_time_rounded,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppStrings.gracePeriodRequiredError;
                  }
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null) {
                    return AppStrings.invalidNumberError;
                  }
                  if (parsed < 0 || parsed > 1440) {
                    return AppStrings.gracePeriodRangeError;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
