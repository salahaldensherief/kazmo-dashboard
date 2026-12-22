import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';

class AppEmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionText;
  final VoidCallback? onActionTextPressed;

  const AppEmptyStateWidget({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    this.subtitle,
    this.actionText,
    this.onActionTextPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: 24,
          horizontal: 16,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.accentSoft,
                shape: BoxShape.circle,
                border: Border.all(color: colors.border),
              ),
              child: Icon(icon, color: colors.accent, size: 32),
            ),
            const SizedBox(height: 16),
            AppText.heading(title, fontSize: 18, textAlign: TextAlign.center),
            if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              AppText.body(
                subtitle!,
                fontSize: 13,
                color: colors.inkSecondary,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionText != null && onActionTextPressed != null) ...[
              const SizedBox(height: 20),
              AppButton(
                text: actionText!,
                icon: Icons.refresh,
                variant: AppButtonVariant.outlined,
                onPressed: onActionTextPressed,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
