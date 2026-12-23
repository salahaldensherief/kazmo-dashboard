import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_stat_tile.dart';
import '../cubit/admin_management_cubit.dart';
import '../cubit/admin_management_state.dart';

class UsersStatsGrid extends StatelessWidget {
  const UsersStatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<AdminManagementCubit, AdminManagementState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.admins != current.admins,
      builder: (context, state) {
        final colors = AppColorTokens.of(context);
        final formatter = NumberFormat('#,##0');
        final totalUsers = state.admins.length;
        final totalReferrals = state.admins.fold<int>(
          0,
          (sum, user) => sum + user.referralCount,
        );
        final totalPoints = state.admins.fold<int>(
          0,
          (sum, user) => sum + user.pointsBalance,
        );

        return KazmoStatStrip(
          tiles: [
            KazmoStatTile(
              label: AppStrings.users,
              value: formatter.format(totalUsers),
              icon: Icons.people_outline_rounded,
              accentColor: colors.accentInk,
            ),
            KazmoStatTile(
              label: AppStrings.totalReferrals,
              value: formatter.format(totalReferrals),
              icon: Icons.share_outlined,
              accentColor: colors.cyan,
            ),
            KazmoStatTile(
              label: AppStrings.totalPointsBalance,
              value: formatter.format(totalPoints),
              unit: AppStrings.pointsUnit,
              icon: Icons.stars_outlined,
              accentColor: colors.warning,
            ),
          ],
        );
      },
    );
  }
}
