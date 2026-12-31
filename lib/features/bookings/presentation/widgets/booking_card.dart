import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card_actions.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card_customer_row.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card_financial_row.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card_header.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card_schedule_box.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_countdown_timer.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_products_preview.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_session_progress.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/room_discount_dialog.dart';

import '../../../auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';

/// Booking card (redesigned & decomposed).
class BookingCard extends StatefulWidget {
  final Booking booking;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onConfirmPayment;
  final VoidCallback? onStartSession;
  final VoidCallback? onNoShow;
  final double? width;

  const BookingCard({
    super.key,
    required this.booking,
    this.onApprove,
    this.onReject,
    this.onConfirmPayment,
    this.onStartSession,
    this.onNoShow,
    this.width,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  bool _isHovered = false;

  void _openDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (_) => BookingDetailsDialog(
        booking: widget.booking,
        onConfirmPayment: (amount, percent, reason) {
          return context.read<BookingCubit>().confirmCashPayment(
            widget.booking.id,
            shiftId: context.read<ShiftCubit>().state.activeShift?.id,
            discountAmount: amount,
            discountPercentage: percent,
            discountReason: reason,
          );
        },
        onCancel: () =>
            context.read<BookingCubit>().rejectBooking(widget.booking.id),
      ),
    );
  }

  void _showDiscountDialog(BuildContext context) {
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (_) => RoomDiscountDialog(
        roomName: widget.booking.roomName.isNotEmpty
            ? widget.booking.roomName
            : AppStrings.roomLabel,
        currentPrice: widget.booking.totalPrice,
        onApplyDiscount: (amount, percent, reason) {
          return context.read<BookingCubit>().confirmCashPayment(
            widget.booking.id,
            shiftId: context.read<ShiftCubit>().state.activeShift?.id,
            discountAmount: amount,
            discountPercentage: percent,
            discountReason: reason,
          );
        },
      ),
    );
  }

  bool _isPastStartTime(Booking booking) {
    if (booking.status != BookingStatus.pending &&
        booking.status != BookingStatus.upcoming) {
      return false;
    }
    try {
      final date = booking.date;
      final parts = booking.startTime.trim().split(':');
      if (parts.length < 2) return false;
      final hour = int.tryParse(parts[0]) ?? 0;
      final minute = int.tryParse(parts[1]) ?? 0;
      final scheduledStart = DateTime(
        date.year,
        date.month,
        date.day,
        hour,
        minute,
      );
      final now = DateTime.now();
      return now.isAfter(scheduledStart) ||
          now.isAtSameMomentAs(scheduledStart);
    } on Object catch (_) {
      return false;
    }
  }

  Color _accentColor(
    AppColorTokens tokens, {
    required bool isOverdue,
    required bool isPending,
    required bool isInProgress,
  }) {
    if (isOverdue) return tokens.danger;
    if (isPending) return tokens.warning;
    if (isInProgress) return tokens.success;
    return tokens.accentInk;
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final booking = widget.booking;

    final isPending = booking.status == BookingStatus.pending;
    final isPaid = booking.paymentStatus == PaymentStatus.paid;
    final isCanStartSession = booking.status == BookingStatus.upcoming;
    final isOverdue = _isPastStartTime(booking);
    final isInProgress = booking.status == BookingStatus.inProgress;

    final graceMinutes = context.select(
      (LoginCubit c) => c.state.userLounge?.cashGracePeriodMinutes ?? 15,
    );

    final accent = _accentColor(
      tokens,
      isOverdue: isOverdue,
      isPending: isPending,
      isInProgress: isInProgress,
    );
    final bool hasAlertState = isOverdue || isPending || isInProgress;

    final Color borderColor = _isHovered
        ? accent.withValues(alpha: 0.75)
        : (hasAlertState ? accent.withValues(alpha: 0.45) : tokens.border);

    final String shortId = booking.id.length > 8
        ? booking.id.substring(0, 8)
        : booking.id;

    return MouseRegion(
      onEnter: (_) {
        if (mounted && !_isHovered) {
          setState(() => _isHovered = true);
        }
      },
      onExit: (_) {
        if (mounted && _isHovered) {
          setState(() => _isHovered = false);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        width: widget.width ?? 320.w,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color.alphaBlend(
                accent.withValues(
                  alpha: hasAlertState
                      ? (tokens.isDark ? 0.09 : 0.045)
                      : (tokens.isDark ? 0.04 : 0.02),
                ),
                tokens.surface,
              ),
              tokens.surface,
            ],
          ),
          borderRadius: AppRadiusTokens.cardBorderRadius,
          border: Border.all(
            color: borderColor,
            width: _isHovered || isOverdue ? 1.5 : 1.0,
          ),
          boxShadow: [
            ...tokens.cardShadow,
            if (_isHovered || isOverdue)
              BoxShadow(
                color: accent.withValues(alpha: tokens.isDark ? 0.2 : 0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadiusTokens.card - 1),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openDetailsDialog(context),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1) Header: status + payment method + short id
                  BookingCardHeader(
                    booking: booking,
                    accent: accent,
                    shortId: shortId,
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 2) Customer
                        BookingCardCustomerRow(booking: booking),
                        SizedBox(height: 12.h),

                        // 3) When + where
                        BookingCardScheduleBox(
                          booking: booking,
                          accent: accent,
                          isOverdue: isOverdue,
                        ),

                        // 4) Live state
                        if (booking.isCashPayment &&
                            isCanStartSession &&
                            !isInProgress) ...[
                          SizedBox(height: 8.h),
                          BookingCountdownTimer(
                            booking: booking,
                            gracePeriodMinutes: graceMinutes,
                          ),
                        ],
                        if (isInProgress) ...[
                          SizedBox(height: 8.h),
                          BookingSessionProgress(booking: booking),
                        ],

                        // 5) Canteen & extras
                        BookingProductsPreview(booking: booking),

                        SizedBox(height: 12.h),
                        Container(height: 1, color: tokens.border),
                        SizedBox(height: 10.h),

                        // 6) Money
                        BookingCardFinancialRow(
                          booking: booking,
                          isPaid: isPaid,
                          onShowDiscount: () => _showDiscountDialog(context),
                        ),
                        SizedBox(height: 12.h),

                        // 7) Actions
                        BookingCardActions(
                          booking: booking,
                          isPaid: isPaid,
                          isPending: isPending,
                          isCanStartSession: isCanStartSession,
                          onOpenDetails: () => _openDetailsDialog(context),
                          onApprove: widget.onApprove,
                          onStartSession: widget.onStartSession,
                          onConfirmPayment: widget.onConfirmPayment,
                          onReject: widget.onReject,
                          onNoShow: widget.onNoShow,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
