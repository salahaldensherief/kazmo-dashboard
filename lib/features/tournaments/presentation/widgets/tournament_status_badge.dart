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
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    switch (status) {
      case TournamentStatus.published:
        return StatusBadge(text: AppStrings.active, color: tokens.success);
      case TournamentStatus.inProgress:
        return StatusBadge(
          text: AppStrings.inProgress,
          color: tokens.accentInk,
        );
      case TournamentStatus.completed:
        return StatusBadge(text: AppStrings.completed, color: tokens.accent);
      case TournamentStatus.cancelled:
        return StatusBadge(text: AppStrings.cancelled, color: tokens.danger);
      case TournamentStatus.draft:
        return StatusBadge(text: AppStrings.pending, color: tokens.warning);
      case TournamentStatus.registrationOpen:
        return StatusBadge(
          text: isArabic ? 'التسجيل مفتوح' : 'Registration Open',
          color: tokens.accentInk,
        );
      case TournamentStatus.registrationClosed:
        return StatusBadge(
          text: isArabic ? 'التسجيل مغلق' : 'Registration Closed',
          color: tokens.warning,
        );
      case TournamentStatus.checkInOpen:
        return StatusBadge(
          text: isArabic ? 'تسجيل الحضور مفتوح' : 'Check-In Open',
          color: tokens.success,
        );
      case TournamentStatus.checkInClosed:
        return StatusBadge(
          text: isArabic ? 'تسجيل الحضور مغلق' : 'Check-In Closed',
          color: tokens.ink2,
        );
      case TournamentStatus.drawCompleted:
        return StatusBadge(
          text: isArabic ? 'تمت القرعة' : 'Draw Completed',
          color: tokens.accentInk,
        );
    }
  }
}
