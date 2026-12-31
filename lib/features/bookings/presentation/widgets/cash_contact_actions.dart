import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';

class CashContactActions extends StatelessWidget {
  const CashContactActions({
    super.key,
    required this.phone,
    required this.warning,
  });
  final String? phone;
  final bool warning;

  static String? internationalPhone(String? input) {
    final digits = input?.replaceAll(RegExp(r'[\s()-]'), '') ?? '';
    if (RegExp(r'^01[0125]\d{8}$').hasMatch(digits)) return '2$digits';
    final number = digits.replaceFirst(RegExp(r'^(\+|00)'), '');
    return RegExp(r'^[1-9]\d{8,14}$').hasMatch(number) ? number : null;
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on Exception {
      // The browser or platform can reject external links.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText.body(AppStrings.cashContactError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final number = internationalPhone(phone);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (warning)
          Chip(
            avatar: const Icon(Icons.warning_amber),
            label: AppText.body(AppStrings.cashWarning),
          ),
        if (number != null) ...[
          AppButton(
            text: AppStrings.cashCall,
            icon: Icons.call_outlined,
            variant: AppButtonVariant.text,
            onPressed: () =>
                _open(context, Uri(scheme: 'tel', path: '+$number')),
          ),
          AppButton(
            text: AppStrings.cashWhatsapp,
            icon: Icons.chat_outlined,
            variant: AppButtonVariant.text,
            onPressed: () => _open(context, Uri.https('wa.me', '/$number')),
          ),
        ],
      ],
    );
  }
}
