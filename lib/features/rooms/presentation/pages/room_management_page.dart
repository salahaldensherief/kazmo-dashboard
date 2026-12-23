import 'package:kazmo_dashboard/core/utils/operational_branch.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_stat_tile.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:kazmo_dashboard/features/categories/presentation/categories/category_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/room_entity.dart';
import '../cubit/room_cubit.dart';
import '../cubit/room_state.dart';
import '../widgets/room_management_header.dart';
import '../widgets/room_table_section.dart';

class RoomManagementPage extends StatefulWidget {
  const RoomManagementPage({super.key});

  @override
  State<RoomManagementPage> createState() => _RoomManagementPageState();
}

class _RoomManagementPageState extends State<RoomManagementPage> {
  String? _loadedLoungeId;

  void _checkAndLoadRooms(BuildContext context, String loungeId) {
    if (!mounted || context.operationalLoungeId() != loungeId) return;
    if (loungeId.isNotEmpty && _loadedLoungeId != loungeId) {
      _loadedLoungeId = loungeId;
      context.read<RoomCubit>().watchRooms(loungeId);
      context.read<RoomCubit>().loadSpaceTypes();
      if (context.read<CategoryCubit>().state.activityTypes.isEmpty) {
        context.read<CategoryCubit>().loadCategories();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loungeId = context.operationalLoungeId() ?? '';
      _checkAndLoadRooms(context, loungeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocListener<PermissionsCubit, PermissionsState>(
      listenWhen: (prev, curr) => prev.loungeId != curr.loungeId,
      listener: (context, permissionState) {
        final loungeId = context.operationalLoungeId() ?? '';
        _checkAndLoadRooms(context, loungeId);
      },
      child: BlocBuilder<LoginCubit, LoginState>(
        builder: (context, loginState) {
          final loungeId = context.operationalLoungeId(watch: true) ?? '';

          if (loungeId.isNotEmpty && _loadedLoungeId != loungeId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _checkAndLoadRooms(context, loungeId);
            });
          }

          return DashboardLayout(
            title: AppStrings.rooms,
            activeRoute: 'Rooms',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RoomManagementHeader(loungeId: loungeId),
                const SizedBox(height: 18),
                BlocBuilder<RoomCubit, RoomState>(
                  buildWhen: (prev, curr) => prev.rooms != curr.rooms,
                  builder: (context, state) {
                    final colors = AppColorTokens.of(context);
                    final total = state.rooms.length;
                    final available = state.rooms
                        .where((r) => r.status == RoomStatusEnum.available)
                        .length;
                    final occupied = state.rooms
                        .where((r) => r.status == RoomStatusEnum.occupied)
                        .length;
                    final maintenance = state.rooms
                        .where((r) => r.status == RoomStatusEnum.maintenance)
                        .length;
                    final openTime = state.rooms
                        .where((r) => r.openTimeEnabled)
                        .length;

                    return KazmoStatStrip(
                      tiles: [
                        KazmoStatTile(
                          label: 'rooms_kpi_total'.tr(),
                          value: '$total',
                          subtitle:
                              '${'rooms_kpi_open_time'.tr()}: $openTime',
                          icon: Icons.meeting_room_outlined,
                          accentColor: colors.accentInk,
                        ),
                        KazmoStatTile(
                          label: 'rooms_kpi_available'.tr(),
                          value: '$available',
                          icon: Icons.check_circle_outline_rounded,
                          accentColor: colors.success,
                        ),
                        KazmoStatTile(
                          label: 'rooms_kpi_occupied'.tr(),
                          value: '$occupied',
                          icon: Icons.sensors_rounded,
                          accentColor: colors.warning,
                        ),
                        KazmoStatTile(
                          label: 'rooms_kpi_maintenance'.tr(),
                          value: '$maintenance',
                          icon: Icons.build_outlined,
                          accentColor: colors.danger,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                RoomTableSection(loungeId: loungeId),
              ],
            ),
          );
        },
      ),
    );
  }
}
