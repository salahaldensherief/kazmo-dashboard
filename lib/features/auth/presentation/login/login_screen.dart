import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/core/utils/app_validator.dart';
import 'login_cubit.dart';
import 'login_state.dart';
import 'widgets/login_brand_mark.dart';
import 'widgets/login_brand_pane.dart';
import 'widgets/login_toolbar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const double _splitBreakpoint = 960;
  static const double _compactBrandBreakpoint = 1200;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (_formKey.currentState?.validate() == true) {
      context.read<LoginCubit>().login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);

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
        backgroundColor: colors.canvas,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= _splitBreakpoint;
              if (!isWide) {
                return _buildFormPane(
                  context,
                  isWide: false,
                  isMobile: constraints.maxWidth < 600,
                );
              }
              final compactBrand =
                  constraints.maxWidth < _compactBrandBreakpoint;
              return Row(
                children: [
                  Expanded(
                    flex: compactBrand ? 10 : 11,
                    child: RepaintBoundary(
                      child: LoginBrandPane(compact: compactBrand),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: _buildFormPane(
                      context,
                      isWide: true,
                      isMobile: false,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFormPane(
    BuildContext context, {
    required bool isWide,
    required bool isMobile,
  }) {
    final colors = AppColorTokens.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: AlignmentDirectional.topEnd.resolve(
            Directionality.of(context),
          ),
          radius: 1.1,
          colors: [
            colors.accent.withValues(alpha: colors.isDark ? 0.08 : 0.045),
            colors.canvas,
          ],
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: isMobile ? 12 : 20,
            end: isMobile ? 16 : 24,
            child: const LoginToolbar(),
          ),
          Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsetsDirectional.fromSTEB(
                isMobile ? 18 : 40,
                isMobile ? 76 : 80,
                isMobile ? 18 : 40,
                32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isWide) ...[
                    LoginBrandMark(subtitle: 'login_mobile_subtitle'.tr()),
                    const SizedBox(height: 24),
                  ],
                  _buildLoginCard(context, isMobile: isMobile),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard(BuildContext context, {required bool isMobile}) {
    final colors = AppColorTokens.of(context);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: EdgeInsets.all(isMobile ? 22 : 32),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card + 4),
        border: Border.all(color: colors.border),
        boxShadow: colors.isDark
            ? null
            : [
                BoxShadow(
                  color: colors.ink.withValues(alpha: 0.05),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'login_card_title'.tr(),
              style: TextStyle(
                fontSize: isMobile ? 21 : 23,
                fontWeight: FontWeight.w700,
                color: colors.ink,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'login_card_subtitle'.tr(),
              style: TextStyle(
                fontSize: 13.5,
                color: colors.inkSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: AppStrings.email,
              hintText: AppStrings.emailHint,
              controller: _emailController,
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidator.validateEmail,
            ),
            const SizedBox(height: 18),
            AppTextField(
              label: AppStrings.password,
              hintText: AppStrings.passwordHint,
              controller: _passwordController,
              isPassword: true,
              prefixIcon: Icons.lock_outline_rounded,
              validator: AppValidator.validatePassword,
            ),
            const SizedBox(height: 24),
            _buildLoginButton(),
            const SizedBox(height: 16),
            _buildSecurityNote(colors),
            const SizedBox(height: 18),
            Divider(height: 1, color: colors.border),
            const SizedBox(height: 12),
            AppButton(
              text: 'join_kazmo_cta'.tr(),
              variant: AppButtonVariant.text,
              width: double.infinity,
              icon: Icons.storefront_outlined,
              onPressed: () => context.go(RouterKeys.join),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityNote(AppColorTokens colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadiusTokens.control),
        border: Border.all(color: colors.accentBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 16,
            color: colors.accentInk,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'login_security_note'.tr(),
              style: TextStyle(
                color: colors.inkSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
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
          onPressed: _submitLogin,
        );
      },
    );
  }
}
