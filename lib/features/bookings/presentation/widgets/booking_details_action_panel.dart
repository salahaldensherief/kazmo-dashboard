import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'manual_payment_verification_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'swap_room_dialog.dart';
import '../../../analytics/presentation/dashboard_cubit.dart';
import '../../../auth/presentation/login/login_cubit.dart';
import '../../../permissions/presentation/cubit/permissions_cubit.dart';
import '../../../../art_core/di/provider_scope.dart';
import '../../../../core/di/di.dart';
import '../../../../core/utils/permission_extension.dart';
import '../../../../art_core/widgets/app_dialog.dart';
import '../../domain/services/booking_schedule.dart';
import 'session_time_builder.dart';

class BookingDetailsActionPanel extends StatefulWidget {
  final Booking booking;
  final bool isLoading;
  final VoidCallback onConfirmCashPayment;

  const BookingDetailsActionPanel({
    super.key,
    required this.booking,
    required this.isLoading,
    required this.onConfirmCashPayment,
  });

  @override
  State<BookingDetailsActionPanel> createState() =>
      _BookingDetailsActionPanelState();
}

class _BookingDetailsActionPanelState extends State<BookingDetailsActionPanel> {
  bool _busy = false;
  bool _confirming = false;
  Booking get booking => widget.booking;
  bool get isLoading => widget.isLoading || _busy;

