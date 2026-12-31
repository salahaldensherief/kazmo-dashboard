import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../art_core/app_strings.dart';
import '../../../art_core/theme/app_color_tokens.dart';
import '../../../art_core/theme/app_radius_tokens.dart';
import '../../../art_core/theme/app_spacing_tokens.dart';
import '../../../art_core/theme/app_typography_tokens.dart';
import '../../../art_core/theme/theme_mode_controller.dart';
import '../../../art_core/widgets/app_button.dart';
import '../../../art_core/widgets/app_dialog.dart';
import '../../../art_core/widgets/app_text_field.dart';
import '../../../art_core/widgets/logo/logo_widget.dart';
import '../../../core/router/router_keys.dart';
import '../../../core/utils/app_validator.dart';
import 'join_request_cubit.dart';
import 'join_request_op_status.dart';
import 'join_request_state.dart';

class PublicJoinRequestScreen extends StatefulWidget {
  const PublicJoinRequestScreen({super.key});

  @override
  State<PublicJoinRequestScreen> createState() =>
      _PublicJoinRequestScreenState();
}

class _PublicJoinRequestScreenState extends State<PublicJoinRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ownerNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _loungeNameCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool get _hasUnsavedInput =>
      _ownerNameCtrl.text.trim().isNotEmpty ||
      _emailCtrl.text.trim().isNotEmpty ||
      _phoneCtrl.text.trim().isNotEmpty ||
      _loungeNameCtrl.text.trim().isNotEmpty ||
      _cityCtrl.text.trim().isNotEmpty ||
      _addressCtrl.text.trim().isNotEmpty ||
      _notesCtrl.text.trim().isNotEmpty;

  @override
  void dispose() {
    _ownerNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _loungeNameCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    context.read<JoinRequestCubit>().submit(
      ownerName: _ownerNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      loungeName: _loungeNameCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
    );
  }

  Future<void> _handleBackToLogin() async {
    final isSuccess =
        context.read<JoinRequestCubit>().state.submitStatus ==
        JoinRequestOpStatus.success;
    if (!isSuccess && _hasUnsavedInput) {
      final confirmed = await AppDialog.confirm(
        context: context,
        title: 'join_request_discard_title'.tr(),
        message: 'join_request_discard_body'.tr(),
        confirmText: 'join_request_discard_confirm'.tr(),
      );
      if (confirmed != true || !mounted) return;
    }
    if (mounted) context.go(RouterKeys.login);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = context.locale.languageCode == 'ar';
    final isPhone = MediaQuery.sizeOf(context).width < 600;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBackToLogin();
      },
      child: BlocListener<JoinRequestCubit, JoinRequestState>(
        listenWhen: (prev, curr) => prev.submitStatus != curr.submitStatus,
        listener: (context, state) {
          if (state.submitStatus == JoinRequestOpStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  (state.errorKey ?? 'join_request_submit_error').tr(),
                ),
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: colors.canvas,
          body: SafeArea(
            child: Stack(
              children: [
                PositionedDirectional(
                  top: AppSpacingTokens.s16,
                  end: AppSpacingTokens.s16,
                  child: AnimatedBuilder(
                    animation: ThemeModeController.instance,
                    builder: (context, _) {
                      final mode = ThemeModeController.instance.mode;
                      return IconButton(
                        constraints: const BoxConstraints(
                          minWidth: AppSpacingTokens.s48,
                          minHeight: AppSpacingTokens.s48,
                        ),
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
                  ),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      isPhone ? AppSpacingTokens.s16 : AppSpacingTokens.s24,
                      AppSpacingTokens.s48 + AppSpacingTokens.s16,
                      isPhone ? AppSpacingTokens.s16 : AppSpacingTokens.s24,
                      AppSpacingTokens.s32,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        LogoWidget(
                          fontSize: 34,
                          color: colors.ink,
                          showMark: true,
                        ),
                        const SizedBox(height: AppSpacingTokens.s24),
                        BlocBuilder<JoinRequestCubit, JoinRequestState>(
                          buildWhen: (prev, curr) =>
                              prev.submitStatus != curr.submitStatus,
                          builder: (context, state) {
                            if (state.submitStatus ==
                                JoinRequestOpStatus.success) {
                              return _buildSuccessCard(colors, isArabic);
                            }
                            return _buildFormCard(
                              colors,
                              state,
                              isArabic: isArabic,
                              isPhone: isPhone,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessCard(AppColorTokens colors, bool isArabic) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      padding: const EdgeInsets.all(AppSpacingTokens.s32),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.mark_email_read_outlined,
            size: AppSpacingTokens.s48,
            color: colors.accent,
          ),
          const SizedBox(height: AppSpacingTokens.s16),
          Text(
            'join_request_submitted_title'.tr(),
            textAlign: TextAlign.center,
            style: AppTypographyTokens.heading(
              color: colors.ink,
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: AppSpacingTokens.s12),
          Text(
            'join_request_submitted_body'.tr(),
            textAlign: TextAlign.center,
            style: AppTypographyTokens.body(
              color: colors.inkSecondary,
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: AppSpacingTokens.s24),
          AppButton(
            text: 'join_request_back_to_login'.tr(),
            variant: AppButtonVariant.primary,
            width: double.infinity,
            onPressed: () => context.go(RouterKeys.login),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(
    AppColorTokens colors,
    JoinRequestState state, {
    required bool isArabic,
    required bool isPhone,
  }) {
    final isSubmitting = state.submitStatus == JoinRequestOpStatus.loading;
    return Container(
      constraints: const BoxConstraints(maxWidth: 540),
      padding: EdgeInsets.all(
        isPhone ? AppSpacingTokens.s16 : AppSpacingTokens.s24,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'join_request_title'.tr(),
              textAlign: TextAlign.center,
              style: AppTypographyTokens.heading(
                color: colors.ink,
                isArabic: isArabic,
              ),
            ),
            const SizedBox(height: AppSpacingTokens.s8),
            Text(
              'join_request_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: AppTypographyTokens.body(
                color: colors.inkSecondary,
                isArabic: isArabic,
              ),
            ),
            const SizedBox(height: AppSpacingTokens.s24),
            AppTextField(
              label: 'join_request_owner_name'.tr(),
              hintText: 'join_request_owner_name_hint'.tr(),
              controller: _ownerNameCtrl,
              prefixIcon: Icons.person_outline,
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'join_request_required_field'.tr()
                  : null,
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              label: 'join_request_email'.tr(),
              hintText: 'join_request_email_hint'.tr(),
              controller: _emailCtrl,
              prefixIcon: Icons.email_outlined,
              validator: AppValidator.validateEmail,
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              label: 'join_request_phone'.tr(),
              hintText: 'join_request_phone_hint'.tr(),
              controller: _phoneCtrl,
              prefixIcon: Icons.phone_outlined,
              validator: (v) => (v == null || v.trim().length < 6)
                  ? 'join_request_required_field'.tr()
                  : null,
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              label: 'join_request_lounge_name'.tr(),
              hintText: 'join_request_lounge_name_hint'.tr(),
              controller: _loungeNameCtrl,
              prefixIcon: Icons.storefront_outlined,
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'join_request_required_field'.tr()
                  : null,
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              label: 'join_request_city'.tr(),
              hintText: 'join_request_city_hint'.tr(),
              controller: _cityCtrl,
              prefixIcon: Icons.location_city_outlined,
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'join_request_required_field'.tr()
                  : null,
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              label: 'join_request_address'.tr(),
              hintText: 'join_request_address_hint'.tr(),
              controller: _addressCtrl,
              prefixIcon: Icons.place_outlined,
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              label: 'join_request_notes'.tr(),
              hintText: 'join_request_notes_hint'.tr(),
              controller: _notesCtrl,
              prefixIcon: Icons.notes_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacingTokens.s24),
            AppButton(
              text: 'join_request_submit'.tr(),
              variant: AppButtonVariant.primary,
              width: double.infinity,
              isLoading: isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacingTokens.s12),
            AppButton(
              text: 'join_request_back_to_login'.tr(),
              variant: AppButtonVariant.text,
              width: double.infinity,
              onPressed: isSubmitting ? null : _handleBackToLogin,
            ),
          ],
        ),
      ),
    );
  }
}
