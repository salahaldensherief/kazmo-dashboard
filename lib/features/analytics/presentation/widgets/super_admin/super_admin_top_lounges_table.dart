import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import '../../dashboard_cubit.dart';
import '../../dashboard_state.dart';

class SuperAdminTopLoungesTable extends StatelessWidget {
  const SuperAdminTopLoungesTable({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final formatter = NumberFormat('#,##0');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: colors.border),
      ),
      child: BlocBuilder<DashboardCubit, DashboardState>(
        buildWhen: (prev, curr) =>
            prev.status != curr.status || prev.topLounges != curr.topLounges,
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: colors.success,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.topPerformingLounges,
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  AppButton(
                    text: 'sa_view_all'.tr(),
                    variant: AppButtonVariant.text,
                    onPressed: () => context.go(RouterKeys.superAdminLounges),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.status == FeatureStatus.loading &&
                  state.topLounges.isEmpty)
                Column(
                  children: List.generate(
                    4,
                    (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ShimmerLoading.rounded(
                        width: double.infinity,
                        height: 44,
                      ),
                    ),
                  ),
                )
              else if (state.topLounges.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.storefront_outlined,
                        size: 36,
                        color: colors.inkMuted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppStrings.noResultsMatching.replaceFirst('"{}"', ''),
                        style: TextStyle(
                          color: colors.inkSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Text(
                          'sa_top_lounges_col_lounge'.tr(),
                          style: _headerStyle(colors),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'sa_top_lounges_col_bookings'.tr(),
                          textAlign: TextAlign.end,
                          style: _headerStyle(colors),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'sa_top_lounges_col_revenue'.tr(),
                          textAlign: TextAlign.end,
                          style: _headerStyle(colors),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: colors.border),
                for (
                  var i = 0;
                  i <
                      (state.topLounges.length > 5
                          ? 5
                          : state.topLounges.length);
                  i++
                ) ...[
                  if (i > 0) Divider(height: 1, color: colors.border),
                  _buildRow(context, state.topLounges[i], i + 1, formatter),
                ],
              ],
            ],
          );
        },
      ),
    );
  }

  TextStyle _headerStyle(AppColorTokens colors) => TextStyle(
    color: colors.inkMuted,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );

  Widget _buildRow(
    BuildContext context,
    Map<String, dynamic> lounge,
    int rank,
    NumberFormat formatter,
  ) {
    final colors = AppColorTokens.of(context);
    final name = lounge['lounge_name']?.toString() ?? AppStrings.anonymous;
    final bookings = (lounge['bookings_count'] as num?)?.toInt() ?? 0;
    final revenue = (lounge['total_revenue'] as num?)?.toDouble() ?? 0;

    return InkWell(
      onTap: () => context.go(RouterKeys.superAdminLounges),
      borderRadius: BorderRadius.circular(AppRadiusTokens.control),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: rank == 1
                          ? colors.accentSoft
                          : colors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$rank',
                      style: TextStyle(
                        color: rank == 1
                            ? colors.accentInk
                            : colors.inkSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                formatter.format(bookings),
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                '${formatter.format(revenue.round())} ${AppStrings.egp}',
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: colors.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
