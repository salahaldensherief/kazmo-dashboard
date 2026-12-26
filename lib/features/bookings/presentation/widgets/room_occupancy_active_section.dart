import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/extend_session_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/room_occupancy_requests_badge.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/session_financial_summary.dart';
import 'package:kazmo_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';

class RoomOccupancyActiveSection extends StatefulWidget {
  final Booking activeBooking;
  final RoomEntity room;

  const RoomOccupancyActiveSection({
    super.key,
    required this.activeBooking,
    required this.room,
  });

  @override
  State<RoomOccupancyActiveSection> createState() =>
      _RoomOccupancyActiveSectionState();
}

class _RoomOccupancyActiveSectionState
    extends State<RoomOccupancyActiveSection> {
  bool _isCompleting = false;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final activeBooking = widget.activeBooking;
    final room = widget.room;
    final phone = activeBooking.userPhone;
    final isOpenTime = activeBooking.isOpenEnded;
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Customer Info Box
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
          decoration: BoxDecoration(
            color: tokens.surfaceRaised,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 2),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: tokens.accentInk,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                  Expanded(
                    child: Text(
                      activeBooking.userName ?? AppStrings.anonymous,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.label(
                        color: tokens.ink,
                        isArabic: isArabic,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s8),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacingTokens.s8,
                  vertical: AppSpacingTokens.s4,
                ),
                decoration: BoxDecoration(
                  color: tokens.accentSoft,
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  border: Border.all(color: tokens.accentBorder),
                ),
                child: Text(
                  isOpenTime
                      ? 'cashier.awaitingFinal'.tr()
                      : '${'cashier.serverTotal'.tr()}: ${activeBooking.totalPrice.toStringAsFixed(2)} ${AppStrings.egp}',
                  style: AppTypographyTokens.caption(
                    color: tokens.ink,
                    isArabic: isArabic,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s8),
              Wrap(
                spacing: AppSpacingTokens.s12,
                runSpacing: AppSpacingTokens.s4,
                children: [
                  for (final entry in [
                    if (activeBooking.creditApplied > 0)
                      MapEntry(
                        AppStrings.loungeCreditApplied,
                        '-${activeBooking.creditApplied.toStringAsFixed(2)} ${AppStrings.egp}',
                      ),
                    MapEntry(
                      'cashier.collected'.tr(),
                      SessionFinancialSummary.formatCollected(activeBooking),
                    ),
                    MapEntry(
                      'cashier.due'.tr(),
                      SessionFinancialSummary.formatDue(activeBooking),
                    ),
                  ])
                    Text(
                      '${entry.key}: ${entry.value}',
                      style: AppTypographyTokens.overline(
                        color: tokens.ink2,
                        isArabic: isArabic,
                      ),
                    ),
                ],
              ),
              if (phone != null && phone.isNotEmpty) ...[
                const SizedBox(height: AppSpacingTokens.s8),
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      color: tokens.accentInk,
                      size: 14,
                    ),
                    const SizedBox(width: AppSpacingTokens.s4),
                    Text(
                      phone,
                      style: AppTypographyTokens.caption(
                        color: tokens.accentInk,
                        isArabic: isArabic,
                      ),
                    ),
                    const SizedBox(width: AppSpacingTokens.s4),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: phone));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppStrings.phoneCopied),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      borderRadius: AppRadiusTokens.controlBorderRadius,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(2),
                        child: Icon(
                          Icons.copy_rounded,
                          size: 14,
                          color: tokens.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s12),

        RoomOccupancyRequestsBadge(booking: activeBooking, room: room),
        const SizedBox(height: AppSpacingTokens.s12),

        // Action Buttons: Details & Extend
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              text: AppStrings.bookingAndClientDetails,
              icon: Icons.info_outline_rounded,
              variant: AppButtonVariant.outlined,
              height: 44,
              onPressed: () {
                BookingDetailsDialog.show(context, booking: activeBooking);
              },
            ),
            const SizedBox(height: AppSpacingTokens.s8),
            AppButton(
              text: isOpenTime
                  ? AppStrings.completeAndCalculate
                  : AppStrings.extendTime,
              icon: isOpenTime
                  ? Icons.price_check_rounded
                  : Icons.add_alarm_rounded,
              variant: AppButtonVariant.primary,
              height: 44,
              isLoading: isOpenTime && _isCompleting,
              onPressed: (isOpenTime && _isCompleting)
                  ? null
                  : (isOpenTime
                        ? () => _completeOpenTimeSession(context)
                        : () =>
                              ExtendSessionDialog.show(context, activeBooking)),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _completeOpenTimeSession(BuildContext context) async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);

    try {
      final bookingCubit = context.read<BookingCubit>();
      final roomCubit = context.read<RoomCubit>();
      final result = await bookingCubit.completeOpenTimeSession(
        widget.activeBooking.id,
      );

      if (!context.mounted) return;

      if (result == null) {
        final message =
            bookingCubit.state.errorMessage ??
            AppStrings.failedToCompleteOpenTime;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColorTokens.of(context).danger,
          ),
        );
        return;
      }

      roomCubit.watchRooms(widget.activeBooking.loungeId, forceRefresh: true);
      final total = result['final_total'];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            total == null
                ? AppStrings.openTimeCompletedSuccess
                : '${AppStrings.openTimeCompletedSuccess}. ${AppStrings.totalPrice}: $total ${AppStrings.egp}',
          ),
          backgroundColor: AppColorTokens.of(context).success,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
    }
  }
}
