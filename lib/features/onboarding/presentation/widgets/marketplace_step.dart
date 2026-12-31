import 'package:kazmo_dashboard/art_core/di/provider_scope.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/widgets/extra_dialog.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';

import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';

class MarketplaceStep extends StatelessWidget {
  final String loungeId;

  const MarketplaceStep({super.key, required this.loungeId});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.marketplace,
          style: AppTypographyTokens.heading(
            color: tokens.ink,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s8),
        Text(
          AppStrings.marketplaceSubtitle,
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        BlocBuilder<OnboardingCubit, OnboardingState>(
          buildWhen: (previous, current) => previous.extras != current.extras,
          builder: (context, state) {
            if (state.extras.isEmpty) {
              return _buildEmptyState(context);
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.extras.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacingTokens.s12),
              itemBuilder: (context, index) =>
                  _buildExtraItem(context, state.extras[index]),
            );
          },
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        AppButton(
          text: AppStrings.addExtraItem,
          variant: AppButtonVariant.outlined,
          icon: Icons.add_rounded,
          onPressed: () => _showAddExtraDialog(context),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s32),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.restaurant_menu_rounded, color: tokens.ink2, size: 40),
            const SizedBox(height: AppSpacingTokens.s12),
            Text(
              AppStrings.noItemsAdded,
              textAlign: TextAlign.center,
              style: AppTypographyTokens.body(
                color: tokens.ink2,
                isArabic: isArabic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExtraItem(BuildContext context, dynamic extra) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tokens.accentSoft,
              borderRadius: AppRadiusTokens.controlBorderRadius,
              border: Border.all(color: tokens.accentBorder),
            ),
            child: Icon(
              Icons.fastfood_outlined,
              color: tokens.accentInk,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  extra.name,
                  style: AppTypographyTokens.title(
                    color: tokens.ink,
                    isArabic: isArabic,
                  ),
                ),
                const SizedBox(height: AppSpacingTokens.s4),
                Text(
                  '${extra.category} • ${extra.price} ${AppStrings.priceEgp}',
                  style: AppTypographyTokens.caption(
                    color: tokens.ink2,
                    isArabic: isArabic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddExtraDialog(BuildContext context) {
    final onboardingCubit = context.read<OnboardingCubit>();
    final loginCubit = context.read<LoginCubit>();
    final permissionsCubit = context.read<PermissionsCubit>();
    showDialog(
      context: context,
      builder: (_) => MultiBlocProviderScope(
        providers: [
          BlocProvider<LoginCubit>.value(value: loginCubit),
          BlocProvider<PermissionsCubit>.value(value: permissionsCubit),
        ],
        child: ExtraDialog(
          loungeId: loungeId,
          onSave: (newExtra) => onboardingCubit.addNewExtra(newExtra),
        ),
      ),
    );
  }
}
