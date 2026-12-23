import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import '../../dashboard_cubit.dart';
import '../../dashboard_state.dart';

class SuperAdminBookingHealthCard extends StatelessWidget {
  const SuperAdminBookingHealthCard({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: colors.border),
      ),
      child: BlocBuilder<DashboardCubit, DashboardState>(
        buildWhen: (prev, curr) =>
            prev.totalBookings != curr.totalBookings ||
            prev.completedBookings != curr.completedBookings ||
            prev.upcomingBookings != curr.upcomingBookings ||
            prev.cancelledBookings != curr.cancelledBookings,
        builder: (context, state) {
          final total = state.totalBookings;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: colors.accentInk,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'sa_booking_health_title'.tr(),
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _HealthBar(
                label: 'sa_booking_completed'.tr(),
                count: state.completedBookings,
                total: total,
                color: colors.success,
              ),
              const SizedBox(height: 12),
              _HealthBar(
                label: 'sa_booking_upcoming'.tr(),
                count: state.upcomingBookings,
                total: total,
                color: colors.accentInk,
              ),
              const SizedBox(height: 12),
              _HealthBar(
                label: 'sa_booking_cancelled'.tr(),
                count: state.cancelledBookings,
                total: total,
                color: colors.danger,
              ),
              const SizedBox(height: 22),
              Divider(height: 1, color: colors.border),
              const SizedBox(height: 16),
              Text(
                'sa_quick_actions_title'.tr(),
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickActionChip(
                    icon: Icons.verified_user_outlined,
                    label: AppStrings.kycReviews,
                    color: colors.warning,
                    onTap: () => context.go(RouterKeys.superAdminKyc),
                  ),
                  _QuickActionChip(
                    icon: Icons.person_add_alt_1_outlined,
                    label: 'join_requests_nav'.tr(),
                    color: colors.accentInk,
                    onTap: () => context.go(RouterKeys.superAdminJoinRequests),
                  ),
                  _QuickActionChip(
                    icon: Icons.account_balance_wallet_outlined,
                    label: AppStrings.payouts,
                    color: colors.success,
                    onTap: () => context.go(RouterKeys.superAdminPayouts),
                  ),
                  _QuickActionChip(
                    icon: Icons.confirmation_number_outlined,
                    label: AppStrings.supportTickets,
                    color: colors.purple,
                    onTap: () => context.go(RouterKeys.superAdminTickets),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HealthBar extends StatelessWidget {
  const _HealthBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final ratio = total > 0 ? (count / total).clamp(0.0, 1.0) : 0.0;
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                color: colors.ink,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '($pct%)',
              style: TextStyle(
                color: colors.inkMuted,
                fontSize: 12,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: colors.surfaceSubtle,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadiusTokens.control),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadiusTokens.control),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: colors.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
