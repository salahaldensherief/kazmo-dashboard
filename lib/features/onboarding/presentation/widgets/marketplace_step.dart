import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import '../../../lounges/presentation/widgets/extra_dialog.dart';
import '../../../permissions/presentation/cubit/permissions_cubit.dart';
import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';

class MarketplaceStep extends StatelessWidget {
  final String loungeId;

  const MarketplaceStep({super.key, required this.loungeId});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.subHeading(AppStrings.marketplace, fontSize: 18),
        SizedBox(height: 8.h),
        AppText.body(AppStrings.marketplaceSubtitle),
        SizedBox(height: 24.h),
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
              separatorBuilder: (_, _) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final extra = state.extras[index];
                return _buildExtraItem(context, extra);
              },
            );
          },
        ),
        SizedBox(height: 24.h),
        AppButton(
          text: AppStrings.addExtraItem,
          variant: AppButtonVariant.outlined,
          icon: Icons.add,
          onPressed: () => _showAddExtraDialog(context),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(32.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColorTokens.of(context).border,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.restaurant_menu,
              color: AppColorTokens.of(context).ink2,
              size: 48.r,
            ),
            SizedBox(height: 16.h),
            AppText.body(AppStrings.noItemsAdded, fontSize: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildExtraItem(BuildContext context, dynamic extra) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorTokens.of(context).border),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.h,
            decoration: BoxDecoration(
              color: AppColorTokens.of(context).accentInk.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(Icons.fastfood, color: AppColorTokens.of(context).accentInk),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.subHeading(extra.name),
                AppText.body(
                  '${extra.category} • ${extra.price} ${AppStrings.priceEgp}',
                  fontSize: 12,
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
      builder: (diagContext) => MultiBlocProvider(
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
