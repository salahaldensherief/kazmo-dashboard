import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/di/provider_scope.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import '../../../domain/entities/shift_entity.dart';
import '../shift_cubit.dart';
import '../shift_state.dart';
import 'open_shift_dialog.dart';
import 'close_shift_dialog.dart';
import 'add_expense_dialog.dart';
import 'shift_handover_summary_dialog.dart';

class ShiftHeaderBanner extends StatelessWidget {
  const ShiftHeaderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<LoginCubit, LoginState>(
      buildWhen: (prev, curr) => prev.user != curr.user,
      builder: (context, loginState) {
        final user = loginState.user;
        if (user == null || user.isSuperAdmin) return const SizedBox.shrink();
        final loungeId = user.loungeId ?? '';
        if (loungeId.isEmpty) return const SizedBox.shrink();

        return BlocBuilder<ShiftCubit, ShiftState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.activeShift != curr.activeShift,
          builder: (context, state) {
            final activeShift = state.activeShift;
            if (state.status == ShiftStatus.initial && activeShift == null) {
              return _buildNoActiveShiftBanner(
                context,
                loungeId,
                isMandatory: user.isCashier,
              );
            }

            if (activeShift != null && activeShift.loungeId == loungeId) {
              return _buildActiveShiftBanner(context, activeShift, loungeId);
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }

  Widget _buildNoActiveShiftBanner(
    BuildContext context,
    String loungeId, {
    bool isMandatory = false,
  }) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            Color.alphaBlend(
              (isMandatory ? tokens.danger : tokens.warning).withValues(
                alpha: tokens.isDark ? 0.18 : 0.1,
              ),
              tokens.surface,
            ),
            tokens.surface,
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: (isMandatory ? tokens.danger : tokens.warning).withValues(
              alpha: 0.34,
            ),
          ),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacingTokens.s12,
        runSpacing: AppSpacingTokens.s8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isMandatory ? Icons.warning_amber_rounded : Icons.info_outline,
                color: isMandatory ? tokens.danger : tokens.warning,
                size: 18,
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Flexible(
                child: Text(
                  AppStrings.noActiveShift,
                  style: AppTypographyTokens.label(
                    color: isMandatory ? tokens.danger : tokens.ink,
                    isArabic: isArabic,
                  ),
                ),
              ),
            ],
          ),
          AppButton(
            text: AppStrings.openNewShift,
            onPressed: () => _showOpenShiftDialog(
              context,
              loungeId,
              isDismissible: !isMandatory,
            ),
            variant: AppButtonVariant.primary,
            height: 36,
          ),
        ],
      ),
    );
  }

  Widget _buildActiveShiftBanner(
    BuildContext context,
    ShiftEntity shift,
    String loungeId,
  ) {
    final startTime = DateFormat(
      'hh:mm a',
      context.locale.languageCode,
    ).format(shift.startTime);
    final user = context.read<LoginCubit>().state.user;
    final bool isMyShift = user?.id == shift.cashierId;
    final permissions = context.watch<PermissionsCubit>();
    final canClose =
        user != null &&
        user.isActive &&
        !user.isBanned &&
        shift.loungeId == loungeId &&
        user.loungeId == loungeId &&
        (isMyShift || user.isLoungeAdmin) &&
        permissions.hasLoadedAccess(user.role.name, user.id, loungeId) &&
        permissions.hasPermission(
          'shift_close',
          userRole: user.role.name,
          userId: user.id,
        );

    final tokens = AppColorTokens.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            Color.alphaBlend(
              tokens.success.withValues(alpha: tokens.isDark ? 0.1 : 0.05),
              tokens.surface,
            ),
            tokens.surface,
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: Color.alphaBlend(
              tokens.success.withValues(alpha: 0.22),
              tokens.border,
            ),
          ),
        ),
      ),
      child: Wrap(
        spacing: AppSpacingTokens.s12,
        runSpacing: AppSpacingTokens.s8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          KazmoTag(
            label: AppStrings.shiftActive,
            tone: KazmoTone.success,
            showDot: true,
          ),
          _buildInfoItem(
            context,
            AppStrings.cashier,
            shift.cashierName ?? AppStrings.notAvailable,
          ),
          _buildInfoItem(
            context,
            AppStrings.startTimeLabel,
            startTime,
            isNumeric: true,
          ),
          if (isMyShift) ...[
            AppButton(
              text: AppStrings.recordExpense,
              icon: Icons.receipt_long_outlined,
              variant: AppButtonVariant.outlined,
              height: 36,
              onPressed: () => _showAddExpenseDialog(context, shift, loungeId),
            ),
            if (canClose)
              AppButton(
                text: AppStrings.closeShift,
                onPressed: () =>
                    _showCloseShiftDialog(context, shift, loungeId),
                variant: AppButtonVariant.danger,
                height: 36,
              ),
          ] else if (canClose) ...[
            AppButton(
              text: 'close_shift_handover'.tr(),
              onPressed: () => _showCloseShiftDialog(context, shift, loungeId),
              variant: AppButtonVariant.danger,
              height: 36,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value, {
    bool isNumeric = false,
  }) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacingTokens.s4,
      runSpacing: 2,
      children: [
        Text(
          '$label:',
          style: AppTypographyTokens.caption(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        if (isNumeric)
          KazmoNumText(value, size: 13, weight: FontWeight.w600)
        else
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypographyTokens.label(
              color: tokens.ink,
              isArabic: isArabic,
            ),
          ),
      ],
    );
  }

  void _showOpenShiftDialog(
    BuildContext context,
    String loungeId, {
    bool isDismissible = true,
  }) {
    final shiftCubit = context.read<ShiftCubit>();
    final loginCubit = context.read<LoginCubit>();
    final permissionsCubit = context.read<PermissionsCubit>();

    showDialog(
      context: context,
      barrierDismissible: isDismissible,
      builder: (diagContext) => MultiBlocProviderScope(
        providers: [
          BlocProvider.value(value: shiftCubit),
          BlocProvider.value(value: loginCubit),
          BlocProvider.value(value: permissionsCubit),
        ],
        child: OpenShiftDialog(
          isDismissible: isDismissible,
          onConfirm: (startingCash) async {
            await shiftCubit.openShift(loungeId, startingCash);
            if (diagContext.mounted &&
                shiftCubit.state.activeShift != null &&
                shiftCubit.state.status != ShiftStatus.error) {
              Navigator.pop(diagContext);
            }
          },
        ),
      ),
    );
  }

  void _showCloseShiftDialog(
    BuildContext context,
    ShiftEntity shift,
    String loungeId,
  ) {
    final shiftCubit = context.read<ShiftCubit>();
    final loginCubit = context.read<LoginCubit>();
    final permissionsCubit = context.read<PermissionsCubit>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (diagContext) => MultiBlocProviderScope(
        providers: [
          BlocProvider.value(value: shiftCubit),
          BlocProvider.value(value: loginCubit),
          BlocProvider.value(value: permissionsCubit),
        ],
        child: CloseShiftDialog(
          onConfirm: (actualCash, notes) async {
            Navigator.pop(diagContext);
            await shiftCubit.closeShift(shift.id, actualCash, notes, loungeId);
            final closedShift = shiftCubit.state.lastClosedShift;
            if (context.mounted &&
                closedShift != null &&
                closedShift.id == shift.id) {
              showDialog(
                context: context,
                builder: (_) => ShiftHandoverSummaryDialog(shift: closedShift),
              );
            }
          },
        ),
      ),
    );
  }

  void _showAddExpenseDialog(
    BuildContext context,
    ShiftEntity shift,
    String loungeId,
  ) {
    final shiftCubit = context.read<ShiftCubit>();
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (diagContext) => BlocProvider.value(
        value: shiftCubit,
        child: AddExpenseDialog(shiftId: shift.id, loungeId: loungeId),
      ),
    );
  }
}
