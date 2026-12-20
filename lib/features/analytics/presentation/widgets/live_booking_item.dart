import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';

class LiveBookingItem extends StatelessWidget {
  final Booking booking;

  const LiveBookingItem({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final statusStr = booking.status.toDbString();

    return Row(
      children: [
        CircleAvatar(
          radius: 20.r,
          backgroundColor: AppColorTokens.of(context).accentInk.withValues(alpha: 0.1),
          child: Icon(
            Icons.person_outline,
            color: AppColorTokens.of(context).accentInk,
            size: 20.r,
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.subHeading(
                booking.userName ?? 'User ${booking.userId.substring(0, 5)}',
                fontSize: 14.sp,
              ),
              AppText.body(
                '${booking.roomName} • ${booking.startTime}',
                fontSize: 12.sp,
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: _getStatusColor(context, statusStr).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(4.r),
          ),
          child: AppText.body(
            statusStr.toUpperCase(),
            color: _getStatusColor(context, statusStr),
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(width: 16.w),
        _buildAction(context),
      ],
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    switch (status) {
      case 'pending':
        return AppColorTokens.of(context).warning;
      case 'upcoming':
        return AppColorTokens.of(context).accentInk;
      case 'completed':
        return AppColorTokens.of(context).success;
      case 'cancelled':
        return AppColorTokens.of(context).danger;
      default:
        return AppColorTokens.of(context).accentInk;
    }
  }

  Widget _buildAction(BuildContext context) {
    if (booking.status == BookingStatus.pending) {
      return AppButton(
        text: AppStrings.approve,
        onPressed: () =>
            context.read<BookingCubit>().approveBooking(booking.id),
        variant: AppButtonVariant.primary,
        backgroundColor: AppColorTokens.of(context).success,
        icon: Icons.check_circle_outline_rounded,
      );
    }

    if (booking.status == BookingStatus.upcoming &&
        booking.paymentStatus == PaymentStatus.unpaid) {
      return AppButton(
        text: AppStrings.confirmCash,
        onPressed: () => context.read<BookingCubit>().confirmCashPayment(
          booking.id,
          shiftId: context.read<ShiftCubit>().state.activeShift?.id,
        ),
        variant: AppButtonVariant.primary,
        backgroundColor: AppColorTokens.of(context).accent,
        foregroundColor: AppColorTokens.of(context).onAccent,
        icon: Icons.payments_rounded,
      );
    }

    return const SizedBox.shrink();
  }
}
