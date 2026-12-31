import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';

/// Standardized, reusable status badge for bookings across cards, headers, tables, and dialogs.
class BookingStatusBadge extends StatelessWidget {
  final BookingStatus status;
  final bool isCancelledByClient;
  final bool isTimeUp;

  const BookingStatusBadge({
    super.key,
    required this.status,
    this.isCancelledByClient = false,
    this.isTimeUp = false,
  });

  factory BookingStatusBadge.fromBooking(Booking booking, {Key? key}) {
    final now = DateTime.now().toUtc().add(booking.serverClockOffset);
    final endUtc = booking.endDateTime?.toUtc();
    final expired =
        booking.status == BookingStatus.inProgress &&
        !booking.isOpenEnded &&
        endUtc != null &&
        !endUtc.isAfter(now);
    return BookingStatusBadge(
      key: key,
      status: booking.status,
      isCancelledByClient: booking.isCancelledByClient,
      isTimeUp: expired,
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (isTimeUp) {
      return StatusBadge.danger(AppStrings.timeUp.toUpperCase());
    }
    if (isCancelledByClient) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: AppColorTokens.of(context).danger.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppColorTokens.of(context).danger.withValues(alpha: 0.6),
          ),
        ),
        child: Text(
          AppStrings.cancelledByClientAfterApproval.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppColorTokens.of(context).danger,
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
      );
    }

    switch (status) {
      case BookingStatus.pendingVerification:
        return StatusBadge.warning(
          AppStrings.pendingVerification.toUpperCase(),
        );
      case BookingStatus.pending:
        return StatusBadge.warning(AppStrings.pending.toUpperCase());
      case BookingStatus.upcoming:
        return StatusBadge.info(AppStrings.upcoming.toUpperCase());
      case BookingStatus.inProgress:
        return StatusBadge.success(AppStrings.inProgress.toUpperCase());
      case BookingStatus.completed:
        return StatusBadge.success(AppStrings.completed.toUpperCase());
      case BookingStatus.cancelled:
        return StatusBadge.danger(AppStrings.cancelled.toUpperCase());
      case BookingStatus.rejected:
        return StatusBadge.danger(AppStrings.requestRejected.toUpperCase());
      case BookingStatus.noShow:
        return StatusBadge.danger(AppStrings.noShow.toUpperCase());
    }
  }
}