  Future<void> _run(Future<bool> Function() action) async {
    if (isLoading) return;
    setState(() => _busy = true);
    try {
      final success = await action();
      if (!mounted) return;
      if (success) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.read<BookingCubit>().state.errorMessage ??
                  AppStrings.actionFailed,
            ),
            backgroundColor: AppColorTokens.of(context).danger,
          ),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.actionFailed),
            backgroundColor: AppColorTokens.of(context).danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    if (isLoading ||
        _confirming ||
        !context.hasPermission('sessions_control')) {
      return;
    }
    _confirming = true;
    final tokens = AppColorTokens.of(context);
    final isUnpaid = booking.paymentStatus != PaymentStatus.paid;
    final paymentText = switch (booking.paymentStatus) {
      PaymentStatus.paid => AppStrings.paid,
      PaymentStatus.partial => AppStrings.partial,
      PaymentStatus.refunded => AppStrings.refunded,
      _ => AppStrings.unpaid,
    };
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (ctx) => AppDialog(
        title: AppStrings.confirmFinishSessionTitle,
        width: 440,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          const SizedBox(width: 12),
          AppButton(
            text: 'finish_and_bill_session'.tr(),
            variant: AppButtonVariant.success,
            icon: Icons.check_circle_outline_rounded,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.confirmFinishSessionBody(
                customer: booking.userName ?? AppStrings.anonymous,
                room: booking.roomName.isNotEmpty
                    ? booking.roomName
                    : AppStrings.roomLabel,
                total: booking.totalPrice.toStringAsFixed(2),
                payment: paymentText,
              ),
              style: TextStyle(color: tokens.ink, fontSize: 14, height: 1.5),
            ),
            if (isUnpaid) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: tokens.warning.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: tokens.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.confirmFinishUnpaidWarning,
                        style: TextStyle(
                          color: tokens.warning,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
    _confirming = false;
    if (!mounted || confirmed != true) return;

    await _run(() async {
      if (!context.hasPermission('sessions_control')) return false;
      if (!booking.isOpenTime) {
        return context.read<DashboardCubit>().endSession(booking.id);
      }
      final result = await context.read<BookingCubit>().completeOpenTimeSession(
        booking.id,
      );
      return result?['success'] == true &&
          result?['booking_id'] == booking.id &&
          result?['status'] == 'completed';
    });
  }

  void _openSwapRoomDialog(BuildContext context) {
    final bookings = context.read<BookingCubit>();
    final login = context.read<LoginCubit>();
    final existingRooms = context.read<RoomCubit?>();
    final rooms =
        existingRooms ??
        (sl.isRegistered<RoomCubit>() ? sl<RoomCubit>() : null);
    if (rooms == null) return;
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => MultiBlocProviderScope(
        providers: [
          BlocProvider.value(value: bookings),
          BlocProvider.value(value: login),
          BlocProvider.value(value: rooms),
        ],
        child: SwapRoomDialog(
          bookingId: booking.id,
          currentRoomId: booking.roomId,
        ),
      ),
    );
  }

  Future<void> _cancel() async {
    if (isLoading || _confirming || !context.hasPermission('bookings.manage')) {
      return;
    }
    _confirming = true;
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.cancelBooking,
      message: 'cancel_booking_confirmation'.tr(),
    );
    _confirming = false;
    if (!mounted ||
        confirmed != true ||
        !context.hasPermission('bookings.manage')) {
      return;
    }
    await _run(() => context.read<BookingCubit>().rejectBooking(booking.id));
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    context.select((PermissionsCubit? cubit) => cubit?.state);
    context.select((LoginCubit? cubit) => cubit?.state.user);
    final cubit = context.read<BookingCubit>();
    final isPending = booking.status == BookingStatus.pending;
    final isInProgress = booking.status == BookingStatus.inProgress;
    final isUpcoming = booking.status == BookingStatus.upcoming;
    final isUnpaid = booking.paymentStatus != PaymentStatus.paid;

    if (isLoading) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(8.0),
          child: CircularProgressIndicator(
            color: AppColorTokens.of(context).accentInk,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isPending)
          AppButton(
            width: double.infinity,
            text: 'accept_booking_now'.tr(),
            variant: AppButtonVariant.success,
            icon: Icons.check_circle_outline_rounded,
            height: 40.h,
            onPressed: context.hasPermission('bookings.manage')
                ? () => _run(() => cubit.approveBooking(booking.id))
                : null,
          ),
        if (booking.canStartSession)
          SessionTimeBuilder(
            builder: (context, now) {
              if (!BookingSchedule.canStart(booking.startDateTime, now)) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(top: isPending ? 8.h : 0),
                child: AppButton(
                  width: double.infinity,
                  text: 'start_session_now'.tr(),
                  variant: AppButtonVariant.success,
                  icon: Icons.play_arrow_rounded,
                  height: 40.h,
                  onPressed: context.hasPermission('sessions_control')
                      ? () => _run(() => cubit.startBookingSession(booking.id))
                      : null,
                ),
              );
            },
          ),
        if (isInProgress)
          AppButton(
            width: double.infinity,
            text: 'finish_and_bill_session'.tr(),
            variant: AppButtonVariant.primary,
            backgroundColor: AppColorTokens.of(context).warning,
            foregroundColor: AppColorTokens.of(context).onAccent,
            icon: Icons.receipt_long_rounded,
            height: 40.h,
            onPressed: context.hasPermission('sessions_control')
                ? _finish
                : null,
          ),
        if (booking.canVerifyNoDepositTransfer) ...[
          SizedBox(height: 8.h),
          AppButton(
            width: double.infinity,
            text: 'verify_final_transfer'.tr(),
            icon: Icons.verified_outlined,
            onPressed: context.hasPermission('billing_checkout')
                ? () => ManualPaymentVerificationDialog.show(context, booking)
                : null,
          ),
        ],
        if (isUnpaid && !isPending) ...[
          SizedBox(height: 8.h),
          AppButton(
            width: double.infinity,
            text: AppStrings.confirmCash,
            variant: AppButtonVariant.success,
            icon: Icons.payments_rounded,
            height: 40.h,
            onPressed: context.hasPermission('billing_checkout')
                ? widget.onConfirmCashPayment
                : null,
          ),
        ],
        SizedBox(height: 8.h),
        Row(
          children: [
            if (isInProgress || isUpcoming)
              Expanded(
                child: AppButton(
                  text: AppStrings.swapRoom,
                  variant: AppButtonVariant.outlined,
                  icon: Icons.swap_horiz_rounded,
                  height: 36.h,
                  onPressed: () => _openSwapRoomDialog(context),
                ),
              ),
            if (isInProgress || isUpcoming) SizedBox(width: 8.w),
            if (booking.status != BookingStatus.cancelled &&
                booking.status != BookingStatus.completed)
              Expanded(
                child: AppButton(
                  text: AppStrings.cancelBooking,
                  variant: AppButtonVariant.danger,
                  icon: Icons.cancel_outlined,
                  height: 36.h,
                  onPressed: context.hasPermission('bookings.manage')
                      ? _cancel
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
