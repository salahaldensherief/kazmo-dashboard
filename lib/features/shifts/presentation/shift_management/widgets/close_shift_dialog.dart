import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_dialog.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';

/// Blind Shift Closing Dialog (KAZMO Counter v3).
/// Prompts the cashier ONLY for the physical counted cash (`p_counted_cash`) and notes.
/// Never exposes `expected_cash` prior to submission.
class CloseShiftDialog extends StatefulWidget {
  final Function(double actualCash, String? notes) onConfirm;

  const CloseShiftDialog({
    super.key,
    required this.onConfirm,
    double? expectedCash, // Ignored for blind closing compliance
  });

  @override
  State<CloseShiftDialog> createState() => _CloseShiftDialogState();
}

class _CloseShiftDialogState extends State<CloseShiftDialog> {
  final _cashController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _cashController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return AppDialog(
      title: AppStrings.closeShift,
      icon: Icons.lock_clock_outlined,
      maxWidth: 460,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          text: AppStrings.closeShift,
          variant: AppButtonVariant.danger,
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final countedCash =
                  double.tryParse(_cashController.text.trim()) ?? 0.0;
              final notes = _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim();
              widget.onConfirm(countedCash, notes);
            }
          },
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: AppRadiusTokens.controlBorderRadius,
                border: Border.all(color: tokens.border),
              ),
              child: KazmoMaskedValue(
                note: AppStrings.shiftFinancialsWithheld,
                size: 16,
              ),
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            Text(
              AppStrings.confirmCashInstruction,
              style: AppTypographyTokens.body(
                color: tokens.ink2,
                isArabic: isArabic,
              ),
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              controller: _cashController,
              label: AppStrings.actualCash,
              hintText: AppStrings.hintAmount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return AppStrings.fieldRequired;
                }
                if (double.tryParse(val.trim()) == null) {
                  return AppStrings.invalidNumber;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacingTokens.s12),
            AppTextField(
              controller: _notesController,
              label: AppStrings.notes,
              hintText: AppStrings.descriptionHint,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
