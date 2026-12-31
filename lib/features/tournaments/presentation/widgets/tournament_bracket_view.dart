import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../domain/entities/tournament_entity.dart';
import '../../domain/entities/tournament_match_entity.dart';

class TournamentBracketView extends StatelessWidget {
  final TournamentEntity? tournament;
  final List<TournamentMatchEntity> matches;
  final VoidCallback onDrawBracket;
  final VoidCallback? onRefresh;
  final Function(TournamentMatchEntity match) onStartMatch;
  final ValueChanged<TournamentMatchEntity>? onResolveDispute;

  const TournamentBracketView({
    super.key,
    this.tournament,
    required this.matches,
    required this.onDrawBracket,
    this.onRefresh,
    required this.onStartMatch,
    this.onResolveDispute,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    if (matches.isEmpty) {
      final canDraw = tournament?.canDrawBracket ?? false;

      return Container(
        padding: EdgeInsets.all(40.r),
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: tokens.border),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.account_tree_outlined,
                size: 64.r,
                color: tokens.accentInk,
              ),
              SizedBox(height: 16.h),
              Text(
                AppStrings.drawBracket,
                style: TextStyle(
                  color: tokens.ink,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                '${AppStrings.users}: ${tournament?.registeredCount ?? 0} / ${tournament?.minPlayers ?? 4}',
                style: TextStyle(
                  color: tokens.ink2,
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(height: 24.h),
              AppButton(
                text: AppStrings.drawBracket,
                icon: Icons.shuffle,
                onPressed: canDraw ? onDrawBracket : null,
              ),
            ],
          ),
        ),
      );
    }

    // Group matches by round
    final Map<int, List<TournamentMatchEntity>> rounds = {};
    final bronze = matches.where((m) => m.isThirdPlace).toList();
    for (var m in matches) {
      if (m.isThirdPlace) continue;
      rounds.putIfAbsent(m.round, () => []).add(m);
    }

