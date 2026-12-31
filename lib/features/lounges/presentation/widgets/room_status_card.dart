import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_state.dart';

/// Displays server-backed room status matrix, without cosmetic local switches.
class RoomStatusCard extends StatelessWidget {
  const RoomStatusCard({super.key});

  RoomStatusEnum _effectiveStatus(RoomEntity room) =>
      room.status == RoomStatusEnum.occupied
      ? RoomStatusEnum.occupied
      : (!room.isAvailable ? RoomStatusEnum.maintenance : room.status);

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return BlocBuilder<RoomCubit, RoomState>(
      buildWhen: (previous, current) =>
          previous.rooms != current.rooms || previous.status != current.status,
      builder: (context, state) {
        int availableCount = 0;
        int occupiedCount = 0;
        int maintenanceCount = 0;
        for (final room in state.rooms) {
          switch (_effectiveStatus(room)) {
            case RoomStatusEnum.available:
              availableCount++;
            case RoomStatusEnum.occupied:
              occupiedCount++;
            case RoomStatusEnum.maintenance:
              maintenanceCount++;
          }
        }

        return Container(
          padding: const EdgeInsets.all(AppSpacingTokens.s16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadiusTokens.cardBorderRadius,
            border: Border.all(color: colors.border),
            boxShadow: colors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.successSoft,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: colors.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      Icons.grid_view_rounded,
                      color: colors.success,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'room_operational_status'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.title(
                        color: colors.ink,
                        isArabic: isArabic,
                      ).copyWith(fontSize: 16),
                    ),
                  ),
                ],
              ),
              if (state.rooms.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _FloorSummaryPill(
                      count: availableCount,
                      label: AppStrings.availableStatus,
                      color: colors.success,
                      bgColor: colors.successSoft,
                    ),
                    if (occupiedCount > 0)
                      _FloorSummaryPill(
                        count: occupiedCount,
                        label: AppStrings.occupiedStatus,
                        color: colors.purple,
                        bgColor: colors.purpleSoft,
                      ),
                    if (maintenanceCount > 0)
                      _FloorSummaryPill(
                        count: maintenanceCount,
                        label: AppStrings.maintenanceStatus,
                        color: colors.warning,
                        bgColor: colors.warningSoft,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacingTokens.s12),
              if (state.status == RoomStatus.failure)
                Text(
                  'dashboard_data_unavailable'.tr(),
                  style: TextStyle(color: colors.warning),
                )
              else if (state.status == RoomStatus.initial ||
                  state.status == RoomStatus.loading)
                const LinearProgressIndicator()
              else if (state.rooms.isEmpty)
                Text(
                  AppStrings.noRoomsAdded,
                  style: TextStyle(color: colors.inkSecondary),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useTwoCols = constraints.maxWidth >= 380;
                    const gap = 8.0;
                    final itemWidth = useTwoCols
                        ? (constraints.maxWidth - gap) / 2
                        : constraints.maxWidth;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (var i = 0; i < state.rooms.length; i++)
                          SizedBox(
                            width:
                                (useTwoCols &&
                                    state.rooms.length.isOdd &&
                                    i == state.rooms.length - 1)
                                ? constraints.maxWidth
                                : itemWidth,
                            child: _RoomStatusTile(
                              room: state.rooms[i],
                              status: _effectiveStatus(state.rooms[i]),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FloorSummaryPill extends StatelessWidget {
  const _FloorSummaryPill({
    required this.count,
    required this.label,
    required this.color,
    required this.bgColor,
  });

  final int count;
  final String label;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            '$count $label',
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomStatusTile extends StatelessWidget {
  const _RoomStatusTile({required this.room, required this.status});
  final RoomEntity room;
  final RoomStatusEnum status;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final (label, color, bgColor, icon) = switch (status) {
      RoomStatusEnum.available => (
        AppStrings.availableStatus,
        colors.success,
        colors.successSoft,
        Icons.check_circle_rounded,
      ),
      RoomStatusEnum.maintenance => (
        AppStrings.maintenanceStatus,
        colors.warning,
        colors.warningSoft,
        Icons.build_rounded,
      ),
      RoomStatusEnum.occupied => (
        AppStrings.occupiedStatus,
        colors.purple,
        colors.purpleSoft,
        Icons.sports_esports_rounded,
      ),
    };
    final preferred = context.locale.languageCode == 'ar'
        ? room.nameAr
        : room.nameEn;
    final fallback = context.locale.languageCode == 'ar'
        ? room.nameEn
        : room.nameAr;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: status == RoomStatusEnum.available
              ? colors.border
              : color.withValues(alpha: 0.34),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 22,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              preferred.trim().isEmpty ? fallback : preferred,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypographyTokens.label(
                color: colors.ink,
                isArabic: isArabic,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: AppRadiusTokens.pillBorderRadius,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 12),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
