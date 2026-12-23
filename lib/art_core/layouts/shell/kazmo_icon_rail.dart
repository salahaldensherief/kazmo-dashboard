import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/core/utils/permission_extension.dart';

/// 80 px icon navigation rail rendered at tablet widths (601–1199 px).
class KazmoIconRail extends StatelessWidget {
  const KazmoIconRail({
    super.key,
    required this.activeRoute,
    required this.isSuperAdmin,
    required this.onOpenDrawer,
  });

  final String activeRoute;
  final bool isSuperAdmin;
  final VoidCallback onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);

    final canViewBookings =
        context.hasPermission('bookings_view') ||
        context.hasPermission('pos_view_menu');
    final canViewRooms = context.hasPermission('rooms_view');
    final canViewShiftHistory = context.hasPermission('shifts_view');
    final canViewReports = context.hasPermission('reports_view');

    final targets = isSuperAdmin
        ? [
            _RailTarget(
              icon: Icons.analytics_outlined,
              tooltip: AppStrings.analytics,
              route: RouterKeys.superAdminDashboard,
            ),
            _RailTarget(
              icon: Icons.business_outlined,
              tooltip: AppStrings.lounges,
              route: RouterKeys.superAdminLounges,
            ),
            _RailTarget(
              icon: Icons.account_balance_wallet_outlined,
              tooltip: AppStrings.payouts,
              route: RouterKeys.superAdminPayouts,
            ),
            _RailTarget(
              icon: Icons.verified_user_outlined,
              tooltip: AppStrings.kycReviews,
              route: RouterKeys.superAdminKyc,
            ),
            _RailTarget(
              icon: Icons.person_add_alt_1_outlined,
              tooltip: 'join_requests_nav'.tr(),
              route: RouterKeys.superAdminJoinRequests,
            ),
            _RailTarget(
              icon: Icons.settings_suggest_outlined,
              tooltip: AppStrings.systemAndAnnouncements,
              route: RouterKeys.superAdminSystemSettings,
            ),
          ]
        : [
            _RailTarget(
              icon: Icons.analytics_outlined,
              tooltip: AppStrings.dashboard,
              route: RouterKeys.loungeAdminDashboard,
            ),
            if (canViewBookings)
              _RailTarget(
                icon: Icons.sensors,
                tooltip: AppStrings.bookings,
                route: RouterKeys.loungeAdminLiveOps,
              ),
            if (canViewRooms)
              _RailTarget(
                icon: Icons.meeting_room_outlined,
                tooltip: AppStrings.rooms,
                route: RouterKeys.loungeAdminRooms,
              ),
            if (canViewShiftHistory)
              _RailTarget(
                icon: Icons.history_outlined,
                tooltip: AppStrings.shiftHistory,
                route: RouterKeys.loungeAdminShifts,
              ),
            if (canViewReports)
              _RailTarget(
                icon: Icons.assessment_outlined,
                tooltip: AppStrings.monthlyReports,
                route: RouterKeys.loungeAdminReports,
              ),
          ];

    return Container(
      width: 80,
      decoration: BoxDecoration(
        color: tokens.surface,
        border: BorderDirectional(end: BorderSide(color: tokens.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacingTokens.s12),
          IconButton(
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: onOpenDrawer,
            icon: Icon(Icons.menu_rounded, color: tokens.ink),
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          Divider(color: tokens.border, height: 1),
          const SizedBox(height: AppSpacingTokens.s8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacingTokens.s12,
                vertical: AppSpacingTokens.s4,
              ),
              itemCount: targets.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacingTokens.s4),
              itemBuilder: (context, index) {
                final item = targets[index];
                final selected = activeRoute == item.route;
                return Tooltip(
                  message: item.tooltip,
                  child: Material(
                    color: selected ? tokens.accentSoft : Colors.transparent,
                    borderRadius: AppRadiusTokens.controlBorderRadius,
                    child: InkWell(
                      borderRadius: AppRadiusTokens.controlBorderRadius,
                      onTap: () => context.go(item.route),
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: AppRadiusTokens.controlBorderRadius,
                          border: Border.all(
                            color: selected
                                ? tokens.accentBorder
                                : Colors.transparent,
                          ),
                        ),
                        child: Icon(
                          item.icon,
                          size: 21,
                          color: selected ? tokens.accentInk : tokens.ink2,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RailTarget {
  const _RailTarget({
    required this.icon,
    required this.tooltip,
    required this.route,
  });

  final IconData icon;
  final String tooltip;
  final String route;
}
