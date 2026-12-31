import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/features/analytics/domain/entities/dashboard_booking_insights.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';

class RevenueIntelligenceCard extends StatelessWidget {
  const RevenueIntelligenceCard({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<BookingCubit, BookingState>(
    buildWhen: (previous, current) =>
        previous.bookings != current.bookings ||
        previous.status != current.status,
    builder: (context, state) {
      final insights = DashboardBookingInsights(
        state.bookings,
        day: DateTime.now(),
      );
      final unavailable = 'dashboard_metric_unavailable'.tr();
      final colors = AppColorTokens.of(context);
      final isArabic = Directionality.of(context) == TextDirection.rtl;
      final metrics = [
        (
          AppStrings.avgSessionSpend,
          insights.averageSpend == null
              ? unavailable
              : '${insights.averageSpend?.toStringAsFixed(0) ?? '0'} ${AppStrings.egp}',
          Icons.payments_outlined,
          colors.success,
        ),
        (
          AppStrings.avgSessionDuration,
          insights.averageHours == null
              ? unavailable
              : '${insights.averageHours?.toStringAsFixed(1) ?? '0'} ${AppStrings.hoursAbbr}',
          Icons.timer_outlined,
          colors.accentInk,
        ),
        (
          AppStrings.canteenAttachRate,
          insights.canteenAttachPercent == null
              ? unavailable
              : '${insights.canteenAttachPercent?.round() ?? 0}%',
          Icons.fastfood_outlined,
          colors.warning,
        ),
        (
          AppStrings.repeatGamers,
          insights.repeatPercent == null
              ? unavailable
              : '${insights.repeatPercent?.round() ?? 0}%',
          Icons.people_outline,
          colors.purple,
        ),
      ];
      return Container(
        padding: const EdgeInsets.all(AppSpacingTokens.s16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadiusTokens.cardBorderRadius,
          border: Border.all(color: colors.border),
          boxShadow: colors.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.cyan.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: colors.cyan.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    color: colors.cyan,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.revenueIntelligence,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypographyTokens.title(
                      color: colors.ink,
                      isArabic: isArabic,
                    ).copyWith(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacingTokens.s12),
            if (state.status == BookingStatusState.failure)
              Text(
                'dashboard_data_unavailable'.tr(),
                style: TextStyle(color: colors.warning),
              )
            else if (state.status == BookingStatusState.initial ||
                state.status == BookingStatusState.loading)
              const LinearProgressIndicator()
            else if (insights.count == 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      color: colors.inkMuted,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'dashboard_no_measured_bookings'.tr(),
                        style: AppTypographyTokens.body(
                          color: colors.inkSecondary,
                          isArabic: isArabic,
                        ).copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                'dashboard_measured_bookings'.tr(),
                style: AppTypographyTokens.caption(
                  color: colors.inkSecondary,
                  isArabic: isArabic,
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                  final columns = constraints.maxWidth >= 460 * scale ? 2 : 1;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 10) / columns;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final (label, value, icon, tone) in metrics)
                        SizedBox(
                          width: width,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: [
                                  Color.alphaBlend(
                                    tone.withValues(
                                      alpha: colors.isDark ? 0.1 : 0.05,
                                    ),
                                    colors.surfaceSubtle,
                                  ),
                                  colors.surfaceSubtle,
                                ],
                              ),
                              borderRadius: AppRadiusTokens.controlBorderRadius,
                              border: Border.all(
                                color: tone.withValues(alpha: 0.24),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: tone.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Icon(icon, color: tone, size: 18),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypographyTokens.caption(
                                          color: colors.inkSecondary,
                                          isArabic: isArabic,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        value,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: colors.ink,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      );
    },
  );
}
