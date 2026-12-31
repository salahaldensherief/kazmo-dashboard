import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';

class RoomOpenTimeSection extends StatelessWidget {
  const RoomOpenTimeSection({
    super.key,
    required this.enabled,
    required this.onEnabledChanged,
    required this.pricingMode,
    required this.onPricingModeChanged,
    required this.surchargePercentController,
    required this.customRateController,
    required this.minMinutesController,
    required this.roundingMinutes,
    required this.onRoundingMinutesChanged,
    required this.hourlyRateSingleController,
    required this.hourlyRateMultiController,
    required this.supportsMultiRate,
  });

  final bool enabled;
  final ValueChanged<bool> onEnabledChanged;
  final String pricingMode;
  final ValueChanged<String> onPricingModeChanged;
  final TextEditingController surchargePercentController;
  final TextEditingController customRateController;
  final TextEditingController minMinutesController;
  final int roundingMinutes;
  final ValueChanged<int> onRoundingMinutesChanged;
  final TextEditingController hourlyRateSingleController;
  final TextEditingController hourlyRateMultiController;
  final bool supportsMultiRate;

  static const _roundingOptions = [5, 10, 15, 30, 60];

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(
          color: enabled ? colors.accentBorder : colors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadiusTokens.control),
                  border: Border.all(color: colors.accentBorder),
                ),
                child: Icon(
                  Icons.timer_outlined,
                  size: 18,
                  color: colors.accentInk,
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'room_open_time_title'.tr(),
                      style: AppTypographyTokens.body(
                        color: colors.ink,
                        isArabic:
                            Localizations.localeOf(context).languageCode ==
                            "ar",
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'room_open_time_subtitle'.tr(),
                      style: AppTypographyTokens.caption(
                        color: colors.inkSecondary,
                        isArabic:
                            Localizations.localeOf(context).languageCode ==
                            "ar",
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                key: const ValueKey('room-open-time-switch'),
                value: enabled,
                activeThumbColor: colors.accentInk,
                onChanged: onEnabledChanged,
              ),
            ],
          ),
          if (enabled) ...[
            const SizedBox(height: AppSpacingTokens.s16),
            Text(
              'room_open_time_mode_label'.tr(),
              style: AppTypographyTokens.label(
                color: colors.inkSecondary,
                isArabic: Localizations.localeOf(context).languageCode == "ar",
              ).copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacingTokens.s8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ModeChip(
                  key: const ValueKey('open-time-mode-same'),
                  label: 'room_open_time_mode_same'.tr(),
                  selected: pricingMode == 'same_hourly',
                  onTap: () => onPricingModeChanged('same_hourly'),
                ),
                _ModeChip(
                  key: const ValueKey('open-time-mode-pct'),
                  label: 'room_open_time_mode_pct'.tr(),
                  selected: pricingMode == 'hourly_plus_percentage',
                  onTap: () => onPricingModeChanged('hourly_plus_percentage'),
                ),
                _ModeChip(
                  key: const ValueKey('open-time-mode-custom'),
                  label: 'room_open_time_mode_custom'.tr(),
                  selected: pricingMode == 'custom_hourly',
                  onTap: () => onPricingModeChanged('custom_hourly'),
                ),
              ],
            ),
            if (pricingMode == 'hourly_plus_percentage') ...[
              const SizedBox(height: 14),
              AppTextField(
                key: const ValueKey('open-time-surcharge-field'),
                label: 'room_open_time_surcharge_pct'.tr(),
                hintText: 'room_open_time_surcharge_hint'.tr(),
                controller: surchargePercentController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                prefixIcon: Icons.percent_rounded,
              ),
              const SizedBox(height: 10),
              ListenableBuilder(
                listenable: Listenable.merge([
                  surchargePercentController,
                  hourlyRateSingleController,
                  hourlyRateMultiController,
                ]),
                builder: (context, _) {
                  final pct =
                      (double.tryParse(
                                surchargePercentController.text.trim(),
                              ) ??
                              0)
                          .clamp(0, 500);
                  final mult = 1 + (pct / 100.0);
                  final singleBase =
                      double.tryParse(hourlyRateSingleController.text.trim()) ??
                      0;
                  final multiBase =
                      double.tryParse(hourlyRateMultiController.text.trim()) ??
                      0;
                  final singleResult = (singleBase * mult).toStringAsFixed(2);
                  final multiResult = (multiBase * mult).toStringAsFixed(2);
                  final pctLabel = pct == pct.roundToDouble()
                      ? pct.toInt().toString()
                      : pct.toStringAsFixed(1);

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.accentSoft,
                      borderRadius: BorderRadius.circular(
                        AppRadiusTokens.control,
                      ),
                      border: Border.all(color: colors.accentBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'room_open_time_preview_label'.tr(),
                          style: AppTypographyTokens.caption(
                            color: colors.accentInk,
                            isArabic:
                                Localizations.localeOf(context).languageCode ==
                                "ar",
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AppSpacingTokens.s4),
                        Text(
                          'room_open_time_preview_single'.tr(
                            namedArgs: {
                              'base': singleBase.toStringAsFixed(0),
                              'pct': pctLabel,
                              'result': singleResult,
                            },
                          ),
                          style:
                              AppTypographyTokens.label(
                                color: colors.ink,
                                isArabic:
                                    Localizations.localeOf(
                                      context,
                                    ).languageCode ==
                                    "ar",
                              ).copyWith(
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                        if (supportsMultiRate && multiBase > 0) ...[
                          const SizedBox(height: 2),
                          Text(
                            'room_open_time_preview_multi'.tr(
                              namedArgs: {
                                'base': multiBase.toStringAsFixed(0),
                                'pct': pctLabel,
                                'result': multiResult,
                              },
                            ),
                            style:
                                AppTypographyTokens.label(
                                  color: colors.inkSecondary,
                                  isArabic:
                                      Localizations.localeOf(
                                        context,
                                      ).languageCode ==
                                      "ar",
                                ).copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
            if (pricingMode == 'custom_hourly') ...[
              const SizedBox(height: 14),
              AppTextField(
                key: const ValueKey('open-time-custom-rate-field'),
                label: 'room_open_time_custom_rate'.tr(),
                controller: customRateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                prefixIcon: Icons.payments_outlined,
              ),
            ],
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppTextField(
                    key: const ValueKey('open-time-min-minutes-field'),
                    label: 'room_open_time_min_minutes'.tr(),
                    controller: minMinutesController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    prefixIcon: Icons.hourglass_bottom_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacingTokens.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'room_open_time_rounding_minutes'.tr(),
                        style: AppTypographyTokens.label(
                          color: colors.inkSecondary,
                          isArabic:
                              Localizations.localeOf(context).languageCode ==
                              "ar",
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<int>(
                        key: const ValueKey('open-time-rounding-dropdown'),
                        initialValue: _roundingOptions.contains(roundingMinutes)
                            ? roundingMinutes
                            : 15,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: colors.surface,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadiusTokens.control,
                            ),
                            borderSide: BorderSide(color: colors.border),
                          ),
                        ),
                        items: _roundingOptions
                            .map(
                              (m) => DropdownMenuItem<int>(
                                value: m,
                                child: Text('$m'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) onRoundingMinutesChanged(v);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.accentBorder : colors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTypographyTokens.label(
            color: selected ? colors.accentInk : colors.inkSecondary,
            isArabic: Localizations.localeOf(context).languageCode == "ar",
          ).copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w600),
        ),
      ),
    );
  }
}
