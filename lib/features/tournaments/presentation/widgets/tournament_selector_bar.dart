import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../domain/entities/tournament_entity.dart';
import 'tournament_status_badge.dart';

class TournamentSelectorBar extends StatelessWidget {
  final List<TournamentEntity> tournaments;
  final TournamentEntity? selected;
  final ValueChanged<TournamentEntity> onSelect;
  final VoidCallback onManagePrizes;
  final VoidCallback onPublish;
  final VoidCallback onDeleteDraft;
  final VoidCallback onCancel;
  final VoidCallback onAwardPrizes;
  final VoidCallback onComplete;

  const TournamentSelectorBar({
    super.key,
    required this.tournaments,
    required this.selected,
    required this.onSelect,
    required this.onManagePrizes,
    required this.onPublish,
    required this.onDeleteDraft,
    required this.onCancel,
    required this.onAwardPrizes,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (tournaments.isEmpty) return const SizedBox.shrink();
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final current = selected;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '${AppStrings.tournaments}: ',
                style: TextStyle(
                  color: tokens.ink2,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    isDense: true,
                    value: current?.id,
                    dropdownColor: tokens.surface,
                    style: TextStyle(
                      color: tokens.ink,
                      fontFamilyFallback: const ['Tajawal'],
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    items: tournaments.map((t) {
                      return DropdownMenuItem(
                        value: t.id,
                        child: Text(
                          '${t.localizedTitle(isArabic)} (${t.gameTitle ?? "eSports"}) - ${t.registeredCount}/${t.maxPlayers}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (id) {
                      final found = tournaments
                          .where((t) => t.id == id)
                          .firstOrNull;
                      if (found != null) {
                        onSelect(found);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          if (current != null) ...[
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TournamentStatusBadge(status: current.status),
                if (current.canManagePrizes)
                  AppButton(
                    text: AppStrings.managePrizes,
                    icon: Icons.emoji_events_outlined,
                    variant: AppButtonVariant.outlined,
                    height: 36,
                    fontSize: 12.sp,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    onPressed: onManagePrizes,
                  ),
                if (current.isDraft) ...[
                  AppButton(
                    text: AppStrings.publishTournament,
                    variant: AppButtonVariant.success,
                    height: 36,
                    fontSize: 12.sp,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    onPressed: onPublish,
                  ),
                  if (current.registeredCount == 0)
                    AppButton(
                      text: AppStrings.deleteDraft,
                      variant: AppButtonVariant.danger,
                      height: 36,
                      fontSize: 12.sp,
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      onPressed: onDeleteDraft,
                    )
                  else
                    AppButton(
                      text: AppStrings.cancelTournament,
                      variant: AppButtonVariant.danger,
                      height: 36,
                      fontSize: 12.sp,
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      onPressed: onCancel,
                    ),
                ] else if (!current.isCancelled && !current.isCompleted) ...[
                  AppButton(
                    text: AppStrings.cancelTournament,
                    variant: AppButtonVariant.danger,
                    height: 36,
                    fontSize: 12.sp,
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    onPressed: onCancel,
                  ),
                ],
                if (current.isInProgress ||
                    current.status == TournamentStatus.drawCompleted) ...[
                  AppButton(
                    text: AppStrings.completeTournament,
                    variant: AppButtonVariant.outlined,
                    height: 36,
                    fontSize: 12.sp,
                    onPressed: onComplete,
                  ),
                ],
                if (current.isCompleted) ...[
                  AppButton(
                    text: AppStrings.awardTournamentPrizes,
                    variant: AppButtonVariant.success,
                    icon: Icons.emoji_events_outlined,
                    height: 36,
                    fontSize: 12.sp,
                    onPressed: onAwardPrizes,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
