import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/theme/app_radius_tokens.dart';
import '../../../../art_core/theme/app_spacing_tokens.dart';
import '../../../../art_core/theme/app_typography_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../domain/entities/tournament_entity.dart';
import 'tournament_status_badge.dart';

class TournamentCard extends StatelessWidget {
  final TournamentEntity tournament;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onManagePrizes;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TournamentCard({
    super.key,
    required this.tournament,
    required this.isSelected,
    required this.onSelect,
    required this.onManagePrizes,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final t = tournament;
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacingTokens.s12,
          runSpacing: AppSpacingTokens.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              t.title,
              style: AppTypographyTokens.title(
                color: tokens.ink,
                isArabic: isArabic,
              ),
            ),
            TournamentStatusBadge(status: t.status),
          ],
        ),
        const SizedBox(height: AppSpacingTokens.s8),
        Text(
          '${AppStrings.gameTitle}: ${t.gameTitle ?? "eSports"} | ${AppStrings.entryFee}: ${t.entryFee} | ${AppStrings.prizePool}: ${t.prizePool}',
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s4),
        Text(
          '${AppStrings.maxPlayers}: ${t.registeredCount} / ${t.maxPlayers} (${AppStrings.treeSize}: ${t.treeSize})',
          style: AppTypographyTokens.caption(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        if (t.prizes.isNotEmpty) ...[
          const SizedBox(height: AppSpacingTokens.s8),
          Wrap(
            spacing: AppSpacingTokens.s8,
            runSpacing: AppSpacingTokens.s4,
            children: t.prizes.map((p) {
              final rewardsSummary = p.rewards
                  .map((r) {
                    final icon = r.isTrophy
                        ? '🏆'
                        : r.isCash
                        ? '💵 ${r.value ?? ""} ${r.currency ?? "EGP"}'
                        : r.isPoints
                        ? '⭐ ${r.value ?? ""} pts'
                        : r.isVoucher
                        ? '🎟️ ${r.value ?? ""}%'
                        : '🎁';
                    final title = r.titleAr ?? r.title ?? icon;
                    return '$title ($icon)';
                  })
                  .join(' + ');

              final placementLabel = p.placement == 1
                  ? '🥇'
                  : p.placement == 2
                  ? '🥈'
                  : p.placement == 3
                  ? '🥉'
                  : '#${p.placement}';

              return Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacingTokens.s8,
                  vertical: AppSpacingTokens.s4,
                ),
                decoration: BoxDecoration(
                  color: tokens.surfaceSubtle,
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  border: Border.all(
                    color: tokens.border.withAlpha(80),
                  ),
                ),
                child: Text(
                  '$placementLabel $rewardsSummary',
                  style: AppTypographyTokens.caption(
                    color: tokens.ink,
                    isArabic: isArabic,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );

    final actions = Wrap(
      spacing: AppSpacingTokens.s8,
      runSpacing: AppSpacingTokens.s8,
      alignment: WrapAlignment.end,
      children: [
        if (t.canManagePrizes)
          AppButton(
            text: AppStrings.managePrizes,
            icon: Icons.emoji_events_outlined,
            variant: AppButtonVariant.outlined,
            height: 40,
            onPressed: onManagePrizes,
          ),
        if (t.canEditDetails)
          AppButton(
            text: AppStrings.edit,
            variant: AppButtonVariant.outlined,
            height: 40,
            onPressed: onEdit,
          ),
        if (t.canCancel)
          AppButton(
            text: t.canDeleteDraft
                ? AppStrings.deleteDraft
                : AppStrings.cancelTournament,
            variant: AppButtonVariant.danger,
            height: 40,
            onPressed: onDelete,
          ),
        AppButton(
          text: AppStrings.viewAll,
          height: 40,
          onPressed: onSelect,
        ),
      ],
    );

    return Card(
      color: isSelected
          ? tokens.accentInk.withAlpha(15)
          : tokens.surface,
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacingTokens.s12),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadiusTokens.cardBorderRadius,
        side: BorderSide(
          color: isSelected ? tokens.accentInk : tokens.border,
        ),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    const SizedBox(height: AppSpacingTokens.s12),
                    actions,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: info),
                  const SizedBox(width: AppSpacingTokens.s16),
                  Flexible(child: actions),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
