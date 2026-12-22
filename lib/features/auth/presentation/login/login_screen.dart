import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/theme_mode_controller.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/logo/logo_widget.dart';
import 'package:play_spot_dashboard/core/utils/app_validator.dart';
import 'login_cubit.dart';
import 'login_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == LoginStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage ?? AppStrings.error)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColorTokens.of(context).canvas,
        body: Stack(
          children: [
            PositionedDirectional(top: 16, end: 16, child: _buildThemeToggle()),
            Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 72, 20, 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildLogo(),
                      const SizedBox(height: 24),
                      _buildLoginCard(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeToggle() {
    return AnimatedBuilder(
      animation: ThemeModeController.instance,
      builder: (context, _) {
        final mode = ThemeModeController.instance.mode;
        return IconButton(
          tooltip: switch (mode) {
            ThemeMode.system => AppStrings.systemTheme,
            ThemeMode.light => AppStrings.lightTheme,
            ThemeMode.dark => AppStrings.darkTheme,
          },
          onPressed: () => ThemeModeController.instance.cycle(),
          icon: Icon(switch (mode) {
            ThemeMode.system => Icons.brightness_auto,
            ThemeMode.light => Icons.light_mode,
            ThemeMode.dark => Icons.dark_mode,
          }),
        );
      },
    );
  }

  Widget _buildLogo() =>
      LogoWidget(fontSize: 36, color: AppColorTokens.of(context).ink);

  Widget _buildLoginCard() {
    final colors = AppColorTokens.of(context);
    return Container(
      constraints: const BoxConstraints(maxWidth: 440),
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 20 : 32),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                AppStrings.welcomeBack,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colors.ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                AppStrings.signInAccount,
                style: TextStyle(fontSize: 14, color: colors.inkSecondary),
              ),
            ),
            const SizedBox(height: 32),
            AppTextField(
              label: AppStrings.email,
              hintText: AppStrings.emailHint,
              controller: _emailController,
              prefixIcon: Icons.email_outlined,
              validator: AppValidator.validateEmail,
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: AppStrings.password,
              hintText: AppStrings.passwordHint,
              controller: _passwordController,
              isPassword: true,
              prefixIcon: Icons.lock_outline,
              validator: AppValidator.validatePassword,
            ),
            const SizedBox(height: 32),
            _buildLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return BlocSelector<LoginCubit, LoginState, bool>(
      selector: (state) => state.status == LoginStatus.loading,
      builder: (context, isLoading) {
        return AppButton(
          text: AppStrings.signIn,
          variant: AppButtonVariant.primary,
          width: double.infinity,
          isLoading: isLoading,
          onPressed: () {
            if (_formKey.currentState?.validate() == true) {
              context.read<LoginCubit>().login(
                _emailController.text.trim(),
                _passwordController.text.trim(),
                context: context,
              );
            }
          },
        );
      },
    );
  }
}
