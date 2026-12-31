import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import '../../dashboard_cubit.dart';
import '../../dashboard_state.dart';

class SuperAdminKpiRow extends StatelessWidget {
  const SuperAdminKpiRow({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<DashboardCubit, DashboardState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.totalLounges != curr.totalLounges ||
          prev.activeLounges != curr.activeLounges ||
          prev.totalUsers != curr.totalUsers ||
          prev.totalBookings != curr.totalBookings ||
          prev.completedBookings != curr.completedBookings ||
          prev.bookingsToday != curr.bookingsToday ||
          prev.totalRevenue != curr.totalRevenue ||
          prev.totalPlatformCommission != curr.totalPlatformCommission ||
          prev.revenueTrend != curr.revenueTrend ||
          prev.bookingsTrend != curr.bookingsTrend ||
          prev.loungesTrend != curr.loungesTrend,
      builder: (context, state) {
        final colors = AppColorTokens.of(context);

        if (state.status == FeatureStatus.loading &&
            state.totalLounges == 0 &&
            state.totalBookings == 0) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 1080
                  ? 4
                  : constraints.maxWidth >= 600
                  ? 2
                  : 1;
              return _grid(
                cols,
                List.generate(
                  4,
                  (_) => ShimmerLoading.rounded(
                    width: double.infinity,
                    height: 128,
                  ),
                ),
              );
            },
          );
        }

        if (state.status == FeatureStatus.failure &&
            state.totalLounges == 0 &&
            state.totalBookings == 0) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadiusTokens.card),
              border: Border.all(color: colors.danger.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, color: colors.danger),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.failedToLoadStats,
                    style: TextStyle(color: colors.ink, fontSize: 14),
                  ),
                ),
                AppButton(
                  text: AppStrings.retry,
                  variant: AppButtonVariant.outlined,
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry,
                ),
              ],
            ),
          );
        }

        final inactiveLounges = math.max(
          0,
          state.totalLounges - state.activeLounges,
        );
        final completionRate = state.totalBookings > 0
            ? ((state.completedBookings / state.totalBookings) * 100)
                  .round()
                  .clamp(0, 100)
            : 0;
        final formatter = NumberFormat('#,##0');

        final cards = [
          _KpiMetricCard(
            label: 'platform_lounges_count'.tr(),
            value: formatter.format(state.totalLounges),
            subtitle: 'sa_kpi_lounges_sub'.tr(
              namedArgs: {
                'active': '${state.activeLounges}',
                'other': '$inactiveLounges',
              },
            ),
            icon: Icons.storefront_outlined,
            accentColor: colors.accentInk,
            trend: state.loungesTrend,
          ),
          _KpiMetricCard(
            label: 'platform_users_count'.tr(),
            value: formatter.format(state.totalUsers),
            subtitle: 'sa_kpi_users_sub'.tr(),
            icon: Icons.people_outline_rounded,
            accentColor: colors.purple,
          ),
          _KpiMetricCard(
            label: AppStrings.bookingsLabel,
            value: formatter.format(state.totalBookings),
            subtitle:
                '${'sa_kpi_bookings_rate'.tr(namedArgs: {'rate': '$completionRate'})} · ${'sa_kpi_today_count'.tr(namedArgs: {'count': '${state.bookingsToday}'})}',
            icon: Icons.event_note_outlined,
            accentColor: colors.cyan,
            trend: state.bookingsTrend,
          ),
          _KpiMetricCard(
            label: 'sa_kpi_gmv_title'.tr(),
            value: formatter.format(state.totalRevenue.round()),
            unit: AppStrings.egp,
            subtitle: state.totalPlatformCommission > 0
                ? 'sa_kpi_commission_label'.tr(
                    namedArgs: {
                      'amount':
                          '${formatter.format(state.totalPlatformCommission.round())} ${AppStrings.egp}',
                    },
                  )
                : 'booking_value_not_collected_cash'.tr(),
            icon: Icons.account_balance_wallet_outlined,
            accentColor: colors.success,
            trend: state.revenueTrend,
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 1080
                ? 4
                : constraints.maxWidth >= 600
                ? 2
                : 1;
            return _grid(cols, cards);
          },
        );
      },
    );
  }

  Widget _grid(int cols, List<Widget> children) {
    if (cols == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            children[i],
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final slice = children.sublist(i, math.min(i + cols, children.length));
      if (i > 0) rows.add(const SizedBox(height: 14));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < slice.length; j++) ...[
                if (j > 0) const SizedBox(width: 14),
                Expanded(child: slice[j]),
              ],
            ],
          ),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

class _KpiMetricCard extends StatelessWidget {
  const _KpiMetricCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.unit,
    this.trend,
  });

  final String label;
  final String value;
  final String? unit;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final double? trend;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final trendValue = trend;
    final unitValue = unit;
    final hasTrend = trendValue != null && trendValue.abs() >= 0.1;
    final isPositive = (trendValue ?? 0) >= 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.inkSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadiusTokens.control),
                  border: Border.all(color: accentColor.withValues(alpha: 0.25)),
                ),
                child: Icon(icon, size: 17, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (unitValue != null) ...[
                const SizedBox(width: 6),
                Text(
                  unitValue,
                  style: TextStyle(
                    color: colors.inkSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.inkMuted,
                    fontSize: 12,
                  ),
                ),
              ),
              if (hasTrend) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: (isPositive ? colors.success : colors.danger)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}${trendValue.toStringAsFixed(1)}%',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: isPositive ? colors.success : colors.danger,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
