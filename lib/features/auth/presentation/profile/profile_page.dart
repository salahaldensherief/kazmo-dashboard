import 'package:kazmo_dashboard/features/auth/presentation/user_role_label.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import '../../../../art_core/widgets/app_avatar.dart';
import '../login/login_cubit.dart';
import '../login/login_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final colors = AppColorTokens.of(context);
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.logoutConfirmation,
      message: AppStrings.logoutWarning,
      confirmText: AppStrings.logout,
      confirmColor: colors.danger,
    );
    if (confirmed == true && context.mounted) {
      context.read<LoginCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final localeCode = context.locale.languageCode;
    return BlocBuilder<LoginCubit, LoginState>(
      buildWhen: (previous, current) =>
          previous.user != current.user ||
          previous.isLoadingLocation != current.isLoadingLocation ||
          previous.locationErrorMessage != current.locationErrorMessage,
      builder: (context, loginState) {
        final user = loginState.user;
        final colors = AppColorTokens.of(context);
        final roleText = user == null ? null : userRoleLabel(user);
        final cityText =
            user?.getDisplayCityName(languageCode: localeCode) ??
            user?.displayCityName ??
            AppStrings.notSpecified;
        final locationError = loginState.locationErrorMessage;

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
                    key: ValueKey('profile_name_${user?.name}'),
                    label: AppStrings.fullNameLabel,
                    initialValue: user?.name,
                    readOnly: true,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    key: ValueKey('profile_email_${user?.email}'),
                    label: AppStrings.emailAddressLabel,
                    initialValue: user?.email,
                    readOnly: true,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    key: ValueKey('profile_role_${localeCode}_$roleText'),
                    label: AppStrings.roleLabel,
                    initialValue: roleText,
                    readOnly: true,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    key: ValueKey('profile_city_${localeCode}_$cityText'),
                    label: AppStrings.userCity,
                    initialValue: cityText,
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),
                  if (locationError != null && locationError.isNotEmpty) ...[
                    Text(
                      locationError,
                      style: TextStyle(color: colors.danger, fontSize: 13),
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
                    variant: AppButtonVariant.danger,
                    onPressed: () => _confirmLogout(context),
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
      radius: 52,
      imageUrl: url,
      backgroundColor: colors.surfaceSunken,
      fallback: AppText.heading(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        fontSize: 44,
        color: colors.accent,
      ),
    );
  }
}
