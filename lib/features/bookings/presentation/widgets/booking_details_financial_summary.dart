import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'booking_products_preview.dart';
import 'booking_refund_dialog.dart';
import 'session_financial_summary.dart';

class BookingDetailsFinancialSummary extends StatelessWidget {
  final Booking booking;

  const BookingDetailsFinancialSummary({super.key, required this.booking});

  Widget _buildBillRow(
    BuildContext context,
    String label,
    String amount, {
    bool isTotal = false,
    bool formatted = false,
    Color? color,
  }) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: AppSpacingTokens.s4,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: isTotal
                  ? AppTypographyTokens.label(
                      color: tokens.ink,
                      isArabic: isArabic,
                    )
                  : AppTypographyTokens.caption(
                      color: tokens.ink2,
                      isArabic: isArabic,
                    ),
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s8),
          Flexible(
            child: formatted
                ? Text(
                    amount,
                    textDirection: TextDirection.ltr,
                    style: AppTypographyTokens.bodyStrong(
                      color: color ?? tokens.ink,
                      isArabic: isArabic,
                    ),
                  )
                : KazmoMoneyText(
                    amount: amount,
                    currency: AppStrings.egp,
                    size: isTotal ? 18 : 13,
                    color: color ?? tokens.ink,
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final roomBasePrice = booking.roomPrice;
    final extrasTotal = booking.addonsPrice;
    final discountAmount = booking.discountAmount;
    final hasExtras = booking.extras.isNotEmpty;
    final refundedText = SessionFinancialSummary.formatRefunded(booking);

    final (statusLabel, statusTone) = switch (booking.paymentStatus) {
      PaymentStatus.paid => (AppStrings.paid, KazmoTone.success),
      PaymentStatus.partial => (AppStrings.partial, KazmoTone.warning),
      PaymentStatus.refunded => (AppStrings.refunded, KazmoTone.danger),
      _ => (AppStrings.unpaid, KazmoTone.warning),
    };

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.financialSummary,
                style: AppTypographyTokens.label(
                  color: tokens.ink,
                  isArabic: isArabic,
                ),
              ),
              KazmoTag(
                label: isArabic ? statusLabel : statusLabel.toUpperCase(),
                tone: statusTone,
                showDot: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s12),
          if (roomBasePrice != null)
            _buildBillRow(
              context,
              AppStrings.roomBasePrice,
              roomBasePrice.toStringAsFixed(2),
            ),
          if (extrasTotal != null)
            _buildBillRow(
              context,
              AppStrings.extrasTotal,
              extrasTotal.toStringAsFixed(2),
            ),
          if (discountAmount != null && discountAmount > 0)
            _buildBillRow(
              context,
              AppStrings.discount,
              '-${discountAmount.toStringAsFixed(2)}',
              color: tokens.danger,
            ),
          Divider(color: tokens.border, height: AppSpacingTokens.s16),
          _buildBillRow(
            context,
            AppStrings.totalAmount,
            booking.totalPrice.toStringAsFixed(2),
            isTotal: true,
          ),
          if (booking.creditApplied > 0)
            _buildBillRow(
              context,
              AppStrings.loungeCreditApplied,
              '-${booking.creditApplied.toStringAsFixed(2)}',
              color: tokens.success,
            ),
          _buildBillRow(
            context,
            'cashier.collected'.tr(),
            SessionFinancialSummary.formatCollected(booking),
            formatted: true,
          ),
          if (refundedText != null)
            _buildBillRow(
              context,
              'refund_returned'.tr(),
              refundedText,
              formatted: true,
              color: tokens.danger,
            ),
          _buildBillRow(
            context,
            'cashier.due'.tr(),
            SessionFinancialSummary.formatDue(booking),
            formatted: true,
          ),
          if (hasExtras) ...[
            const SizedBox(height: AppSpacingTokens.s12),
            Divider(color: tokens.border, height: 1),
            const SizedBox(height: AppSpacingTokens.s8),
            BookingProductsPreview(booking: booking, maxVisibleItems: 10),
          ],
          BookingRefundButton(booking: booking),
        ],
      ),
    );
  }
}
