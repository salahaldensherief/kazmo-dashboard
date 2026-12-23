import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/kazmo/kazmo_page_header.dart';

class TournamentHeaderBar extends StatelessWidget {
  final VoidCallback onRefresh;
  final VoidCallback onCreate;

  const TournamentHeaderBar({
    super.key,
    required this.onRefresh,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return KazmoPageHeader(
      title: AppStrings.tournamentsHub,
      subtitle: AppStrings.tournamentsHubSub,
      accentColor: AppColorTokens.of(context).warning,
      actions: [
        AppButton(
          text: AppStrings.refresh,
          variant: AppButtonVariant.outlined,
          icon: Icons.refresh_rounded,
          onPressed: onRefresh,
        ),
        AppButton(
          text: AppStrings.createTournament,
          icon: Icons.add_rounded,
          onPressed: onCreate,
        ),
      ],
    );
  }
}
