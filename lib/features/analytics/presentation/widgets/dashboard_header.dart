import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/live_indicator_badge.dart';
import '../dashboard_cubit.dart';
import '../dashboard_state.dart';

class DashboardHeader extends StatelessWidget {
  final bool isSuperAdmin;
  final Future<void> Function()? onRefresh;
  final Widget? trailing;

  const DashboardHeader({
    super.key,
    required this.isSuperAdmin,
    this.onRefresh,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    final header = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacingTokens.s12,
                runSpacing: AppSpacingTokens.s8,
                children: [
                  Text(
                    isSuperAdmin
                        ? AppStrings.globalOverview
                        : AppStrings.loungePerformance,
                    style: AppTypographyTokens.display(
                      color: colors.ink,
                      isArabic: isArabic,
                    ).copyWith(fontSize: 24),
                  ),
                  if (!isSuperAdmin) const LiveIndicatorBadge(),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s4),
              Text(
                isSuperAdmin
                    ? AppStrings.globalPerformanceDesc
                    : AppStrings.loungeOperationsDesc,
                style: AppTypographyTokens.body(
                  color: colors.inkSecondary,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s16),
        BlocSelector<DashboardCubit, DashboardState, FeatureStatus>(
          selector: (state) => state.status,
          builder: (context, status) {
            final isLoading = status == FeatureStatus.loading;

            return IconButton(
              tooltip: AppStrings.refreshData,
              onPressed: isLoading
                  ? null
                  : () {
                      final refresh = onRefresh;
                      if (refresh != null) {
                        refresh();
                      } else {
                        context.read<DashboardCubit>().loadDashboardData();
                      }
                    },
              style: IconButton.styleFrom(
                backgroundColor: colors.surface,
                hoverColor: colors.surfaceSubtle,
                minimumSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  side: BorderSide(color: colors.border),
                ),
              ),
              icon: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.accentInk,
                      ),
                    )
                  : Icon(
                      Icons.refresh_rounded,
                      color: colors.accentInk,
                      size: 20,
                    ),
            );
          },
        ),
      ],
    );

    final trailingAction = trailing;
    if (trailingAction == null) return header;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        if (constraints.maxWidth < 720 * textScale.clamp(1, 1.6)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: AppSpacingTokens.s16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: trailingAction,
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: header),
            const SizedBox(width: AppSpacingTokens.s12),
            trailingAction,
          ],
        );
      },
    );
  }
}
