import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/assets_manager.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';

class KycPendingPage extends StatelessWidget {
  const KycPendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    return Scaffold(
      backgroundColor: tokens.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Container(
                padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s32),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: AppRadiusTokens.dialogBorderRadius,
                  border: Border.all(color: tokens.border),
                ),
                child: BlocBuilder<LoginCubit, LoginState>(
                  buildWhen: (previous, current) =>
                      previous.status != current.status ||
                      previous.userLounge != current.userLounge ||
                      previous.user != current.user,
                  builder: (context, state) => _card(context, state),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, LoginState state) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final status = _status(state);
    final busy =
        state.status == LoginStatus.checking ||
        state.status == LoginStatus.loading;
    final loungeName = state.userLounge?.name ?? '';

    final (icon, tone, accentColor) = switch (status) {
      'pending' => (
        Icons.hourglass_top_rounded,
        KazmoTone.warning,
        tokens.warning,
      ),
      'rejected' => (Icons.cancel_outlined, KazmoTone.danger, tokens.danger),
      _ => (Icons.info_outline_rounded, KazmoTone.muted, tokens.ink2),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          child: Image.asset(
            AssetsManager.logo,
            width: 52,
            height: 52,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              Icons.sports_esports_rounded,
              size: 40,
              color: tokens.accentInk,
            ),
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: tokens.isDark ? 0.14 : 0.10),
            shape: BoxShape.circle,
            border: Border.all(color: accentColor.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, size: 32, color: accentColor),
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        KazmoTag(
          label: 'kyc_pending.$status.title'.tr(),
          tone: tone,
          showDot: true,
        ),
        if (loungeName.isNotEmpty) ...[
          const SizedBox(height: AppSpacingTokens.s12),
          Text(
            loungeName,
            textAlign: TextAlign.center,
            style: AppTypographyTokens.heading(
              color: tokens.ink,
              isArabic: isArabic,
            ),
          ),
        ],
        const SizedBox(height: AppSpacingTokens.s12),
        Text(
          'kyc_pending.$status.description'.tr(),
          textAlign: TextAlign.center,
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        Divider(color: tokens.border, height: 1),
        const SizedBox(height: AppSpacingTokens.s24),
        Wrap(
          spacing: AppSpacingTokens.s12,
          runSpacing: AppSpacingTokens.s12,
          alignment: WrapAlignment.center,
          children: [
            AppButton(
              text: 'kyc_pending.refresh'.tr(),
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.primary,
              isLoading: busy,
              onPressed: busy
                  ? null
                  : () => context.read<LoginCubit>().checkInitialAuth(),
            ),
            AppButton(
              text: AppStrings.logout,
              icon: Icons.logout_rounded,
              variant: AppButtonVariant.outlined,
              onPressed: () => context.read<LoginCubit>().logout(),
            ),
          ],
        ),
      ],
    );
  }

  String _status(LoginState state) {
    final user = state.user;
    if (user != null &&
        !user.isOwner &&
        user.isStaff &&
        user.loungeId == null) {
      return 'unassigned';
    }
    final lounge = state.userLounge;
    if (lounge == null) return 'unavailable';
    if (lounge.status == 'pending') return 'pending';
    if (lounge.status == 'rejected') return 'rejected';
    return 'disabled';
  }
}
