import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/status_badge.dart';
import '../../domain/entities/tournament_entity.dart';

class TournamentStatusBadge extends StatelessWidget {
  final TournamentStatus status;

  const TournamentStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    switch (status) {
      case TournamentStatus.published:
        return StatusBadge(text: AppStrings.active, color: AppColorTokens.of(context).success);
      case TournamentStatus.inProgress:
        return StatusBadge(
          text: AppStrings.inProgress,
          color: AppColorTokens.of(context).accentInk,
        );
      case TournamentStatus.completed:
        return StatusBadge(text: AppStrings.completed, color: Colors.blue);
      case TournamentStatus.cancelled:
        return StatusBadge(text: AppStrings.cancelled, color: AppColorTokens.of(context).danger);
      case TournamentStatus.draft:
        return StatusBadge(text: AppStrings.pending, color: AppColorTokens.of(context).warning);
      case TournamentStatus.registrationOpen:
      case TournamentStatus.registrationClosed:
      case TournamentStatus.checkInOpen:
      case TournamentStatus.checkInClosed:
      case TournamentStatus.drawCompleted:
        return StatusBadge(text: status.name, color: AppColorTokens.of(context).accentInk);
    }
  }
}
