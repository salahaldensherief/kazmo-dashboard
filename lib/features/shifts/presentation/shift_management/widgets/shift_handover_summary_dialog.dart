import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_dialog.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/features/shifts/domain/entities/shift_entity.dart';

class ShiftHandoverSummaryDialog extends StatelessWidget {
  final ShiftEntity shift;

  const ShiftHandoverSummaryDialog({super.key, required this.shift});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final actual = shift.actualCash ?? 0.0;
    final expected = shift.expectedCash ?? 0.0;
    final diff = shift.calculatedDiscrepancy;
    final hasVarianceData =
        shift.financialsVisible &&
        shift.expectedCash != null &&
        shift.actualCash != null;

    final Color statusColor;
    final KazmoTone statusTone;
    final String statusLabel;
    final IconData statusIcon;

    if (!hasVarianceData) {
      statusColor = tokens.ink2;
      statusTone = KazmoTone.muted;
      statusLabel = AppStrings.shiftFinancialsWithheld;
      statusIcon = Icons.lock_outline;
    } else if (diff == 0) {
      statusColor = tokens.success;
      statusTone = KazmoTone.success;
      statusLabel = AppStrings.matched;
      statusIcon = Icons.check_circle_rounded;
    } else if (diff < 0) {
      statusColor = tokens.danger;
      statusTone = KazmoTone.danger;
      statusLabel = AppStrings.deficit;
      statusIcon = Icons.warning_amber_rounded;
    } else {
      statusColor = tokens.warning;
      statusTone = KazmoTone.warning;
      statusLabel = AppStrings.surplus;
      statusIcon = Icons.add_circle_outline_rounded;
    }

    final endTime = shift.endTime;
    final formattedDate = endTime != null
        ? DateFormat('yyyy-MM-dd hh:mm a').format(endTime)
        : DateFormat('yyyy-MM-dd hh:mm a').format(DateTime.now());
    final notes = shift.notes;
    final sign = diff > 0 ? '+' : (diff < 0 ? '-' : '');

    return AppDialog(
      title: AppStrings.shiftHandoverSummary,
      icon: statusIcon,
      maxWidth: 460,
      actions: [
        AppButton(
          text: AppStrings.printHandoverSummary,
          icon: Icons.lock_outline_rounded,
          variant: AppButtonVariant.outlined,
          onPressed: null,
        ),
        AppButton(
          text: AppStrings.done,
          variant: AppButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KazmoReasonLine(
            message: isArabic
                ? 'طباعة ملخص التسليم غير مفعّلة حاليًا لحين ربط خدمة الطباعة'
                : 'Handover printing is disabled until printing service is connected',
          ),
          const SizedBox(height: AppSpacingTokens.s12),
          Center(
            child: KazmoNumText(
              formattedDate,
              size: 12,
              weight: FontWeight.w500,
              color: tokens.ink2,
            ),
          ),
          const SizedBox(height: AppSpacingTokens.s16),
          if (hasVarianceData)
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: tokens.isDark ? 0.14 : 0.08),
                borderRadius: AppRadiusTokens.cardBorderRadius,
                border: Border.all(
                  color: statusColor.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${AppStrings.discrepancy}: $statusLabel',
                          style: AppTypographyTokens.label(
                            color: statusColor,
                            isArabic: isArabic,
                          ),
                        ),
                        const SizedBox(height: AppSpacingTokens.s4),
                        KazmoMoneyText(
                          amount: '$sign${diff.abs().toStringAsFixed(2)}',
                          currency: AppStrings.egp,
                          size: 24,
                          color: statusColor,
                        ),
                      ],
                    ),
                  ),
                  KazmoTag(
                    label: statusLabel,
                    tone: statusTone,
                    showDot: true,
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: AppRadiusTokens.controlBorderRadius,
                border: Border.all(color: tokens.border),
              ),
              child: KazmoMaskedValue(
                note: AppStrings.shiftFinancialsWithheld,
                size: 18,
              ),
            ),
          const SizedBox(height: AppSpacingTokens.s16),
          _MoneyDetailRow(
            label: AppStrings.countedCash,
            amount: actual.toStringAsFixed(2),
            currency: AppStrings.egp,
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          if (shift.financialsVisible)
            _MoneyDetailRow(
              label: AppStrings.expectedCash,
              amount: expected.toStringAsFixed(2),
              currency: AppStrings.egp,
            )
          else
            _TextDetailRow(
              label: AppStrings.expectedCash,
              value: AppStrings.shiftFinancialsWithheld,
            ),
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacingTokens.s8),
            _TextDetailRow(label: AppStrings.notes, value: notes),
          ],
        ],
      ),
    );
  }
}

class _MoneyDetailRow extends StatelessWidget {
  const _MoneyDetailRow({
    required this.label,
    required this.amount,
    required this.currency,
  });

  final String label;
  final String amount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypographyTokens.caption(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        KazmoMoneyText(amount: amount, currency: currency, size: 15),
      ],
    );
  }
}

class _TextDetailRow extends StatelessWidget {
  const _TextDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypographyTokens.caption(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypographyTokens.label(
              color: tokens.ink,
              isArabic: isArabic,
            ),
          ),
        ),
      ],
    );
  }
}
