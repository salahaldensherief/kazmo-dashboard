import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_state.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

class BookingsCockpitTabs extends StatelessWidget {
  final TabController tabController;
  final dynamic userLounge;
  final bool isDesktop;
  final bool isTableView;
  final VoidCallback onToggleTableView;

  const BookingsCockpitTabs({
    super.key,
    required this.tabController,
    required this.userLounge,
    required this.isDesktop,
    required this.isTableView,
    required this.onToggleTableView,
  });

  Widget _buildTab({
    required String label,
    required int count,
    required Color badgeBg,
    required Color badgeFg,
  }) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: AppRadiusTokens.pillBorderRadius,
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: badgeFg,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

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
            final activeCount = bookingState.activeBookings.length;
            final pendingCount = bookingState.pendingBookings.length;
            final finishedCount = bookingState
                .currentShiftBookings(
                  activeShift: activeShift,
                  userLounge: userLounge,
                )
                .length;
            final cancelledCount = bookingState
                .currentShiftCancelledBookings(
                  activeShift: activeShift,
                  userLounge: userLounge,
                )
                .length;

            final tokens = AppColorTokens.of(context);
            final isArabic = Directionality.of(context) == TextDirection.rtl;
            return Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsetsDirectional.all(
                      AppSpacingTokens.s4,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: AppRadiusTokens.cardBorderRadius,
                      border: Border.all(color: tokens.border),
                    ),
                    child: TabBar(
                      controller: tabController,
                      isScrollable: !isDesktop,
                      tabAlignment: !isDesktop
                          ? TabAlignment.start
                          : TabAlignment.fill,
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        borderRadius: AppRadiusTokens.controlBorderRadius,
                        color: tokens.accentSoft,
                        border: Border.all(color: tokens.accentBorder),
                      ),
                      labelColor: tokens.accentInk,
                      unselectedLabelColor: tokens.ink2,
                      labelStyle: AppTypographyTokens.label(
                        color: tokens.accentInk,
                        isArabic: isArabic,
                      ).copyWith(fontWeight: FontWeight.w700),
                      tabs: [
                        _buildTab(
                          label: AppStrings.activeBookings,
                          count: activeCount,
                          badgeBg: activeCount > 0
                              ? tokens.successSoft
                              : tokens.surfaceSubtle,
                          badgeFg: activeCount > 0
                              ? tokens.success
                              : tokens.ink2,
                        ),
                        _buildTab(
                          label: AppStrings.pendingRequests,
                          count: pendingCount,
                          badgeBg: pendingCount > 0
                              ? tokens.warningSoft
                              : tokens.surfaceSubtle,
                          badgeFg: pendingCount > 0
                              ? tokens.warning
                              : tokens.ink2,
                        ),
                        _buildTab(
                          label: AppStrings.finishedToday,
                          count: finishedCount,
                          badgeBg: tokens.surfaceSubtle,
                          badgeFg: tokens.ink2,
                        ),
                        _buildTab(
                          label: AppStrings.cancelled,
                          count: cancelledCount,
                          badgeBg: cancelledCount > 0
                              ? tokens.dangerSoft
                              : tokens.surfaceSubtle,
                          badgeFg: cancelledCount > 0
                              ? tokens.danger
                              : tokens.ink2,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacingTokens.s12),
                if (!isDesktop) ...[
                  BlocSelector<ClientRequestsCubit, ClientRequestsState, int>(
                    selector: (state) => state.unreadCount,
                    builder: (drawerContext, unreadRequestsCount) {
                      return Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: tokens.surface,
                          borderRadius: AppRadiusTokens.controlBorderRadius,
                          border: Border.all(color: tokens.border),
                        ),
                        child: IconButton(
                          tooltip: AppStrings.clientRequestsAndAlerts,
                          icon: Badge(
                            isLabelVisible: unreadRequestsCount > 0,
                            label: Text('$unreadRequestsCount'),
                            backgroundColor: tokens.warning,
                            child: Icon(
                              Icons.bolt_rounded,
                              color: tokens.warning,
                            ),
                          ),
                          onPressed: () =>
                              Scaffold.of(drawerContext).openEndDrawer(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                ],
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: tokens.surface,
                    borderRadius: AppRadiusTokens.controlBorderRadius,
                    border: Border.all(color: tokens.border),
                  ),
                  child: IconButton(
                    tooltip: isTableView
                        ? AppStrings.showAsCards
                        : AppStrings.showAsTable,
                    icon: Icon(
                      isTableView
                          ? Icons.grid_view_rounded
                          : Icons.view_list_rounded,
                      color: tokens.accentInk,
                    ),
                    onPressed: onToggleTableView,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
