import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/theme/app_spacing_tokens.dart';
import '../../../../art_core/theme/app_typography_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_dialog.dart';
import '../../../../art_core/widgets/app_text_field.dart';
import '../../domain/entities/lounge_join_request.dart';

class JoinRequestReviewDialogs {
  const JoinRequestReviewDialogs._();

  static Future<({String password, String dashboardUrl})?> showApprove({
    required BuildContext context,
    required LoungeJoinRequest request,
  }) async {
    final formKey = GlobalKey<FormState>();
    final passwordCtrl = TextEditingController();
    final urlCtrl = TextEditingController(
      text: Uri.base.origin.startsWith('http')
          ? '${Uri.base.origin}/login'
          : 'join_request_dashboard_url_hint'.tr(),
    );

    final result = await showDialog<({String password, String dashboardUrl})>(
      context: context,
      builder: (dialogCtx) {
        final colors = AppColorTokens.of(dialogCtx);
        final isArabic = dialogCtx.locale.languageCode == 'ar';
        return AppDialog(
          title: 'join_request_approve_dialog_title'.tr(),
          icon: Icons.check_circle_outline,
          width: 460,
          actions: [
            AppButton(
              text: 'cancel'.tr(),
              variant: AppButtonVariant.outlined,
              onPressed: () => Navigator.of(dialogCtx).pop(),
            ),
            const SizedBox(width: AppSpacingTokens.s8),
            AppButton(
              text: 'join_request_confirm_approve'.tr(),
              variant: AppButtonVariant.primary,
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                Navigator.of(dialogCtx).pop((
                  password: passwordCtrl.text.trim(),
                  dashboardUrl: urlCtrl.text.trim(),
                ));
              },
            ),
          ],
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${request.loungeName} — ${request.email}',
                  style: AppTypographyTokens.bodyStrong(
                    color: colors.inkSecondary,
                    isArabic: isArabic,
                  ),
                ),
                const SizedBox(height: AppSpacingTokens.s16),
                AppTextField(
                  label: 'join_request_default_password'.tr(),
                  hintText: 'join_request_default_password_hint'.tr(),
                  controller: passwordCtrl,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'join_request_password_min_error'.tr()
                      : null,
                ),
                const SizedBox(height: AppSpacingTokens.s12),
                AppTextField(
                  label: 'join_request_dashboard_url'.tr(),
                  hintText: 'join_request_dashboard_url_hint'.tr(),
                  controller: urlCtrl,
                  prefixIcon: Icons.link_outlined,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'join_request_required_field'.tr()
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );

    passwordCtrl.dispose();
    urlCtrl.dispose();
    return result;
  }

  static Future<String?> showReject({
    required BuildContext context,
    required LoungeJoinRequest request,
  }) async {
    final formKey = GlobalKey<FormState>();
    final reasonCtrl = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogCtx) {
        final colors = AppColorTokens.of(dialogCtx);
        final isArabic = dialogCtx.locale.languageCode == 'ar';
        return AppDialog(
          title: 'join_request_reject_dialog_title'.tr(),
          icon: Icons.cancel_outlined,
          width: 460,
          actions: [
            AppButton(
              text: 'cancel'.tr(),
              variant: AppButtonVariant.outlined,
              onPressed: () => Navigator.of(dialogCtx).pop(),
            ),
            const SizedBox(width: AppSpacingTokens.s8),
            AppButton(
              text: 'join_request_confirm_reject'.tr(),
              variant: AppButtonVariant.danger,
              onPressed: () {
                if (formKey.currentState?.validate() != true) return;
                Navigator.of(dialogCtx).pop(reasonCtrl.text.trim());
              },
            ),
          ],
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${request.loungeName} — ${request.email}',
                  style: AppTypographyTokens.bodyStrong(
                    color: colors.inkSecondary,
                    isArabic: isArabic,
                  ),
                ),
                const SizedBox(height: AppSpacingTokens.s16),
                AppTextField(
                  label: 'join_request_rejection_reason'.tr(),
                  hintText: 'join_request_rejection_reason_hint'.tr(),
                  controller: reasonCtrl,
                  maxLines: 3,
                  prefixIcon: Icons.feedback_outlined,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'join_request_reason_min_error'.tr()
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );

    reasonCtrl.dispose();
    return result;
  }
}
