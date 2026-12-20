import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/core/utils/operational_branch.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/open_time_session_dialog.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';

class RoomOccupancyAvailableSection extends StatelessWidget {
  final RoomEntity room;
  final String loungeId;

  const RoomOccupancyAvailableSection({
    super.key,
    required this.room,
    required this.loungeId,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final branch = room.openTimeEnabled ? context.operationalLounge() : null;
    final allowOpenTimePolicy =
        branch?.id == loungeId && branch?.allowOpenTimeSessions == true;

    final tokens = AppColorTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
          decoration: BoxDecoration(
            color: tokens.surfaceRaised,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            border: Border.all(
              color: tokens.success.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _priceRow(
                context,
                AppStrings.singlePriceLabel,
                room.pricePerHourSingle,
              ),
              const SizedBox(height: AppSpacingTokens.s4),
              _priceRow(
                context,
                AppStrings.multiPriceLabel,
                room.pricePerHourMulti,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s12),
        if (room.openTimeEnabled) ...[
          AppButton(
            text: AppStrings.openTime,
            icon: allowOpenTimePolicy
                ? Icons.all_inclusive_rounded
                : Icons.lock_outline_rounded,
            variant: AppButtonVariant.primary,
            height: 40,
            onPressed: allowOpenTimePolicy
                ? () {
                    showDialog(
                      context: context,
                      useRootNavigator: false,
                      builder: (_) => OpenTimeSessionDialog(room: room),
                    );
                  }
                : null,
          ),
          if (!allowOpenTimePolicy) ...[
            const SizedBox(height: AppSpacingTokens.s4),
            KazmoReasonLine(message: AppStrings.openTimeDisabledByPolicy),
          ],
          const SizedBox(height: AppSpacingTokens.s8),
        ],

        LayoutBuilder(
          builder: (context, constraints) {
            final quickBooking = AppButton(
              text: AppStrings.walkInBooking,
              icon: Icons.flash_on_rounded,
              variant: AppButtonVariant.primary,
              onPressed: () => showDialog(
                context: context,
                useRootNavigator: false,
                builder: (_) => AddBookingDialog(
                  loungeId: loungeId,
                  initialRoom: room,
                  quickMode: true,
                ),
              ),
            );
            final detailedBooking = AppButton(
              text: AppStrings.detailedBooking,
              icon: Icons.add_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: () => showDialog(
                context: context,
                useRootNavigator: false,
                builder: (_) =>
                    AddBookingDialog(loungeId: loungeId, initialRoom: room),
              ),
            );
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            if (constraints.maxWidth < 380 * scale) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  detailedBooking,
                  const SizedBox(height: 4),
                  quickBooking,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: quickBooking),
                const SizedBox(width: 8),
                Expanded(child: detailedBooking),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _priceRow(BuildContext context, String label, double rate) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypographyTokens.caption(
              color: tokens.ink2,
              isArabic: isArabic,
            ),
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s8),
        KazmoMoneyText(
          amount: rate.toStringAsFixed(0),
          currency: '${AppStrings.egp}/${AppStrings.perHour}',
          size: 14,
        ),
      ],
    );
  }
}
