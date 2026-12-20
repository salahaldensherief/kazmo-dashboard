import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_active_section.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_available_section.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_walk_in_section.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'room_equipment_artwork.dart';

class RoomOccupancyCard extends StatelessWidget {
  final RoomEntity room;
  final Booking? activeBooking;
  final String loungeId;
  final double width;
  final bool isStale;
  final bool isRefreshing;

  const RoomOccupancyCard({
    super.key,
    required this.room,
    this.activeBooking,
    required this.loungeId,
    this.width = 320,
    this.isStale = false,
    this.isRefreshing = false,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final activeBooking = this.activeBooking;
    final isOccupiedByApp =
        activeBooking != null && activeBooking.isBookingActive();
    final isOccupiedByWalkIn =
        room.status == RoomStatusEnum.occupied && !isOccupiedByApp;
    final isOccupied = isOccupiedByApp || isOccupiedByWalkIn;
    final isMaintenance = room.status == RoomStatusEnum.maintenance;
    final unavailable = !room.isAvailable && !isOccupied;

    Color borderColor = tokens.border;
    Color statusColor = tokens.success;
    KazmoTone statusTone = KazmoTone.success;
    IconData statusIcon = Icons.check_circle_outline;
    String statusText = 'room_available'.tr();

    if (isMaintenance || unavailable) {
      borderColor = tokens.warning.withValues(alpha: 0.45);
      statusColor = tokens.warning;
      statusTone = KazmoTone.warning;
      statusIcon = Icons.build_outlined;
      statusText = isMaintenance
          ? 'room_maintenance'.tr()
          : 'equipment_unavailable'.tr();
    } else if (isOccupied) {
      borderColor = tokens.danger.withValues(alpha: 0.5);
      statusColor = tokens.danger;
      statusTone = KazmoTone.danger;
      statusIcon = Icons.sports_esports;
      statusText = 'room_occupied'.tr();
    }

    return Container(
      width: width,
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: borderColor, width: isOccupied ? 1.5 : 1.0),
      ),
      child: ExcludeFocus(
        excluding: isStale || isRefreshing,
        child: IgnorePointer(
          ignoring: isStale || isRefreshing,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isRefreshing) const LinearProgressIndicator(minHeight: 2),
                  if (isStale)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        bottom: AppSpacingTokens.s8,
                      ),
                      child: Text(
                        'cashier.loadFailed'.tr(),
                        style: AppTypographyTokens.caption(
                          color: tokens.warning,
                          isArabic: isArabic,
                        ),
                      ),
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                room.isOpenArea
                                    ? Icons.grid_view_rounded
                                    : Icons.sports_esports_rounded,
                                size: 18,
                                color: isOccupied
                                    ? tokens.danger
                                    : tokens.accentInk,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  context.locale.languageCode == 'ar'
                                      ? (room.nameAr.isNotEmpty
                                            ? room.nameAr
                                            : room.nameEn)
                                      : (room.nameEn.isNotEmpty
                                            ? room.nameEn
                                            : room.nameAr),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypographyTokens.title(
                                    color: tokens.ink,
                                    isArabic: isArabic,
                                  ).copyWith(fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacingTokens.s8),
                        KazmoTag(
                          label: statusText,
                          tone: statusTone,
                          icon: statusIcon,
                          showDot: isOccupied,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacingTokens.s8),
                  RoomEquipmentHero(
                    room: room,
                    accent: statusColor,
                    booking: isOccupiedByApp ? activeBooking : null,
                  ),
                  const SizedBox(height: AppSpacingTokens.s8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (room.isOpenArea)
                        KazmoTag(
                          label: isArabic ? 'منطقة مفتوحة' : 'Open Area',
                          tone: KazmoTone.neutral,
                        ),
                      Text(
                        '${room.capacity} ${AppStrings.persons}',
                        style: AppTypographyTokens.overline(
                          color: tokens.inkMuted,
                          isArabic: isArabic,
                        ),
                      ),
                      if (room.requiresControllers)
                        Text(
                          '${room.controllersCount} ${AppStrings.controllers}',
                          style: AppTypographyTokens.overline(
                            color: tokens.inkMuted,
                            isArabic: isArabic,
                          ),
                        ),
                      if (room.requiresScreen &&
                          room.screenSize.isNotEmpty) ...[
                        Text(
                          '•',
                          style: AppTypographyTokens.overline(
                            color: tokens.inkMuted,
                            isArabic: isArabic,
                          ),
                        ),
                        Text(
                          room.screenSize,
                          style: AppTypographyTokens.overline(
                            color: tokens.accentInk,
                            isArabic: isArabic,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacingTokens.s8),
                ],
              ),
              _body(
                context,
                activeBooking,
                isOccupiedByApp,
                isOccupiedByWalkIn,
                isMaintenance,
                unavailable,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    Booking? activeBooking,
    bool isOccupiedByApp,
    bool isOccupiedByWalkIn,
    bool isMaintenance,
    bool unavailable,
  ) {
    if (isOccupiedByApp && activeBooking != null) {
      return RoomOccupancyActiveSection(
        activeBooking: activeBooking,
        room: room,
      );
    }
    if (isOccupiedByWalkIn) {
      return RoomOccupancyWalkInSection(room: room);
    }
    if (isMaintenance) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: _buildMaintenanceContent(context),
      );
    }
    if (unavailable) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Text('equipment_unavailable'.tr()),
      );
    }
    return RoomOccupancyAvailableSection(room: room, loungeId: loungeId);
  }

  Widget _buildMaintenanceContent(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
      decoration: BoxDecoration(
        color: tokens.warningSoft,
        borderRadius: AppRadiusTokens.controlBorderRadius,
      ),
      child: Row(
        children: [
          Icon(Icons.build_outlined, color: tokens.warning, size: 16),
          const SizedBox(width: AppSpacingTokens.s8),
          Expanded(
            child: AppText.body(
              'station_under_maintenance'.tr(),
              fontSize: 12,
              color: tokens.warning,
            ),
          ),
        ],
      ),
    );
  }
}
