import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/tournament_entity.dart';
import '../../domain/entities/tournament_match_entity.dart';
import '../tournament_cubit.dart';
import '../tournament_matches_cubit.dart';
import '../tournament_matches_state.dart';
import '../tournament_participants_cubit.dart';
import '../tournament_participants_state.dart';
import '../tournament_state.dart';
import 'dispute_resolution_dialog.dart';
import 'tournament_audit_logs_tab.dart';
import 'tournament_bracket_view.dart';
import 'tournament_disputes_tab.dart';
import 'tournament_list_tab.dart';
import 'tournament_participants_table.dart';

class TournamentTabBarView extends StatelessWidget {
  final TabController tabController;
  final TournamentState state;
  final TournamentEntity? selected;
  final ValueChanged<TournamentEntity> onEdit;

  const TournamentTabBarView({
    super.key,
    required this.tabController,
    required this.state,
    required this.selected,
    required this.onEdit,
  });

  void _openDisputeDialog(
    BuildContext context,
    TournamentMatchEntity match,
  ) {
    final currentSelected = selected;
    showDialog(
      context: context,
      builder: (ctx) => DisputeResolutionDialog(
        match: match,
        onResolve:
            ({
              required winnerId,
              required p1Score,
              required p2Score,
              required resolutionNotes,
            }) {
              if (currentSelected != null) {
                context.read<TournamentMatchesCubit>().resolveDispute(
                  match.id,
                  currentSelected.id,
                  winnerId: winnerId,
                  p1Score: p1Score,
                  p2Score: p2Score,
                  resolutionNotes: resolutionNotes,
                );
              }
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      controller: tabController,
      children: [
        TournamentListTab(
          tournaments: state.tournaments,
          selectedTournament: selected,
          onSelect: (t) => context.read<TournamentCubit>().selectTournament(t),
          onEdit: onEdit,
        ),
        BlocBuilder<TournamentParticipantsCubit, TournamentParticipantsState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.participants != curr.participants ||
              prev.errorMessage != curr.errorMessage,
          builder: (context, partState) {
            if (partState.status == TournamentParticipantsStatus.loading &&
                partState.participants.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (partState.status == TournamentParticipantsStatus.failure &&
                partState.participants.isEmpty) {
              return Center(
                child: Text(
                  partState.errorMessage ?? 'Failed to load participants',
                ),
              );
            }
            return TournamentParticipantsTable(
              tournamentStatus: selected?.status,
              participants: partState.participants,
              onApprovePayment: (p) => context
                  .read<TournamentParticipantsCubit>()
                  .approvePayment(p.id),
              onRejectPayment: (p, reason) => context
                  .read<TournamentParticipantsCubit>()
                  .rejectPayment(p.id, reason),
              onRecordCash: (p) => context
                  .read<TournamentParticipantsCubit>()
                  .recordCashPayment(p.id),
              onCheckIn: (p) => context
                  .read<TournamentParticipantsCubit>()
                  .checkInParticipant(p.id),
              onWithdraw: (p) => context
                  .read<TournamentParticipantsCubit>()
                  .withdrawParticipant(p.id),
            );
          },
        ),
        BlocBuilder<TournamentMatchesCubit, TournamentMatchesState>(
          buildWhen: (prev, curr) =>
              prev.matches != curr.matches || prev.status != curr.status,
          builder: (context, matchState) {
            final currentSelected = selected;
            return TournamentBracketView(
              tournament: currentSelected,
              matches: matchState.matches,
              onDrawBracket: () {
                if (currentSelected != null) {
                  context.read<TournamentMatchesCubit>().drawBracket(
                    currentSelected.id,
                  );
                }
              },
              onStartMatch: (m) {
                if (currentSelected != null) {
                  context.read<TournamentMatchesCubit>().startMatch(
                    m.id,
                    currentSelected.id,
                  );
                }
              },
              onResolveDispute: (m) => _openDisputeDialog(context, m),
            );
          },
        ),
        BlocBuilder<TournamentMatchesCubit, TournamentMatchesState>(
          buildWhen: (prev, curr) =>
              prev.disputedMatches != curr.disputedMatches,
          builder: (context, matchState) {
            return TournamentDisputesTab(
              disputedMatches: matchState.disputedMatches,
              onResolveDispute: (m) => _openDisputeDialog(context, m),
            );
          },
        ),
        TournamentAuditLogsTab(auditLogs: state.auditLogs),
      ],
    );
  }
}
