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
  final VoidCallback onEdit;

  const TournamentCard({
    super.key,
    required this.tournament,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final t = tournament;
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final prizePoolDisplay = t.computedPrizePool;
    final formattedPrizePool = prizePoolDisplay == prizePoolDisplay.truncateToDouble()
        ? prizePoolDisplay.toInt().toString()
        : prizePoolDisplay.toStringAsFixed(0);
    final formattedEntryFee = t.entryFee == t.entryFee.truncateToDouble()
        ? t.entryFee.toInt().toString()
        : t.entryFee.toStringAsFixed(0);

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacingTokens.s12,
          runSpacing: AppSpacingTokens.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              t.localizedTitle(isArabic),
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
          '${AppStrings.gameTitle}: ${t.gameTitle ?? "eSports"} | ${AppStrings.entryFee}: $formattedEntryFee | ${AppStrings.prizePool}: $formattedPrizePool',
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
                    final titleAr = r.titleAr?.trim() ?? '';
                    final titleEn = r.titleEn?.trim() ?? '';
                    final titleFallback = r.title?.trim() ?? '';
                    final label = isArabic
                        ? (titleAr.isNotEmpty
                              ? titleAr
                              : (titleFallback.isNotEmpty
                                    ? titleFallback
                                    : titleEn))
                        : (titleEn.isNotEmpty
                              ? titleEn
                              : (titleFallback.isNotEmpty
                                    ? titleFallback
                                    : titleAr));
                    final rewardVal = r.value;
                    final valStr = rewardVal != null
                        ? (rewardVal == rewardVal.truncateToDouble()
                              ? rewardVal.toInt().toString()
                              : rewardVal.toStringAsFixed(0))
                        : '';
                    if (r.isCash && valStr.isNotEmpty) {
                      return '$valStr ${r.currency ?? "EGP"}';
                    }
                    if (r.isPoints && valStr.isNotEmpty) {
                      return '$valStr XP';
                    }
                    if (r.isVoucher && valStr.isNotEmpty) {
                      return '$valStr%';
                    }
                    return label.isNotEmpty ? label : AppStrings.prizeTrophy;
                  })
                  .join(' + ');

              final medalColor = p.placement == 1
                  ? tokens.warning
                  : p.placement == 2
                  ? tokens.ink2
                  : tokens.accentInk;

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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 14,
                      color: medalColor,
                    ),
                    const SizedBox(width: AppSpacingTokens.s4),
                    Text(
                      '#${p.placement} $rewardsSummary',
                      style: AppTypographyTokens.caption(
                        color: tokens.ink,
                        isArabic: isArabic,
                      ),
                    ),
                  ],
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
        if (t.canEditDetails)
          AppButton(
            text: AppStrings.edit,
            variant: AppButtonVariant.outlined,
            height: 40,
            onPressed: onEdit,
          ),
        AppButton(
          text: AppStrings.manageTournament,
          variant: isSelected
              ? AppButtonVariant.outlined
              : AppButtonVariant.primary,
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
