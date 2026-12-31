import 'package:kazmo_dashboard/art_core/di/provider_scope.dart';
import 'package:kazmo_dashboard/core/utils/operational_branch.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import '../../../permissions/presentation/cubit/permissions_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_component_tokens.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'room_status_confirmation.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/categories/presentation/categories/category_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/widgets/room_dialog.dart';
import '../../domain/entities/room_entity.dart';
import '../cubit/room_cubit.dart';

class RoomsDataTable extends StatelessWidget {
  final List<RoomEntity> rooms;

  const RoomsDataTable({super.key, required this.rooms});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final colors = AppColorTokens.of(context);
    final ar = Directionality.of(context) == TextDirection.rtl;
    final user = context.watch<LoginCubit>().state.user;
    final permissions = context.watch<PermissionsCubit>();
    final loungeId = context.operationalLoungeId(watch: true) ?? '';
    final bool canEdit =
        user != null &&
        permissions.hasPermission(
          'rooms_manage',
          userRole: user.role.name,
          userId: user.id,
        );
    final roomCubit = context.read<RoomCubit>();
    final categoryCubit = context.read<CategoryCubit>();

    return DataTableWidget(
      mobileCardBuilder: (ctx, index) {
        final room = rooms[index];
        return _buildMobileRoomCard(
          ctx,
          room,
          canEdit,
          roomCubit,
          categoryCubit,
          loungeId,
        );
      },
      columns: [
        AppStrings.roomName,
        AppStrings.spaceType,
        AppStrings.pricePerHour,
        AppStrings.extraControllerPrice,
        AppStrings.status,
        if (canEdit) AppStrings.onlineToggle,
        if (canEdit) AppStrings.actions,
      ],
      rows: rooms
          .map(
            (room) => DataRow(
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        context.locale.languageCode == 'ar'
                            ? (room.nameAr.isNotEmpty
                                  ? room.nameAr
                                  : room.nameEn)
                            : (room.nameEn.isNotEmpty
                                  ? room.nameEn
                                  : room.nameAr),
                        style: AppTypographyTokens.bodyStrong(
                          color: colors.ink,
                          isArabic: ar,
                        ),
                      ),
                      if (room.nameEn.isNotEmpty &&
                          room.nameAr.isNotEmpty &&
                          room.nameEn != room.nameAr)
                        Text(
                          ar ? room.nameEn : room.nameAr,
                          style: AppTypographyTokens.body(
                            color: colors.ink2,
                            isArabic: ar,
                          ),
                        ),
                    ],
                  ),
                ),
                DataCell(
                  _getSpaceTypeBadge(
                    (room.spaceType?.trim().isNotEmpty ?? false)
                        ? room.spaceType
                        : room.spaceTypeId,
                  ),
                ),
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${AppStrings.singlePrice}: ${room.hourlyRateSingle.toStringAsFixed(0)} ${AppStrings.egpPerHour}',
                        style: AppTypographyTokens.bodyStrong(
                          color: colors.ink,
                          isArabic: ar,
                        ),
                      ),
                      Text(
                        '${AppStrings.multiPrice}: ${room.hourlyRateMulti.toStringAsFixed(0)} ${AppStrings.egpPerHour}',
                        style: AppTypographyTokens.body(
                          color: colors.ink2,
                          isArabic: ar,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    '+${room.extraControllerPrice.toStringAsFixed(0)} ${AppStrings.egpPerHour}',
                    style: AppTypographyTokens.body(
                      color: colors.ink2,
                      isArabic: ar,
                    ),
                  ),
                ),
                DataCell(_getStatusBadge(room.status)),
                if (canEdit)
                  DataCell(
                    Switch(
                      value: room.status == RoomStatusEnum.available,
                      activeThumbColor: colors.accent,
                      onChanged: room.status == RoomStatusEnum.occupied
                          ? null
                          : (_) => _toggleStatus(context, roomCubit, room),
                    ),
                  ),
                if (canEdit)
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          tooltip: AppStrings.editRoom,
                          icon: Icon(
                            Icons.edit_outlined,
                            color: colors.inkSecondary,
                            size: AppComponentTokens.buttonIconSize,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () => _showEditDialog(
                            context,
                            roomCubit,
                            categoryCubit,
                            loungeId,
                            room,
                          ),
                        ),
                        IconButton(
                          tooltip: AppStrings.delete,
                          icon: Icon(
                            Icons.delete_outline,
                            color: colors.danger,
                            size: AppComponentTokens.buttonIconSize,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () =>
                              _confirmDelete(context, roomCubit, room),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          )
          .toList(),
    );
  }

  Widget _buildMobileRoomCard(
    BuildContext context,
    RoomEntity room,
    bool canEdit,
    RoomCubit cubit,
    CategoryCubit categoryCubit,
    String loungeId,
  ) {
    final colors = AppColorTokens.of(context);
    final ar = Directionality.of(context) == TextDirection.rtl;
    final isOccupied = room.status == RoomStatusEnum.occupied;
    final isAvailable = room.status == RoomStatusEnum.available;

    return Container(
      padding: const EdgeInsets.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(
          color: isOccupied
              ? colors.danger.withValues(alpha: 0.45)
              : colors.border,
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: AppSpacingTokens.s8,
            children: [
              Expanded(
                child: Text(
                  context.locale.languageCode == 'ar'
                      ? (room.nameAr.isNotEmpty ? room.nameAr : room.nameEn)
                      : (room.nameEn.isNotEmpty ? room.nameEn : room.nameAr),
                  style: AppTypographyTokens.bodyStrong(
                    color: colors.ink,
                    isArabic: ar,
                  ),
                ),
              ),
              _getSpaceTypeBadge(
                (room.spaceType?.trim().isNotEmpty ?? false)
                    ? room.spaceType
                    : room.spaceTypeId,
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s8),

          Wrap(
            spacing: AppSpacingTokens.s12,
            runSpacing: AppSpacingTokens.s8,
            children: [
              Text(
                '${AppStrings.singlePrice}: ${room.hourlyRateSingle.toStringAsFixed(0)} ${AppStrings.egpPerHour}',
                style: AppTypographyTokens.body(
                  color: colors.ink2,
                  isArabic: ar,
                ),
              ),
              Text(
                '${AppStrings.multiPrice}: ${room.hourlyRateMulti.toStringAsFixed(0)} ${AppStrings.egpPerHour}',
                style: AppTypographyTokens.body(
                  color: colors.ink2,
                  isArabic: ar,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s12),

          Wrap(
            spacing: AppSpacingTokens.s12,
            runSpacing: AppSpacingTokens.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _getStatusBadge(room.status),
              if (canEdit)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        AppStrings.onlineAvailable,
                        style: AppTypographyTokens.label(
                          color: colors.ink2,
                          isArabic: ar,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacingTokens.s4),
                    Switch(
                      value: isAvailable,
                      activeThumbColor: colors.accent,
                      onChanged: isOccupied
                          ? null
                          : (_) => _toggleStatus(context, cubit, room),
                    ),
                  ],
                ),
            ],
          ),
          if (canEdit) ...[
            const SizedBox(height: AppSpacingTokens.s12),
            Divider(color: colors.border),
            const SizedBox(height: AppSpacingTokens.s8),
            Row(
              children: [
                IconButton(
                  tooltip: AppStrings.editRoom,
                  icon: Icon(
                    Icons.edit_outlined,
                    color: colors.inkSecondary,
                    size: AppComponentTokens.buttonIconSize,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _showEditDialog(
                    context,
                    cubit,
                    categoryCubit,
                    loungeId,
                    room,
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.delete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: colors.danger,
                    size: AppComponentTokens.buttonIconSize,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _confirmDelete(context, cubit, room),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    RoomCubit cubit,
    CategoryCubit categoryCubit,
    String loungeId,
    RoomEntity room,
  ) {
    final guard = BranchOperationGuard.capture(context, loungeId);
    if (room.loungeId != loungeId || !guard.canManageRooms) return;
    final loginCubit = context.read<LoginCubit>();
    final permissionsCubit = context.read<PermissionsCubit>();
    showDialog(
      context: context,
      builder: (_) => MultiBlocProviderScope(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider.value(value: categoryCubit),
          BlocProvider.value(value: loginCubit),
          BlocProvider.value(value: permissionsCubit),
        ],
        child: RoomDialog(
          loungeId: loungeId,
          canSubmit: () => guard.canManageRooms,
          room: room,
          categoryCubit: categoryCubit,
          onSave: (updatedRoom) => cubit.updateRoom(updatedRoom),
        ),
      ),
    );
  }

  Future<void> _toggleStatus(
    BuildContext context,
    RoomCubit cubit,
    RoomEntity room,
  ) async {
    final guard = BranchOperationGuard.capture(context, room.loungeId);
    if (!guard.canManageRooms || room.status == RoomStatusEnum.occupied) return;
    if (room.status == RoomStatusEnum.available &&
        !await confirmRoomStatus(context, room.nameEn, room.nameAr)) {
      return;
    }
    if (!context.mounted || cubit.isClosed || !guard.canManageRooms) return;
    if (!cubit.state.rooms.any(
      (current) => current.id == room.id && current.status == room.status,
    )) {
      return;
    }
    await cubit.toggleRoomStatus(room.id, room.status);
  }

  void _confirmDelete(
    BuildContext context,
    RoomCubit cubit,
    RoomEntity room,
  ) async {
    final guard = BranchOperationGuard.capture(context, room.loungeId);
    if (!guard.canManageRooms) return;
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.deleteConfirmation,
      message: '${AppStrings.deleteWarning} "${room.nameEn}"?',
      confirmText: AppStrings.delete,
      confirmColor: AppColorTokens.of(context).danger,
    );

    if (confirmed == true &&
        context.mounted &&
        !cubit.isClosed &&
        guard.canManageRooms) {
      cubit.deleteRoom(room.id);
    }
  }

  Widget _getStatusBadge(RoomStatusEnum status) {
    switch (status) {
      case RoomStatusEnum.available:
        return StatusBadge.success(AppStrings.availableStatus);
      case RoomStatusEnum.maintenance:
        return StatusBadge.warning(AppStrings.maintenanceStatus);
      case RoomStatusEnum.occupied:
        return StatusBadge.danger(AppStrings.occupiedStatus);
    }
  }

  Widget _getSpaceTypeBadge(String? type) {
    final trimmed = type?.trim() ?? '';
    final typeLower = trimmed.toLowerCase();
    if (typeLower.contains('open') ||
        typeLower.contains('صالة') ||
        typeLower == 'open_area') {
      return StatusBadge.info(AppStrings.openArea);
    } else if (typeLower.contains('vip') ||
        typeLower.contains('فيب') ||
        typeLower == 'vip_room') {
      return StatusBadge.warning(AppStrings.vipRoom);
    } else if (typeLower == 'vr' || typeLower.contains('vr')) {
      return StatusBadge.info('VR');
    } else if (typeLower.isEmpty ||
        typeLower.contains('standard') ||
        typeLower.contains('private') ||
        typeLower.contains('console') ||
        typeLower.contains('عادية') ||
        typeLower == 'standard_room') {
      return StatusBadge.secondary(AppStrings.standardRoom);
    } else {
      return StatusBadge.neutral(trimmed);
    }
  }
}
