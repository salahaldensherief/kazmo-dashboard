import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/di/provider_scope.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/core/di/di.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/dashboard_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/extension_availability.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card_customer_row.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card_financial_row.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_products_preview.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/live_session_card_actions.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/live_session_card_header.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/live_session_requests_badge.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/live_session_timer_box.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/room_discount_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/session_time_builder.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/session_time_selector.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/station_control_drawer.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/swap_room_dialog.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';

/// Interactive UI Card Widget for live active gaming sessions.
/// Listens to global SessionTickerScope without running individual timers.
class LiveSessionCard extends StatefulWidget {
  final Booking booking;
  final VoidCallback? onEndSession;
  final VoidCallback? onExtendSession;
  final Function(int additionalMinutes)? onExtendMinutes;
  final double? width;

  const LiveSessionCard({
    super.key,
    required this.booking,
    this.onEndSession,
    this.onExtendSession,
    this.onExtendMinutes,
    this.width,
  });

  @override
  State<LiveSessionCard> createState() => _LiveSessionCardState();
}

class _LiveSessionCardState extends State<LiveSessionCard> {
  bool _isHovered = false;

  void _openStationControl() {
    StationControlDrawer.show(context, booking: widget.booking);
  }

  void _showSwapRoomDialog(BuildContext context) {
    final bookings = context.read<BookingCubit>();
    final login = context.read<LoginCubit>();
    final existingRooms = context.read<RoomCubit?>();
    final rooms =
        existingRooms ?? (sl.isRegistered<RoomCubit>() ? sl<RoomCubit>() : null);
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
          bookingId: widget.booking.id,
          currentRoomId: widget.booking.roomId,
        ),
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

  Future<void> _handleExtendMinutes(int minutes) async {
    if (widget.onExtendMinutes != null) {
      widget.onExtendMinutes!(minutes);
      return;
    }

    final bookingCubit = context.read<BookingCubit>();
    final localCheck = ExtensionAvailability.checkLocal(
      current: widget.booking,
      additionalMinutes: minutes,
      roomBookings: bookingCubit.state.bookings,
    );
    if (!localCheck.available) {
      final conflictTime = localCheck.nextStartTime ?? '--:--';
      final maxMins = localCheck.maxAvailableMinutes;
      final detail = (maxMins != null && maxMins > 0)
          ? ' ${AppStrings.extensionConflictMaxMinutes(maxMins)}'
          : ' ${AppStrings.extensionConflictNoMinutes}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.extensionConflictBlocked(conflictTime)}$detail',
          ),
          backgroundColor: AppColorTokens.of(context).danger,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    final dashboardCubit = context.read<DashboardCubit>();
    final success = await dashboardCubit.extendSession(
      widget.booking.id,
      minutes,
    );
    if (!mounted) return;

    if (success) {
      bookingCubit.startWatchingBookings(
        loungeId: widget.booking.loungeId,
        forceRefresh: true,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.timeExtendedSuccess),
          backgroundColor: AppColorTokens.of(context).success,
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      final errorMsg =
          dashboardCubit.state.errorMessage ?? AppStrings.extendFallbackError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColorTokens.of(context).danger,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return SessionTimeSelector<int>(
      select: (now) {
        final booking = widget.booking;
        if (booking.isSessionExpired(now)) return 2;
        return !booking.isOpenEnded &&
                booking.remainingDuration(now).inMinutes <= 10
            ? 1
            : 0;
      },
      builder: _buildCard,
    );
  }

  Widget _buildCard(BuildContext context, int phase) {
    final booking = widget.booking;
    final isExpired = phase == 2;

    final Color accent = isExpired
        ? AppColorTokens.of(context).danger
        : (phase == 1 ? AppColorTokens.of(context).warning : AppColorTokens.of(context).accentInk);

    final Color borderColor = _isHovered
        ? accent.withValues(alpha: 0.9)
        : (isExpired
              ? AppColorTokens.of(context).danger.withValues(alpha: 0.7)
              : accent.withValues(alpha: 0.3));

    return MouseRegion(
      onEnter: (_) {
        if (mounted && !_isHovered) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _isHovered = true);
          });
        }
      },
      onExit: (_) {
        if (mounted && _isHovered) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _isHovered = false);
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: widget.width ?? 320.w,
        transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
        decoration: BoxDecoration(
          color: AppColorTokens.of(context).surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: borderColor,
            width: _isHovered || isExpired ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isExpired
                  ? AppColorTokens.of(context).danger.withValues(alpha: _isHovered ? 0.22 : 0.12)
                  : accent.withValues(alpha: _isHovered ? 0.18 : 0.08),
              blurRadius: _isHovered ? 14 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15.r),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _openStationControl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LiveSessionCardHeader(
                    booking: booking,
                    accent: accent,
                    onSwapRoom: () => _showSwapRoomDialog(context),
                    onOpenStationControl: _openStationControl,
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 12.h,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BookingCardCustomerRow(booking: booking),
                            SizedBox(height: 12.h),
                            SessionTimeBuilder(
                              builder: (context, now) => LiveSessionTimerBox(
                                booking: booking,
                                accent: accent,
                                isExpired: booking.isSessionExpired(now),
                                remaining: booking.remainingDuration(now),
                                onOpenStationControl: _openStationControl,
                                onExtendMinutes: _handleExtendMinutes,
                              ),
                            ),
                            LiveSessionRequestsBadge(booking: booking),
                            BookingProductsPreview(
                              booking: booking,
                              maxVisibleItems: 2,
                            ),
                            SizedBox(height: 12.h),
                            Container(
                              height: 1,
                              color: AppColorTokens.of(context).border.withValues(
                                alpha: 0.6,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            BookingCardFinancialRow(
                              booking: booking,
                              isPaid:
                                  booking.paymentStatus == PaymentStatus.paid,
                              onShowDiscount: () =>
                                  _showDiscountDialog(context),
                            ),
                            SizedBox(height: 12.h),
                            LiveSessionCardActions(
                              booking: booking,
                              onEndSession: widget.onEndSession,
                              onExtendSession: widget.onExtendSession,
                              onExtendMinutes: widget.onExtendMinutes,
                            ),
                          ],
                        ),
                      ),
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
