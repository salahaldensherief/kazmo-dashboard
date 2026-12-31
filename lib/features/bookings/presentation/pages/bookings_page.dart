import 'package:kazmo_dashboard/core/utils/operational_branch.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/router_keys.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../widgets/online_booking_status.dart';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_filter_bar.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/bookings_active_grid.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/bookings_cockpit_tabs.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/bookings_requests_sidebar.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/kazmo_live_ops_board.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/pending_refunds_panel.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/session_clock_host.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/cubit/extras_cubit.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/cubit/lounge_cubit.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/widgets/lounge_discount_banner.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/domain/entities/shift_entity.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

/// Redesigned Modern & Immersive Web Bookings & Live Sessions Page
class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _mainScrollController;

  int _selectedTabIndex = 0;
  bool _isTableView = false;

  BookingFilterState _filterState = const BookingFilterState();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _mainScrollController = ScrollController();

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && mounted) {
        setState(() => _selectedTabIndex = _tabController.index);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final loungeId = context.operationalLoungeId();
      _initRealtimeStreams(loungeId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mainScrollController.dispose();
    super.dispose();
  }

  void _initRealtimeStreams(String? loungeId) {
    final cleanLoungeId = (loungeId != null && loungeId.trim().isNotEmpty)
        ? loungeId.trim()
        : null;

    context.read<BookingCubit>().startWatchingBookings(loungeId: cleanLoungeId);
    if (cleanLoungeId != null) {
      context.read<ClientRequestsCubit>().startWatchingRequests(
        loungeId: cleanLoungeId,
      );
      context.read<RoomCubit>().watchRooms(cleanLoungeId);
      context.read<ExtrasCubit>().loadExtras(cleanLoungeId);
    }
    context.read<LoungeCubit>().fetchLounges();
  }

  Future<void> _handleRefresh() async {
    final loungeId = context.operationalLoungeId();
    final cleanLoungeId = (loungeId != null && loungeId.trim().isNotEmpty)
        ? loungeId.trim()
        : null;

    context.read<BookingCubit>().startWatchingBookings(
      loungeId: cleanLoungeId,
      forceRefresh: true,
    );
    if (cleanLoungeId != null) {
      context.read<ClientRequestsCubit>().startWatchingRequests(
        loungeId: cleanLoungeId,
        forceRefresh: true,
      );
      context.read<RoomCubit>().watchRooms(cleanLoungeId, forceRefresh: true);
      context.read<ExtrasCubit>().loadExtras(cleanLoungeId, forceRefresh: true);
    }
    await context.read<LoungeCubit>().fetchLounges();
  }

  List<Booking> _applyFilters(List<Booking> raw, ShiftEntity? activeShift) {
    return raw.where((b) {
      if (_filterState.searchQuery.isNotEmpty) {
        final q = _filterState.searchQuery.toLowerCase().trim();
        final nameMatch = (b.userName ?? '').toLowerCase().contains(q);
        final phoneMatch = (b.userPhone ?? '').contains(q);
        final roomMatch = b.roomName.toLowerCase().contains(q);
        final idMatch = b.id.toLowerCase().contains(q);
        if (!nameMatch && !phoneMatch && !roomMatch && !idMatch) return false;
      }
      if (_filterState.selectedRoomId != null &&
          b.roomId != _filterState.selectedRoomId) {
        return false;
      }
      if (_filterState.selectedStatus != null &&
          b.status != _filterState.selectedStatus) {
        return false;
      }
      if (_filterState.selectedTimeFilter == 'current_shift') {
        if (!BookingState.isBookingInCurrentShiftOrToday(b, activeShift)) {
          return false;
        }
      } else if (_filterState.selectedTimeFilter == 'morning' &&
          b.date.hour >= 16) {
        return false;
      } else if (_filterState.selectedTimeFilter == 'evening' &&
          b.date.hour < 16) {
        return false;
      }
      return true;
    }).toList();
  }

  void _showBookingDetails(BuildContext context, Booking booking) {
    final shiftState = context.read<ShiftCubit>().state;
    final activeShiftId = shiftState.activeShift?.id;
    final cubit = context.read<BookingCubit>();

    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (_) => BookingDetailsDialog(
        booking: booking,
        onConfirmPayment: (amount, percent, reason) {
          return cubit.confirmCashPayment(
            booking.id,
            shiftId: activeShiftId,
            discountAmount: amount,
            discountPercentage: percent,
            discountReason: reason,
          );
        },
        onCancel: () => cubit.rejectBooking(booking.id),
      ),
    );
  }

  void _showAddBookingModal(BuildContext context, String loungeId) {
    context.read<RoomCubit>().watchRooms(loungeId);
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (_) => AddBookingDialog(loungeId: loungeId),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final loungeId = context.operationalLoungeId(watch: true) ?? '';
    final userLounge = context.operationalLounge();
    // Show the permanent service rail alongside the board on desktop (>= 1200px),
    // matching Figma Counter v3 (`Live-Ops-1440-AR-dark.png`).
    final showRequestsSidebar = MediaQuery.sizeOf(context).width >= 1200;

    final colors = AppColorTokens.of(context);
    return SessionClockHost(
      child: Scaffold(
        backgroundColor: colors.canvas,
        endDrawer: !showRequestsSidebar
            ? BookingsRequestsSidebar(
                isDrawer: true,
                onCloseDrawer: () => Navigator.of(context).pop(),
              )
            : null,
        body: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: showRequestsSidebar ? 0 : 16,
            vertical: 0,
          ),
          child: MultiBlocListener(
            listeners: [
              BlocListener<PermissionsCubit, PermissionsState>(
                listenWhen: (previous, current) =>
                    previous.loungeId != current.loungeId,
                listener: (context, state) =>
                    _initRealtimeStreams(context.operationalLoungeId()),
              ),
              BlocListener<BookingCubit, BookingState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status ||
                    previous.errorMessage != current.errorMessage,
                listener: (context, state) {
                  if (state.errorMessage != null) {
                    final errMsg =
                        state.errorMessage ?? AppStrings.actionFailed;
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(errMsg),
                        backgroundColor: colors.danger,
                      ),
                    );
                  }
                },
              ),
            ],
            child: RefreshIndicator(
              onRefresh: _handleRefresh,
              color: colors.accent,
              backgroundColor: colors.surface,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Operations Workspace
                  Expanded(
                    flex: 7,
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        showRequestsSidebar ? 24 : 0,
                        0,
                        showRequestsSidebar ? 20 : 0,
                        0,
                      ),
                      child: CustomScrollView(
                        controller: _mainScrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          const SliverToBoxAdapter(child: SizedBox(height: 20)),
                          if (loungeId.isNotEmpty)
                            SliverToBoxAdapter(
                              child: BlocBuilder<ShiftCubit, ShiftState>(
                                buildWhen: (prev, curr) =>
                                    prev.activeShift?.id !=
                                    curr.activeShift?.id,
                                builder: (context, shiftState) {
                                  return PendingRefundsPanel(
                                    loungeId: loungeId,
                                    activeShiftId: shiftState.activeShift?.id,
                                  );
                                },
                              ),
                            ),
                          SliverToBoxAdapter(
                            child: KazmoLiveOpsBoard(
                              loungeId: loungeId,
                              isTableView: _isTableView,
                              onToggleTableView: () =>
                                  setState(() => _isTableView = !_isTableView),
                              onNewBooking: () =>
                                  _showAddBookingModal(context, loungeId),
                              onOpenBooking: (b) =>
                                  _showBookingDetails(context, b),
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 20)),
                          SliverToBoxAdapter(
                            child: Container(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: colors.border),
                                boxShadow: colors.cardShadow,
                              ),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final compact = constraints.maxWidth < 640;
                                  final offlineBtn = AppButton(
                                    text: 'offline_workspace.title'.tr(),
                                    icon: Icons.cloud_off_rounded,
                                    variant: AppButtonVariant.outlined,
                                    height: 40,
                                    fontSize: 13,
                                    onPressed: loungeId.isEmpty
                                        ? null
                                        : () => context.push(
                                            RouterKeys.loungeAdminOffline,
                                          ),
                                  );
                                  if (compact) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        OnlineBookingStatus(loungeId: loungeId),
                                        const SizedBox(height: 6),
                                        offlineBtn,
                                      ],
                                    );
                                  }
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: OnlineBookingStatus(
                                          loungeId: loungeId,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      offlineBtn,
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: LoungeDiscountBanner(lounge: userLounge),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 14)),

                          SliverToBoxAdapter(
                            child: BookingFilterBar(
                              filterState: _filterState,
                              onFilterChanged: (newState) =>
                                  setState(() => _filterState = newState),
                              onResetFilters: () => setState(
                                () => _filterState = const BookingFilterState(),
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 14)),
                          SliverToBoxAdapter(
                            child: Container(
                              color: colors.canvas,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: BookingsCockpitTabs(
                                tabController: _tabController,
                                userLounge: userLounge,
                                isDesktop: showRequestsSidebar,
                                isTableView: _isTableView,
                                onToggleTableView: () => setState(
                                  () => _isTableView = !_isTableView,
                                ),
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 14)),
                          ..._buildActiveBookingsView(context, userLounge),
                          const SliverToBoxAdapter(child: SizedBox(height: 40)),
                        ],
                      ),
                    ),
                  ),

                  if (showRequestsSidebar) ...[
                    const Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(0, 20, 20, 20),
                      child: SizedBox(
                        width: 328,
                        child: BookingsRequestsSidebar(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActiveBookingsView(
    BuildContext context,
    dynamic userLounge,
  ) {
    return [
      BlocBuilder<BookingCubit, BookingState>(
        buildWhen: (prev, curr) =>
            prev.bookings != curr.bookings || prev.status != curr.status,
        builder: (context, bookingState) {
          return BlocBuilder<ShiftCubit, ShiftState>(
            buildWhen: (prev, curr) => prev.activeShift != curr.activeShift,
            builder: (context, shiftState) {
              final activeShift = shiftState.activeShift;

              if (bookingState.status == BookingStatusState.loading &&
                  bookingState.bookings.isEmpty) {
                return const SliverToBoxAdapter(
                  child: GridShimmer(itemCount: 4, aspectRatio: 1.3),
                );
              }

              final List<Booking> list = _selectedTabIndex == 0
                  ? bookingState.activeBookings
                  : (_selectedTabIndex == 1
                        ? bookingState.pendingBookings
                        : (_selectedTabIndex == 2
                              ? bookingState.currentShiftBookings(
                                  activeShift: activeShift,
                                  userLounge: userLounge,
                                )
                              : bookingState.currentShiftCancelledBookings(
                                  activeShift: activeShift,
                                  userLounge: userLounge,
                                )));

              final filtered = _applyFilters(list, activeShift);

              return SliverToBoxAdapter(
                child: BookingsActiveGrid(
                  bookings: filtered,
                  isTableView: _isTableView,
                  prioritizeOperations: _selectedTabIndex == 0,
                  onShowDetails: (b) => _showBookingDetails(context, b),
                  onApprove: (id) =>
                      context.read<BookingCubit>().approveBooking(id),
                  onReject: (id) =>
                      context.read<BookingCubit>().rejectBooking(id),
                ),
              );
            },
          );
        },
      ),
    ];
  }
}
