import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_stat_tile.dart';
import '../cubit/lounge_cubit.dart';
import '../cubit/lounge_state.dart';
import '../widgets/lounges_header.dart';
import '../widgets/lounges_data_table.dart';

class LoungesPage extends StatefulWidget {
  const LoungesPage({super.key});

  @override
  State<LoungesPage> createState() => _LoungesPageState();
}

class _LoungesPageState extends State<LoungesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LoungeCubit>().fetchLounges();
    });
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return DashboardLayout(
      title: AppStrings.lounges,
      activeRoute: AppStrings.lounges,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LoungesHeader(),
          const SizedBox(height: 18),
          BlocBuilder<LoungeCubit, LoungeState>(
            buildWhen: (prev, curr) => prev.lounges != curr.lounges,
            builder: (context, state) {
              final colors = AppColorTokens.of(context);
              final total = state.lounges.length;
              final active = state.lounges.where((l) => l.isActive).length;
              final open = state.lounges.where((l) => l.isOpen).length;
              final inactive = total - active;

              return KazmoStatStrip(
                tiles: [
                  KazmoStatTile(
                    label: 'lounges_kpi_total'.tr(),
                    value: '$total',
                    icon: Icons.storefront_outlined,
                    accentColor: colors.accentInk,
                  ),
                  KazmoStatTile(
                    label: 'lounges_kpi_active'.tr(),
                    value: '$active',
                    icon: Icons.check_circle_outline_rounded,
                    accentColor: colors.success,
                  ),
                  KazmoStatTile(
                    label: 'lounges_kpi_open'.tr(),
                    value: '$open',
                    icon: Icons.sensors_rounded,
                    accentColor: colors.cyan,
                  ),
                  KazmoStatTile(
                    label: 'lounges_kpi_inactive'.tr(),
                    value: '$inactive',
                    icon: Icons.pause_circle_outline_rounded,
                    accentColor: colors.warning,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const LoungesDataTable(),
        ],
      ),
    );
  }
}
