import 'package:kazmo_dashboard/core/utils/operational_branch.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_section_header.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_state.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_state.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/widgets/open_shift_dialog.dart';
import '../lounge_stats_cubit.dart';
import '../lounge_stats_state.dart';

class NeedsAttentionPanel extends StatelessWidget {
  final bool isSuperAdmin;

  const NeedsAttentionPanel({super.key, this.isSuperAdmin = false});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final user = context.read<LoginCubit>().state.user;
    final isCashier = user?.role == UserRole.cashier;

    return BlocBuilder<BookingCubit, BookingState>(
      buildWhen: (prev, curr) =>
          prev.bookings != curr.bookings || prev.status != curr.status,
      builder: (context, bookingState) {
        return BlocBuilder<ClientRequestsCubit, ClientRequestsState>(
          buildWhen: (prev, curr) =>
              prev.requests != curr.requests || prev.status != curr.status,
          builder: (context, reqState) {
            return BlocBuilder<LoungeStatsCubit, LoungeStatsState>(
              buildWhen: (prev, curr) =>
                  prev.stats?.lowStockItems != curr.stats?.lowStockItems ||
                  prev.status != curr.status,
              builder: (context, statsState) {
                return BlocBuilder<ShiftCubit, ShiftState>(
                  buildWhen: (prev, curr) => prev.status != curr.status,
                  builder: (context, shiftState) {
                    final hasLoadFailure =
                        bookingState.status == BookingStatusState.failure ||
                        reqState.status == ClientRequestsStatus.failure ||
                        statsState.status == LoungeStatsStatus.failure ||
                        shiftState.status == ShiftStatus.error;
                    final isLoadingData =
                        !hasLoadFailure &&
                        (bookingState.status == BookingStatusState.initial ||
                            bookingState.status == BookingStatusState.loading ||
                            reqState.status == ClientRequestsStatus.initial ||
                            reqState.status == ClientRequestsStatus.loading ||
                            statsState.status == LoungeStatsStatus.initial ||
                            statsState.status == LoungeStatsStatus.loading ||
                            shiftState.status == ShiftStatus.loading);
                    final dataVerified = !hasLoadFailure && !isLoadingData;
                    final bookings = bookingState.bookings;

                    final pendingProofs = bookings
                        .where((booking) => booking.needsPaymentProofReview)
                        .toList();
                    final unattendedRequests = reqState.requests
                        .where((r) => !r.isAttended)
                        .toList();
                    final lowStockCount = statsState.stats?.lowStockItems ?? 0;
                    final hasNoActiveShift =
                        isCashier && shiftState.status == ShiftStatus.initial;

                    final totalAlerts =
                        pendingProofs.length +
                        unattendedRequests.length +
                        (lowStockCount > 0 ? 1 : 0) +
                        (hasNoActiveShift ? 1 : 0);

                    final colors = AppColorTokens.of(context);
                    final isAllClear = totalAlerts == 0 && dataVerified;

                    if (isAllClear) {
                      return _AllClearBanner(colors: colors);
                    }

                    return Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadiusTokens.cardBorderRadius,
                        border: Border.all(
                          color: totalAlerts > 0 || hasLoadFailure
                              ? colors.warning.withValues(alpha: 0.45)
                              : colors.border,
                        ),
                        boxShadow: [
                          ...colors.cardShadow,
                          if (totalAlerts > 0)
                            BoxShadow(
                              color: colors.warning.withValues(alpha: 0.1),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (totalAlerts > 0)
                            Container(
                              height: 2.5,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: AlignmentDirectional.centerStart,
                                  end: AlignmentDirectional.centerEnd,
                                  colors: [
                                    colors.warning,
                                    colors.warning.withValues(alpha: 0.1),
                                  ],
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.all(AppSpacingTokens.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeader(colors, totalAlerts),
                                const SizedBox(height: AppSpacingTokens.s12),
                                if (hasLoadFailure) ...[
                                  Text(
                                    'dashboard_data_unavailable'.tr(),
                                    style: TextStyle(color: colors.warning),
                                  ),
                                  const SizedBox(height: AppSpacingTokens.s12),
                                ] else if (isLoadingData) ...[
                                  const LinearProgressIndicator(),
                                  if (totalAlerts > 0)
                                    const SizedBox(
                                      height: AppSpacingTokens.s12,
                                    ),
                                ],
                                if (hasNoActiveShift)
                                  _AttentionTile(
                                    icon: Icons.access_time_filled_outlined,
                                    title: AppStrings.noActiveShiftAlert,
                                    color: colors.warning,
                                    actionText: AppStrings.openShiftNow,
                                    onAction: () => _handleOpenShift(
                                      context,
                                      context.operationalLoungeId() ?? '',
                                    ),
                                  ),
                                if (pendingProofs.isNotEmpty) ...[
                                  if (hasNoActiveShift)
                                    const SizedBox(height: 10),
                                  _AttentionTile(
                                    icon: Icons.receipt_long_outlined,
                                    title: AppStrings.paymentProofsAlert(
                                      pendingProofs.length,
                                    ),
                                    color: colors.cyan,
                                    actionText: AppStrings.verifyNow,
                                    onAction: () => context.push(
                                      RouterKeys.loungeAdminLiveOps,
                                    ),
                                  ),
                                ],
                                if (unattendedRequests.isNotEmpty) ...[
                                  if (hasNoActiveShift ||
                                      pendingProofs.isNotEmpty)
                                    const SizedBox(height: 10),
                                  _AttentionTile(
                                    icon: Icons.notifications_active_outlined,
                                    title: AppStrings.unattendedRequestsAlert(
                                      unattendedRequests.length,
                                    ),
                                    color: colors.warning,
                                    actionText: AppStrings.attendNow,
                                    onAction: () => context.push(
                                      RouterKeys.loungeAdminLiveOps,
                                    ),
                                  ),
                                ],
                                if (lowStockCount > 0) ...[
                                  if (hasNoActiveShift ||
                                      pendingProofs.isNotEmpty ||
                                      unattendedRequests.isNotEmpty)
                                    const SizedBox(height: 10),
                                  _AttentionTile(
                                    icon: Icons.inventory_2_outlined,
                                    title: AppStrings.lowStockAlert(
                                      lowStockCount,
                                    ),
                                    color: colors.danger,
                                    actionText: AppStrings.manageStock,
                                    onAction: () => context.push(
                                      RouterKeys.loungeAdminExtras,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(AppColorTokens colors, int totalAlerts) {
    return AppSectionHeader(
      title: AppStrings.needsAttention,
      icon: totalAlerts > 0
          ? Icons.warning_amber_rounded
          : Icons.check_circle_outline,
      iconColor: totalAlerts > 0 ? colors.warning : colors.success,
      badgeCount: totalAlerts > 0 ? totalAlerts : null,
      badgeColor: colors.warning,
    );
  }

  void _handleOpenShift(BuildContext context, String loungeId) {
    final shiftCubit = context.read<ShiftCubit>();
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (diagContext) => OpenShiftDialog(
        isDismissible: true,
        onConfirm: (startingCash) async {
          await shiftCubit.openShift(loungeId, startingCash);
          if (diagContext.mounted &&
              shiftCubit.state.activeShift != null &&
              shiftCubit.state.status != ShiftStatus.error) {
            Navigator.pop(diagContext);
          }
        },
      ),
    );
  }
}

class _AllClearBanner extends StatelessWidget {
  const _AllClearBanner({required this.colors});

  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            Color.alphaBlend(
              colors.success.withValues(alpha: colors.isDark ? 0.14 : 0.08),
              colors.surface,
            ),
            colors.surface,
          ],
        ),
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(
          color: colors.success.withValues(alpha: colors.isDark ? 0.34 : 0.28),
        ),
        boxShadow: colors.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  colors.success.withValues(alpha: colors.isDark ? 0.24 : 0.18),
                  colors.success.withValues(alpha: 0.08),
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(color: colors.success.withValues(alpha: 0.36)),
            ),
            child: Icon(
              Icons.verified_rounded,
              color: colors.success,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.noPendingActions,
                  style: AppTypographyTokens.title(
                    color: colors.ink,
                    isArabic: isArabic,
                  ).copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.noPendingActionsSubtitle,
                  style: AppTypographyTokens.caption(
                    color: colors.inkSecondary,
                    isArabic: isArabic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: colors.successSoft,
              borderRadius: AppRadiusTokens.pillBorderRadius,
              border: Border.all(color: colors.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: colors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  AppStrings.systemHealth,
                  style: TextStyle(
                    color: colors.success,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final String actionText;
  final VoidCallback onAction;

  const _AttentionTile({
    required this.icon,
    required this.title,
    required this.color,
    required this.actionText,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: color.withValues(alpha: 0.34)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypographyTokens.label(
                color: colors.ink,
                isArabic: isArabic,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 10),
          AppButton(
            text: actionText,
            variant: AppButtonVariant.outlined,
            height: 40,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
