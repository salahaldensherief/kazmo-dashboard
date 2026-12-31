import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_section_header.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import '../lounge_stats_cubit.dart';
import '../lounge_stats_state.dart';

class GrowthOpportunitiesPanel extends StatelessWidget {
  final bool isSuperAdmin;

  const GrowthOpportunitiesPanel({super.key, this.isSuperAdmin = false});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<LoungeStatsCubit, LoungeStatsState>(
      buildWhen: (prev, curr) =>
          prev.stats?.occupancyRate != curr.stats?.occupancyRate,
      builder: (context, state) {
        final colors = AppColorTokens.of(context);
        final double occupancyRate = state.stats?.occupancyRate ?? 0.0;
        final bool isHighOccupancy = occupancyRate >= 0.7;

        return Container(
          padding: const EdgeInsets.all(AppSpacingTokens.s16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadiusTokens.cardBorderRadius,
            border: Border.all(color: colors.border),
            boxShadow: colors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(colors),
              const SizedBox(height: AppSpacingTokens.s12),
              _OpportunityTile(
                icon: isHighOccupancy
                    ? Icons.trending_up_rounded
                    : Icons.local_offer_outlined,
                title: isHighOccupancy
                    ? AppStrings.highOccupancyTip
                    : AppStrings.boostOccupancyTip,
                description: isHighOccupancy
                    ? AppStrings.highOccupancyDesc
                    : AppStrings.boostOccupancyDesc,
                color: isHighOccupancy ? colors.success : colors.purple,
                actionText: AppStrings.createPromo,
                onAction: () => context.push(RouterKeys.loungeAdminMarketing),
              ),
              const SizedBox(height: 10),
              _OpportunityTile(
                icon: Icons.fastfood_outlined,
                title: AppStrings.canteenUpsellTip,
                description: AppStrings.canteenUpsellDesc,
                color: colors.accentInk,
                actionText: AppStrings.viewCanteen,
                onAction: () => context.push(RouterKeys.loungeAdminExtras),
              ),
              const SizedBox(height: 10),
              _OpportunityTile(
                icon: Icons.emoji_events_outlined,
                title: AppStrings.tournamentsTip,
                description: AppStrings.tournamentsDesc,
                color: colors.warning,
                actionText: AppStrings.viewTournaments,
                onAction: () => context.push(RouterKeys.loungeAdminTournaments),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(AppColorTokens colors) {
    return AppSectionHeader(
      title: AppStrings.growthOpportunities,
      icon: Icons.rocket_launch_outlined,
      iconColor: colors.purple,
    );
  }
}

class _OpportunityTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final String actionText;
  final VoidCallback onAction;

  const _OpportunityTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.actionText,
    required this.onAction,
  });

  @override
  State<_OpportunityTile> createState() => _OpportunityTileState();
}

class _OpportunityTileState extends State<_OpportunityTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final tone = widget.color;

    return MouseRegion(
      onEnter: (_) {
        if (mounted && !_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (mounted && _hovered) setState(() => _hovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacingTokens.s12,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color.alphaBlend(
                tone.withValues(
                  alpha: _hovered
                      ? (colors.isDark ? 0.14 : 0.08)
                      : (colors.isDark ? 0.08 : 0.04),
                ),
                colors.surfaceSubtle,
              ),
              colors.surfaceSubtle,
            ],
          ),
          borderRadius: AppRadiusTokens.controlBorderRadius,
          border: Border.all(
            color: _hovered
                ? tone.withValues(alpha: 0.55)
                : tone.withValues(alpha: 0.24),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: colors.isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: tone.withValues(alpha: 0.28)),
              ),
              child: Icon(widget.icon, color: tone, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypographyTokens.label(
                      color: colors.ink,
                      isArabic: isArabic,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypographyTokens.caption(
                      color: colors.inkSecondary,
                      isArabic: isArabic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            AppButton(
              text: widget.actionText,
              variant: AppButtonVariant.outlined,
              height: 40,
              fontSize: 13,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onPressed: widget.onAction,
            ),
          ],
        ),
      ),
    );
  }
}
