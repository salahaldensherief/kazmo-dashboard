import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'package:play_spot_dashboard/core/utils/permission_extension.dart';

/// Permission-aware 64 px mobile bottom navigation bar shown at width <= 600 px.
class KazmoMobileBottomNav extends StatelessWidget {
  const KazmoMobileBottomNav({
    super.key,
    required this.activeRoute,
    required this.isSuperAdmin,
    required this.onOpenMore,
  });

  final String activeRoute;
  final bool isSuperAdmin;
  final VoidCallback onOpenMore;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    final canViewBookings =
        context.hasPermission('bookings_view') ||
        context.hasPermission('pos_view_menu');
    final canViewShiftHistory = context.hasPermission('shifts_view');

    final items = isSuperAdmin
        ? [
            _NavTarget(
              icon: Icons.analytics_outlined,
              label: AppStrings.analytics,
              route: RouterKeys.superAdminDashboard,
            ),
            _NavTarget(
              icon: Icons.business_outlined,
              label: AppStrings.lounges,
              route: RouterKeys.superAdminLounges,
            ),
            _NavTarget(
              icon: Icons.account_balance_wallet_outlined,
              label: AppStrings.payouts,
              route: RouterKeys.superAdminPayouts,
            ),
          ]
        : [
            _NavTarget(
              icon: Icons.analytics_outlined,
              label: AppStrings.dashboard,
              route: RouterKeys.loungeAdminDashboard,
            ),
            if (canViewBookings)
              _NavTarget(
                icon: Icons.sensors,
                label: AppStrings.bookings,
                route: RouterKeys.loungeAdminLiveOps,
              ),
            if (canViewShiftHistory)
              _NavTarget(
                icon: Icons.history_outlined,
                label: AppStrings.shiftHistory,
                route: RouterKeys.loungeAdminShifts,
              ),
          ];

    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: tokens.surface,
          border: Border(top: BorderSide(color: tokens.border)),
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: _BottomNavButton(
                  icon: item.icon,
                  label: item.label,
                  selected: activeRoute == item.route,
                  isArabic: isArabic,
                  onTap: () => context.go(item.route),
                ),
              ),
            Expanded(
              child: _BottomNavButton(
                icon: Icons.menu_rounded,
                label: isArabic ? 'المزيد' : 'More',
                selected: false,
                isArabic: isArabic,
                onTap: onOpenMore,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTarget {
  const _NavTarget({
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;
  final String route;
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.isArabic,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final color = selected ? tokens.accentInk : tokens.ink2;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypographyTokens.overline(
              color: color,
              isArabic: isArabic,
            ),
          ),
        ],
      ),
    );
  }
}
