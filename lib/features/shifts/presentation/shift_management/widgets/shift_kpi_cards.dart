import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_component_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/features/shifts/domain/entities/shift_entity.dart';

class ShiftKpiCards extends StatelessWidget {
  final List<ShiftEntity> shifts;
  final ShiftEntity? activeShift;

  const ShiftKpiCards({super.key, required this.shifts, this.activeShift});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (shifts.any((s) => !s.financialsVisible) ||
        activeShift?.financialsVisible == false) {
      final colors = AppColorTokens.of(context);
      return Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacingTokens.s16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacingTokens.s16,
            vertical: AppSpacingTokens.s12,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(
                Icons.visibility_off_outlined,
                color: colors.inkSecondary,
                size: AppComponentTokens.buttonIconSize,
              ),
              const SizedBox(width: AppSpacingTokens.s12),
              Expanded(
                child: AppText(
                  AppStrings.shiftFinancialsWithheld,
                  style: AppTypographyTokens.body(
                    color: colors.inkSecondary,
                    isArabic: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    double totalRev = 0.0;
    double totalCash = 0.0;
    double totalDigital = 0.0;
    double totalExp = 0.0;
    double totalExpectedCash = 0.0;
    double totalDiscrepancy = 0.0;

    for (var shift in shifts) {
      totalRev += shift.totalRevenue;
      totalCash += (shift.cashRevenue ?? 0.0);
      totalDigital += (shift.digitalRevenue ?? 0.0);
      totalExp += (shift.expensesTotal ?? 0.0);
      totalExpectedCash += shift.calculatedExpectedCash;
      if (shift.status == 'closed') {
        totalDiscrepancy += shift.calculatedDiscrepancy;
      }
    }

    final bool isHealthy = totalDiscrepancy >= 0;

    final cards = _buildCardsList(
      context,
      totalRev,
      totalCash,
      totalDigital,
      totalExp,
      totalExpectedCash,
      totalDiscrepancy,
      isHealthy,
    );

    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacingTokens.s16),
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = AppSpacingTokens.s12;
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          final available = (box.maxWidth + gap) / scale;
          final columns =
              available >= 6 * (AppComponentTokens.metricMinWidth + gap)
              ? 6
              : available >= 3 * (AppComponentTokens.metricMinWidth + gap)
              ? 3
              : available >= AppComponentTokens.tableCardWidth
              ? 2
              : 1;
          final width = (box.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final card in cards) SizedBox(width: width, child: card),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildCardsList(
    BuildContext context,
    double totalRev,
    double totalCash,
    double totalDigital,
    double totalExp,
    double totalExpectedCash,
    double totalDiscrepancy,
    bool isHealthy,
  ) {
    final colors = AppColorTokens.of(context);
    final current = activeShift;
    return [
      // 1. Current Active Shift Card
      _buildCard(
        context: context,
        title: AppStrings.currentShift,
        value: current != null
            ? (current.cashierName ?? AppStrings.active)
            : AppStrings.noActiveShiftTitle,
        subtitle: current != null
            ? AppStrings.startingCashLabel(
                '${current.startingCash.toStringAsFixed(0)} ${AppStrings.egp}',
              )
            : AppStrings.inactive,
        icon: Icons.account_circle_outlined,
        color: current != null ? colors.success : colors.inkSecondary,
      ),

      // 2. Total Revenue Card
      _buildCard(
        context: context,
        title: AppStrings.totalRevenue,
        value: '${totalRev.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: '${shifts.length} ${AppStrings.registeredShifts}',
        icon: Icons.payments_outlined,
        color: colors.accent,
      ),

      // 3. Cash Revenue Card
      _buildCard(
        context: context,
        title: AppStrings.cashRevenueTitle,
        value: '${totalCash.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: AppStrings.actualCashDrawer,
        icon: Icons.point_of_sale_rounded,
        color: colors.success,
      ),

      // 4. Digital Revenue Card
      _buildCard(
        context: context,
        title: AppStrings.digitalRevenueTitle,
        value: '${totalDigital.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: AppStrings.cardInstapayWallet,
        icon: Icons.credit_card_rounded,
        color: colors.warning,
      ),

      // 5. Total Expenses Card
      _buildCard(
        context: context,
        title: AppStrings.expensesAndDrops,
        value: '${totalExp.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: AppStrings.expensesAndDropsSub,
        icon: Icons.receipt_long_outlined,
        color: colors.danger,
      ),

      // 6. Expected Cash & Discrepancy Health Status
      _buildCard(
        context: context,
        title: AppStrings.financialDiscrepancies,
        value: '${totalDiscrepancy.toStringAsFixed(0)} ${AppStrings.egp}',
        subtitle: isHealthy
            ? AppStrings.matchedOrSurplus
            : AppStrings.deficitReviewNeeded,
        icon: isHealthy
            ? Icons.check_circle_outline
            : Icons.warning_amber_rounded,
        color: isHealthy ? colors.success : colors.danger,
      ),
    ];
  }

  Widget _buildCard({
    required BuildContext context,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final colors = AppColorTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacingTokens.s12),
      decoration: BoxDecoration(
        color: colors.surface,
        gradient: colors.isDark
            ? null
            : LinearGradient(
                colors: [
                  colors.surface,
                  Color.lerp(colors.surface, color, 0.045) ?? colors.surface,
                ],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(
          color: colors.isDark
              ? colors.border
              : Color.lerp(colors.border, color, 0.22) ?? colors.border,
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacingTokens.s8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: AppSpacingTokens.s16),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Expanded(
                child: AppText(
                  title,
                  style: AppTypographyTokens.label(
                    color: colors.ink2,
                    isArabic: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          AppText(
            value,
            style: AppTypographyTokens.price(
              color: colors.ink,
              isArabic: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
          const SizedBox(height: AppSpacingTokens.s4),
          AppText(
            subtitle,
            style: AppTypographyTokens.caption(
              color: colors.ink2,
              isArabic: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }
}
