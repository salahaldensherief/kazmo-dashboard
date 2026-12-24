import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/theme/app_radius_tokens.dart';
import '../../../../art_core/theme/app_spacing_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_dialog.dart';
import '../../domain/entities/lounge_join_request.dart';

class JoinRequestWhatsappDialog {
  const JoinRequestWhatsappDialog._();

  /// Normalizes local Egyptian (e.g. `010...`) or international numbers to
  /// digits only suitable for `https://wa.me/<digits>`.
  static String normalizePhoneForWhatsapp(String rawPhone) {
    var digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    }
    if (digits.length == 11 && digits.startsWith('01')) {
      return '2$digits';
    }
    if (digits.length == 10 && digits.startsWith('1')) {
      return '20$digits';
    }
    return digits;
  }

  static Uri buildWhatsappUri({
    required String phone,
    required String message,
  }) {
    final normalized = normalizePhoneForWhatsapp(phone);
    return Uri.https('wa.me', '/$normalized', {'text': message});
  }

  static String buildApproveMessage({
    required LoungeJoinRequest request,
    required String dashboardUrl,
    required String tempPassword,
  }) => 'join_request_whatsapp_approve_msg'.tr(
    namedArgs: {
      'ownerName': request.ownerName,
      'loungeName': request.loungeName,
      'url': dashboardUrl,
      'email': request.email,
      'password': tempPassword,
    },
  );

  static String buildRejectMessage({
    required LoungeJoinRequest request,
    required String reason,
  }) => 'join_request_whatsapp_reject_msg'.tr(
    namedArgs: {
      'ownerName': request.ownerName,
      'loungeName': request.loungeName,
      'reason': reason,
    },
  );

  static Future<void> openDirectChat(
    BuildContext context, {
    required String phone,
    String message = '',
  }) async {
    final uri = buildWhatsappUri(phone: phone, message: message);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('join_request_whatsapp_launch_error'.tr()),
          backgroundColor: AppColorTokens.of(context).danger,
        ),
      );
    }
  }

  static Future<void> show({
    required BuildContext context,
    required LoungeJoinRequest request,
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final colors = AppColorTokens.of(dialogCtx);
        return AppDialog(
          title: 'join_request_whatsapp_dialog_title'.tr(),
          icon: Icons.chat_outlined,
          width: 480,
          actions: [
            AppButton(
              text: 'join_request_copy_message_btn'.tr(),
              variant: AppButtonVariant.outlined,
              icon: Icons.copy_rounded,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: message));
                if (dialogCtx.mounted) {
                  ScaffoldMessenger.of(dialogCtx).showSnackBar(
                    SnackBar(
                      content: Text('join_request_message_copied'.tr()),
                      backgroundColor: colors.success,
                    ),
                  );
                }
              },
            ),
            const SizedBox(width: AppSpacingTokens.s8),
            AppButton(
              text: 'join_request_whatsapp_open_btn'.tr(),
              variant: AppButtonVariant.primary,
              icon: Icons.send_rounded,
              onPressed: () =>
                  openDirectChat(dialogCtx, phone: request.phone, message: message),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${request.ownerName} • ${request.phone}',
                style: TextStyle(
                  color: colors.inkSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadiusTokens.control),
                  border: Border.all(color: colors.border),
                ),
                child: SelectableText(
                  message,
                  style: TextStyle(
                    color: colors.ink,
                    fontSize: 13,
                    height: 1.55,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
