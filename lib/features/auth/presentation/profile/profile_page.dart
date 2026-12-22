import 'package:play_spot_dashboard/features/auth/presentation/user_role_label.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import '../../../../art_core/widgets/app_avatar.dart';
import '../login/login_cubit.dart';
import '../login/login_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, loginState) {
        final user = loginState.user;
        final colors = AppColorTokens.of(context);

        return DashboardLayout(
          title: AppStrings.myProfile,
          activeRoute: AppStrings.myProfile,
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 640),
              padding: EdgeInsets.all(
                MediaQuery.sizeOf(context).width < 600 ? 20 : 32,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadiusTokens.cardBorderRadius,
                border: Border.all(color: colors.border),
                boxShadow: colors.cardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildAvatar(context, user?.avatarUrl, user?.name ?? ''),
                  const SizedBox(height: 32),
                  AppTextField(
                    label: AppStrings.fullNameLabel,
                    initialValue: user?.name,
                    readOnly: true,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: AppStrings.emailAddressLabel,
                    initialValue: user?.email,
                    readOnly: true,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: AppStrings.roleLabel,
                    initialValue: user == null ? null : userRoleLabel(user),
                    readOnly: true,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: AppStrings.userCity,
                    initialValue:
                        user?.getDisplayCityName(
                          languageCode: context.locale.languageCode,
                        ) ??
                        user?.displayCityName ??
                        AppStrings.notSpecified,
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),
                  if (loginState.locationErrorMessage != null) ...[
                    Text(
                      loginState.locationErrorMessage!,
                      style: TextStyle(color: colors.danger, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],
                  AppButton(
                    text: AppStrings.updateMyLocation,
                    variant: AppButtonVariant.gradient,
                    isLoading: loginState.isLoadingLocation,
                    onPressed: () =>
                        context.read<LoginCubit>().updateUserLocation(),
                  ),
                  const SizedBox(height: 20),
                  Tooltip(
                    message: AppStrings.underConstruction,
                    child: AppButton(
                      text: AppStrings.changePassword,
                      variant: AppButtonVariant.outlined,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    text: AppStrings.logout,
                    variant: AppButtonVariant.primary,
                    onPressed: () => context.read<LoginCubit>().logout(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(BuildContext context, String? url, String name) {
    final colors = AppColorTokens.of(context);
    return AppAvatar(
      radius: 44,
      imageUrl: url,
      backgroundColor: colors.surfaceSunken,
      fallback: AppText.heading(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        fontSize: 40,
        color: colors.accent,
      ),
    );
  }
}
