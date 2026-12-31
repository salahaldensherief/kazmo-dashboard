import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';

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
    final sub = subtitle?.trim();
    final action = actionText?.trim();
    final onAction = onActionTextPressed;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          margin: const EdgeInsets.symmetric(
            vertical: AppSpacingTokens.s24,
            horizontal: AppSpacingTokens.s16,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacingTokens.s32,
            horizontal: AppSpacingTokens.s24,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceSubtle.withValues(alpha: 0.55),
            borderRadius: AppRadiusTokens.cardBorderRadius,
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.accentBorder),
                ),
                child: Icon(icon, color: colors.accentInk, size: 28),
              ),
              const SizedBox(height: AppSpacingTokens.s16),
              AppText.heading(title, fontSize: 17, textAlign: TextAlign.center),
              if (sub != null && sub.isNotEmpty) ...[
                const SizedBox(height: AppSpacingTokens.s8),
                AppText.body(
                  sub,
                  fontSize: 13.5,
                  color: colors.inkSecondary,
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null && action.isNotEmpty && onAction != null) ...[
                const SizedBox(height: AppSpacingTokens.s24),
                AppButton(
                  text: action,
                  icon: Icons.refresh_rounded,
                  variant: AppButtonVariant.outlined,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
