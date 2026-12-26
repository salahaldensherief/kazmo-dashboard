import 'package:kazmo_dashboard/core/utils/operational_branch.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/core/di/di.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/knowledge/domain/entities/knowledge_tour_step.dart';
import 'package:kazmo_dashboard/features/knowledge/presentation/knowledge_tour_controller.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'dashboard_cubit.dart';
import 'lounge_stats_cubit.dart';
import 'widgets/dashboard_time_range_selector.dart';
import 'widgets/lounge_owner_dashboard_view.dart';
import 'widgets/super_admin_dashboard_view.dart';

/// Operational Cockpit DashboardScreen for PlaySpot.
/// Provides responsive, differentiated operational layouts across Desktop, Tablet, and Mobile.
class DashboardScreen extends StatefulWidget {
  final UserRole role;

  const DashboardScreen({super.key, required this.role});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardTimeRange _selectedTimeRange = DashboardTimeRange.week;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_shouldRedirectFirstTimeOwner()) {
        context.go('${RouterKeys.loungeAdminKnowledge}?firstLogin=true');
        return;
      }
      final loungeId = context.operationalLoungeId();
      _initRealtimeStreams(loungeId);
    });
  }

  bool _shouldRedirectFirstTimeOwner() {
    if (widget.role != UserRole.owner) return false;
    if (!sl.isRegistered<SharedPreferences>()) return false;
    if (GoRouter.maybeOf(context) == null) return false;
    final completed =
        sl<SharedPreferences>().getBool(
          KnowledgeTourController.storageKeyForTour(KnowledgeTourId.ownerTour),
        ) ==
        true;
    return !completed;
  }

  void _initRealtimeStreams(String? loungeId) {
    final cleanLoungeId = (loungeId != null && loungeId.trim().isNotEmpty)
        ? loungeId.trim()
        : null;

    if (widget.role != UserRole.superAdmin) {
      context.read<LoungeStatsCubit>().fetchStats(cleanLoungeId);
      context.read<DashboardCubit>().startWatchingActiveSessions(
        loungeId: cleanLoungeId,
      );
      context.read<BookingCubit>().startWatchingBookings(
        loungeId: cleanLoungeId,
      );
      if (cleanLoungeId != null) {
        context.read<RoomCubit>().watchRooms(cleanLoungeId);
        context.read<ClientRequestsCubit>().startWatchingRequests(
          loungeId: cleanLoungeId,
        );
      }
    } else {
      context.read<DashboardCubit>().loadDashboardData();
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final isSuperAdmin = widget.role == UserRole.superAdmin;

    return BlocListener<PermissionsCubit, PermissionsState>(
      listenWhen: (prev, curr) => prev.loungeId != curr.loungeId,
      listener: (context, loginState) {
        final loungeId = context.operationalLoungeId();
        _initRealtimeStreams(loungeId);
      },
      child: DashboardLayout(
        title: AppStrings.dashboard,
        activeRoute: 'Dashboard',
        isScrollable: false,
        child: isSuperAdmin
            ? SuperAdminDashboardView(
                timeRange: _selectedTimeRange,
                onTimeRangeChanged: (range) {
                  setState(() => _selectedTimeRange = range);
                  context.read<DashboardCubit>().loadDashboardData(
                    revenuePeriod: range.name,
                  );
                },
              )
            : const LoungeOwnerDashboardView(),
      ),
    );
  }
}
