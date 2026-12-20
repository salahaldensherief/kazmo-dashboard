import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';

/// Interactive Room & Session Discount Modal Dialog
/// Enables cashiers/managers to apply a room-specific discount
/// by Percentage (%) or Fixed Amount (EGP) with a mandatory audit reason.
class RoomDiscountDialog extends StatefulWidget {
  final String roomName;
  final double currentPrice;
  final Future<bool> Function(
    double discountAmount,
    double discountPercentage,
    String reason,
  )
  onApplyDiscount;

  const RoomDiscountDialog({
    super.key,
    required this.roomName,
    required this.currentPrice,
    required this.onApplyDiscount,
  });

  @override
  State<RoomDiscountDialog> createState() => _RoomDiscountDialogState();
}

class _RoomDiscountDialogState extends State<RoomDiscountDialog> {
  final _scrollController = ScrollController();
  bool _isPercentage = true;
  final _valueController = TextEditingController();
  final _reasonController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _scrollController.dispose();
    _valueController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  double get _inputValue =>
      double.tryParse(_valueController.text.trim()) ?? 0.0;

  double get _calculatedDiscountAmount {
    if (_isPercentage) {
      return (widget.currentPrice * _inputValue / 100).clamp(
        0.0,
        widget.currentPrice,
      );
    }
    return _inputValue.clamp(0.0, widget.currentPrice);
  }

  double get _calculatedDiscountPercentage {
    if (_isPercentage) {
      return _inputValue.clamp(0.0, 100.0);
    }
    return widget.currentPrice > 0
        ? (_inputValue / widget.currentPrice * 100).clamp(0.0, 100.0)
        : 0.0;
  }

  double get _finalPrice => (widget.currentPrice - _calculatedDiscountAmount)
      .clamp(0.0, double.infinity);

  Future<void> _handleConfirm() async {
    if (_submitting) return;
    final reason = _reasonController.text.trim();
    final colors = PlaySpotColors.of(context);
    if (_inputValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('invalid_room_discount'.tr()),
          backgroundColor: colors.danger,
        ),
      );
      return;
    }

    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.reasonRequired),
          backgroundColor: colors.danger,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final confirmed = await widget.onApplyDiscount(
        _isPercentage ? 0 : _calculatedDiscountAmount,
        _isPercentage ? _calculatedDiscountPercentage : 0,
        reason,
      );
      if (!mounted) return;
      if (confirmed) {
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppStrings.actionFailed)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppStrings.actionFailed)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final dialogWidth = math.min(460.0, screenSize.width - 32);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Dialog(
      backgroundColor: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadiusTokens.dialogBorderRadius,
        side: BorderSide(color: tokens.border),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: screenSize.height * 0.88),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsetsDirectional.all(
                      AppSpacingTokens.s8,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.warningSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.local_offer_rounded,
                      color: tokens.warning,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'room_discount_title'.tr(
                            args: [widget.roomName],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypographyTokens.title(
                            color: tokens.ink,
                            isArabic: isArabic,
                          ),
                        ),
                        Text(
                          'current_price_label'.tr(
                            args: [
                              widget.currentPrice.toStringAsFixed(2),
                              AppStrings.egp,
                            ],
                          ),
                          style: AppTypographyTokens.caption(
                            color: tokens.accentInk,
                            isArabic: isArabic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: tokens.ink2),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: tokens.border),
            Flexible(
              child: Scrollbar(
                thumbVisibility: true,
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 20,
                    vertical: AppSpacingTokens.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KazmoSegmentedControl<bool>(
                        items: [
                          KazmoSegmentItem(
                            value: true,
                            label: 'discount_percentage_label'.tr(),
                          ),
                          KazmoSegmentItem(
                            value: false,
                            label: 'discount_fixed_egp_label'.tr(),
                          ),
                        ],
                        selectedValue: _isPercentage,
                        onChanged: (value) =>
                            setState(() => _isPercentage = value),
                      ),
                      const SizedBox(height: AppSpacingTokens.s16),
                      AppTextField(
                        controller: _valueController,
                        label: _isPercentage
                            ? AppStrings.discountPercentageInput
                            : AppStrings.discountAmountInput,
                        hintText: _isPercentage
                            ? AppStrings.discountPercentageHint
                            : AppStrings.discountAmountHint,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d*'),
                          ),
                        ],
                        onChanged: (_) => setState(() {}),
                        suffix: Icon(
                          _isPercentage
                              ? Icons.percent
                              : Icons.payments_outlined,
                          color: tokens.accentInk,
                          size: 18,
                        ),
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
                      AppTextField(
                        controller: _reasonController,
                        label: AppStrings.discountReasonRequiredLabel,
                        hintText: AppStrings.roomDiscountReasonHint,
                      ),
                      const SizedBox(height: AppSpacingTokens.s16),
                      Container(
                        padding: const EdgeInsetsDirectional.all(
                          AppSpacingTokens.s12,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.surfaceSubtle,
                          borderRadius: AppRadiusTokens.controlBorderRadius,
                          border: Border.all(color: tokens.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'discount_summary_label'.tr(
                                      args: [
                                        _calculatedDiscountAmount
                                            .toStringAsFixed(2),
                                        AppStrings.egp,
                                        _calculatedDiscountPercentage
                                            .toStringAsFixed(0),
                                      ],
                                    ),
                                    style: AppTypographyTokens.caption(
                                      color: tokens.warning,
                                      isArabic: isArabic,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'price_before_discount_label'.tr(
                                      args: [
                                        widget.currentPrice.toStringAsFixed(2),
                                        AppStrings.egp,
                                      ],
                                    ),
                                    style: AppTypographyTokens.overline(
                                      color: tokens.inkMuted,
                                      isArabic: isArabic,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacingTokens.s12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'final_net_total_label'.tr(),
                                  style: AppTypographyTokens.overline(
                                    color: tokens.ink2,
                                    isArabic: isArabic,
                                  ),
                                ),
                                KazmoMoneyText(
                                  amount: _finalPrice.toStringAsFixed(2),
                                  currency: AppStrings.egp,
                                  size: 18,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: tokens.border),
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: AppStrings.cancel,
                      variant: AppButtonVariant.outlined,
                      height: 44,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                  Expanded(
                    child: AppButton(
                      text: 'apply_discount'.tr(),
                      height: 44,
                      isLoading: _submitting,
                      onPressed: _submitting ? null : _handleConfirm,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
