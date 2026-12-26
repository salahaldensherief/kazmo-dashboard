import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import '../dashboard_cubit.dart';
import 'dashboard_time_range_selector.dart';
import 'revenue_chart.dart';
import 'super_admin/super_admin_booking_health_card.dart';
import 'super_admin/super_admin_kpi_row.dart';
import 'super_admin/super_admin_lounge_status_card.dart';
import 'super_admin/super_admin_top_lounges_table.dart';

class SuperAdminDashboardView extends StatelessWidget {
  final DashboardTimeRange timeRange;
  final ValueChanged<DashboardTimeRange> onTimeRangeChanged;

  const SuperAdminDashboardView({
    super.key,
    required this.timeRange,
    required this.onTimeRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);

    return RefreshIndicator(
      onRefresh: () => context.read<DashboardCubit>().loadDashboardData(),
      color: colors.accentInk,
      backgroundColor: colors.surface,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, colors),
                const SizedBox(height: 16),
                _buildToolbar(context),
                const SizedBox(height: 18),
                SuperAdminKpiRow(
                  onRetry: () =>
                      context.read<DashboardCubit>().loadDashboardData(),
                ),
                const SizedBox(height: 18),
                _buildSplitRow(
                  left: _buildRevenueTrendCard(context, colors),
                  right: const RepaintBoundary(
                    child: SuperAdminLoungeStatusCard(),
                  ),
                ),
                const SizedBox(height: 18),
                _buildSplitRow(
                  left: const RepaintBoundary(
                    child: SuperAdminTopLoungesTable(),
                  ),
                  right: const RepaintBoundary(
                    child: SuperAdminBookingHealthCard(),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppColorTokens colors) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'sa_overview_title'.tr(),
              style: TextStyle(
                color: colors.ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'sa_overview_subtitle'.tr(),
              style: TextStyle(
                color: colors.inkSecondary,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            AppButton(
              text: AppStrings.refresh,
              variant: AppButtonVariant.outlined,
              icon: Icons.refresh_rounded,
              onPressed: () =>
                  context.read<DashboardCubit>().loadDashboardData(),
            ),
            AppButton(
              text: 'sa_manage_lounges_btn'.tr(),
              variant: AppButtonVariant.primary,
              icon: Icons.storefront_outlined,
              onPressed: () => context.go(RouterKeys.superAdminLounges),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DashboardTimeRangeSelector(
          selectedRange: timeRange,
          onRangeChanged: onTimeRangeChanged,
        ),
      ],
    );
  }

  Widget _buildRevenueTrendCard(BuildContext context, AppColorTokens colors) {
    final scale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(
      1.0,
      1.6,
    );
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: colors.border),
      ),
      child: Column(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'sa_gmv_trend_title'.tr(),
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'revenue_chart_grouping'.tr(),
                      style: TextStyle(
                        color: colors.inkMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250 * scale,
            child: const RepaintBoundary(child: RevenueChart()),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitRow({required Widget left, required Widget right}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 1024) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 16), right],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: left),
            const SizedBox(width: 16),
            Expanded(flex: 5, child: right),
          ],
        );
      },
    );
  }
}
