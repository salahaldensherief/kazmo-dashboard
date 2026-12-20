import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';

import 'add_booking_dialog.dart';

class RoomOccupancyWalkInSection extends StatelessWidget {
  final RoomEntity room;

  const RoomOccupancyWalkInSection({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
          decoration: BoxDecoration(
            color: tokens.danger.withValues(alpha: 0.1),
            borderRadius: AppRadiusTokens.controlBorderRadius,
            border: Border.all(color: tokens.danger.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.directions_walk_rounded,
                color: tokens.danger,
                size: 18,
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.walkInBooking,
                      style: AppTypographyTokens.caption(
                        color: tokens.danger,
                        isArabic: isArabic,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      AppStrings.roomOccupiedByWalkIn,
                      style: AppTypographyTokens.overline(
                        color: tokens.ink2,
                        isArabic: isArabic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s12),
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: AppStrings.bookingAndClientDetails,
                icon: Icons.play_arrow_rounded,
                variant: AppButtonVariant.primary,
                height: 40,
                onPressed: () {
                  showDialog(
                    context: context,
                    useRootNavigator: false,
                    builder: (_) => AddBookingDialog(
                      loungeId: room.loungeId,
                      initialRoom: room,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacingTokens.s8),
            BlocBuilder<RoomCubit, RoomState>(
              buildWhen: (prev, curr) =>
                  prev.isRoomUpdating(room.id) != curr.isRoomUpdating(room.id),
              builder: (context, roomState) {
                final isUpdating = roomState.isRoomUpdating(room.id);
                return AppButton(
                  text: AppStrings.vacateRoom,
                  icon: Icons.check_circle_outline_rounded,
                  variant: AppButtonVariant.outlined,
                  height: 40,
                  isLoading: isUpdating,
                  onPressed: isUpdating
                      ? null
                      : () {
                          context.read<RoomCubit>().toggleWalkInStatus(
                            room.id,
                            room.status,
                          );
                        },
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
