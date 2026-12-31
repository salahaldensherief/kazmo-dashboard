import 'package:kazmo_dashboard/core/utils/operational_branch.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'action_button.dart';

class QuickActionsCard extends StatelessWidget {
  final bool isSuperAdmin;

  const QuickActionsCard({super.key, this.isSuperAdmin = false});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final actions = isSuperAdmin
        ? _buildSuperAdminActions(context, colors)
        : _buildLoungeOwnerActions(context, colors);

    return Container(
      padding: const EdgeInsets.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: colors.accentBorder),
                ),
                child: Icon(
                  Icons.bolt_rounded,
                  color: colors.accentInk,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStrings.quickActions,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypographyTokens.title(
                    color: colors.ink,
                    isArabic: isArabic,
                  ).copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 320 ? 2 : 1;
              const gap = 10.0;
              final tileWidth =
                  (constraints.maxWidth - (cols - 1) * gap) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < actions.length; i++)
                    SizedBox(
                      width:
                          (cols == 2 &&
                              actions.length.isOdd &&
                              i == actions.length - 1)
                          ? constraints.maxWidth
                          : tileWidth,
                      child: actions[i],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSuperAdminActions(
    BuildContext context,
    AppColorTokens colors,
  ) {
    return [
      ActionButton(
        icon: Icons.add_business_outlined,
        label: AppStrings.addLounge,
        color: colors.purple,
        onTap: () => context.push(RouterKeys.superAdminLounges),
      ),
      ActionButton(
        icon: Icons.category_outlined,
        label: AppStrings.categories,
        color: colors.accent,
        onTap: () => context.push(RouterKeys.superAdminCategories),
      ),
      ActionButton(
        icon: Icons.people_outline,
        label: AppStrings.roleLabel,
        color: colors.cyan,
        onTap: () => context.push(RouterKeys.superAdminUsers),
      ),
      ActionButton(
        icon: Icons.payments_outlined,
        label: AppStrings.payouts,
        color: colors.success,
        onTap: () => context.push(RouterKeys.superAdminPayouts),
      ),
    ];
  }

  List<Widget> _buildLoungeOwnerActions(
    BuildContext context,
    AppColorTokens colors,
  ) {
    final branch = context.operationalLoungeId(watch: true);
    final guard = branch == null
        ? null
        : BranchOperationGuard.capture(context, branch);
    final canCreate =
        guard != null &&
        (guard.allows('bookings.manage') || guard.allows('bookings_create'));
    return [
      if (canCreate)
        ActionButton(
          icon: Icons.add_circle_outline_rounded,
          label: AppStrings.newBooking,
          color: colors.accent,
          onTap: () {
            final loungeId = context.operationalLoungeId();
            if (loungeId != null) {
              showDialog(
                context: context,
                useRootNavigator: false,
                builder: (context) => AddBookingDialog(loungeId: loungeId),
              );
            }
          },
        ),
      ActionButton(
        icon: Icons.live_tv_rounded,
        label: AppStrings.bookings,
        color: colors.cyan,
        onTap: () => context.push(RouterKeys.loungeAdminLiveOps),
      ),
      ActionButton(
        icon: Icons.meeting_room_outlined,
        label: AppStrings.rooms,
        color: colors.success,
        onTap: () => context.push(RouterKeys.loungeAdminRooms),
      ),
      ActionButton(
        icon: Icons.fastfood_outlined,
        label: AppStrings.extras,
        color: colors.purple,
        onTap: () => context.push(RouterKeys.loungeAdminExtras),
      ),
    ];
  }
}
