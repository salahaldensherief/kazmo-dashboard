import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/art_core/widgets/live_indicator_badge.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

class BookingsCockpitStatsBar extends StatelessWidget {
  final String loungeId;
  final dynamic userLounge;
  final VoidCallback onNewBooking;
  final VoidCallback? onOpenRequests;

  const BookingsCockpitStatsBar({
    super.key,
    required this.loungeId,
    required this.userLounge,
    required this.onNewBooking,
    this.onOpenRequests,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<BookingCubit, BookingState>(
      buildWhen: (prev, curr) =>
          prev.bookings != curr.bookings || prev.status != curr.status,
      builder: (context, bookingState) {
        return BlocBuilder<ShiftCubit, ShiftState>(
          buildWhen: (prev, curr) => prev.activeShift != curr.activeShift,
          builder: (context, shiftState) {
            final activeShift = shiftState.activeShift;
            final activeCount = bookingState.runningSessionCount;
            final pendingCount = bookingState.pendingBookings.length;
            final completedBookingValue = bookingState.currentShiftRevenue(
              activeShift: activeShift,
              userLounge: userLounge,
            );
            final tokens = AppColorTokens.of(context);
            final metrics = [
              _Metric(label: AppStrings.activeSessions, value: '$activeCount'),
              _Metric(
                label: AppStrings.pendingRequests,
                value: '$pendingCount',
              ),
              _Metric(
                label: AppStrings.displayedCompletedBookingValue,
                value: completedBookingValue.toStringAsFixed(0),
                currency: AppStrings.egp,
              ),
            ];
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide =
                    constraints.maxWidth >=
                    760 * MediaQuery.textScalerOf(context).scale(14) / 14;
                final newBooking = AppButton(
                  text: AppStrings.newBooking,
                  icon: Icons.add_rounded,
                  variant: AppButtonVariant.primary,
                  height: 44,
                  onPressed: onNewBooking,
                );
                return Container(
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    borderRadius: AppRadiusTokens.cardBorderRadius,
                    border: Border.all(color: tokens.border),
                  ),
                  padding: const EdgeInsetsDirectional.all(
                    AppSpacingTokens.s16,
                  ),
                  child: wide
                      ? Row(
                          children: [
                            const LiveIndicatorBadge(),
                            const SizedBox(width: AppSpacingTokens.s24),
                            for (final metric in metrics)
                              Expanded(child: metric),
                            newBooking,
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: AppSpacingTokens.s12,
                              runSpacing: AppSpacingTokens.s8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const LiveIndicatorBadge(),
                                if (onOpenRequests != null)
                                  IconButton(
                                    tooltip: AppStrings.pendingRequests,
                                    onPressed: onOpenRequests,
                                    icon: const Icon(
                                      Icons.notifications_active_outlined,
                                    ),
                                  ),
                                newBooking,
                              ],
                            ),
                            Divider(height: AppSpacingTokens.s24, color: tokens.border),
                            Wrap(
                              spacing: AppSpacingTokens.s24,
                              runSpacing: AppSpacingTokens.s12,
                              children: metrics,
                            ),
                          ],
                        ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.currency,
  });

  final String label;
  final String value;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final unit = currency;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTypographyTokens.caption(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: 2),
        if (unit != null)
          KazmoMoneyText(amount: value, currency: unit, size: 20)
        else
          KazmoNumText(value, size: 20, weight: FontWeight.w700),
      ],
    );
  }
}