    final sortedRounds = rounds.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onRefresh != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                text: AppStrings.refresh,
                variant: AppButtonVariant.outlined,
                icon: Icons.refresh,
                onPressed: onRefresh,
              ),
            ],
          ),
          SizedBox(height: 12.h),
        ],
        Expanded(
          child: InteractiveViewer(
            constrained: false,
            boundaryMargin: const EdgeInsets.all(80),
            minScale: 0.5,
            maxScale: 2.5,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...sortedRounds.map((r) {
                  final roundMatches = rounds[r]!;
                  return _buildRoundColumn(
                    context,
                    r,
                    sortedRounds.last,
                    roundMatches,
                  );
                }),
                if (bronze.isNotEmpty)
                  _buildRoundColumn(
                    context,
                    0,
                    sortedRounds.length,
                    bronze,
                    title: AppStrings.thirdPlace,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoundColumn(
    BuildContext context,
    int roundNumber,
    int totalRounds,
    List<TournamentMatchEntity> roundMatches, {
    String? title,
  }) {
    final tokens = AppColorTokens.of(context);
    String roundTitle = '${AppStrings.roundLabel} $roundNumber';
    if (roundNumber == totalRounds) {
      roundTitle = AppStrings.finalRound;
    } else if (roundNumber == totalRounds - 1) {
      roundTitle = AppStrings.semiFinal;
    } else if (roundNumber == totalRounds - 2) {
      roundTitle = AppStrings.quarterFinal;
    }

    return Container(
      width: 268,
      margin: const EdgeInsetsDirectional.only(end: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: tokens.accentInk.withAlpha(80)),
            ),
            child: Text(
              title ?? roundTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tokens.accentInk,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          ...roundMatches.map(
            (m) => RepaintBoundary(child: _buildMatchCard(context, m)),
          ),
        ],
      ),
    );
  }

  Widget? _buildStatusChip(BuildContext context, TournamentMatchEntity match) {
    final tokens = AppColorTokens.of(context);
    String? label;
    Color? color;

    if (match.isBye) {
      label = AppStrings.byeLabel;
      color = tokens.info;
    } else if (match.isDisputed) {
      label = AppStrings.disputedTag;
      color = tokens.danger;
    } else if (match.status == MatchStatus.pendingConfirmation) {
      label = AppStrings.matchStatusPendingConfirmation;
      color = tokens.warning;
    } else if (match.isInProgress) {
      label = AppStrings.matchStatusLive;
      color = tokens.accentInk;
    } else if (match.isCompleted) {
      label = AppStrings.matchStatusCompleted;
      color = tokens.success;
    }

    if (label == null || color == null) return null;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMatchCard(BuildContext context, TournamentMatchEntity match) {
    final tokens = AppColorTokens.of(context);
    final bool p1Won =
        match.winnerId != null && match.winnerId == match.player1Id;
    final bool p2Won =
        match.winnerId != null && match.winnerId == match.player2Id;
    final bool showScore =
        !match.isScheduled ||
        match.player1Score != 0 ||
        match.player2Score != 0;
    final bool isDisputeClickable =
        match.isDisputed && onResolveDispute != null;
    final statusChip = _buildStatusChip(context, match);

    final borderColor = match.isDisputed
        ? tokens.danger
        : match.status == MatchStatus.pendingConfirmation
        ? tokens.warning
        : match.isInProgress
        ? tokens.accentInk
        : match.isCompleted
        ? tokens.success.withAlpha(110)
        : tokens.border;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Material(
        color: match.isDisputed
            ? tokens.danger.withAlpha(18)
            : tokens.surface,
        borderRadius: BorderRadius.circular(10.r),
        child: InkWell(
          onTap: isDisputeClickable ? () => onResolveDispute!(match) : null,
          borderRadius: BorderRadius.circular(10.r),
          child: Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: borderColor,
                width: (match.isDisputed ||
                        match.status == MatchStatus.pendingConfirmation)
                    ? 1.8
                    : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'tournament_match_number'.tr(
                          args: [(match.matchNumber).toString()],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: tokens.ink2,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (statusChip != null) ...[
                      SizedBox(width: 6.w),
                      Flexible(child: statusChip),
                    ],
                  ],
                ),
                SizedBox(height: 10.h),
                // Player 1
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: p1Won
                        ? tokens.success.withAlpha(30)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          match.player1Name ?? AppStrings.tbdSlot,
                          style: TextStyle(
                            color: match.player1Name != null
                                ? tokens.ink
                                : tokens.ink2,
                            fontSize: 13.sp,
                            fontWeight: p1Won
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        showScore ? '${match.player1Score}' : '—',
                        style: TextStyle(
                          color: p1Won
                              ? tokens.success
                              : (showScore ? tokens.ink : tokens.ink2),
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: tokens.border, height: 12),
                // Player 2
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: p2Won
                        ? tokens.success.withAlpha(30)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          match.player2Name ?? AppStrings.tbdSlot,
                          style: TextStyle(
                            color: match.player2Name != null
                                ? tokens.ink
                                : tokens.ink2,
                            fontSize: 13.sp,
                            fontWeight: p2Won
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        showScore ? '${match.player2Score}' : '—',
                        style: TextStyle(
                          color: p2Won
                              ? tokens.success
                              : (showScore ? tokens.ink : tokens.ink2),
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                if (match.canStart) ...[
                  SizedBox(height: 10.h),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: AppStrings.startSession,
                      fontSize: 11.sp,
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      variant: AppButtonVariant.outlined,
                      onPressed: () => onStartMatch(match),
                    ),
                  ),
                ] else if (isDisputeClickable) ...[
                  SizedBox(height: 10.h),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: AppStrings.resolveDispute,
                      fontSize: 11.sp,
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      variant: AppButtonVariant.danger,
                      onPressed: () => onResolveDispute!(match),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
