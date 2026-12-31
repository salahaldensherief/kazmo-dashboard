import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';

/// Token-driven Customer Visit Badge Component:
/// - Visit 1: New Customer (success emerald)
/// - Visit 10+: VIP Loyal Customer (warning/purple highlight)
/// - Visit 2-9: Returning Customer (accent tint)
class CustomerVisitBadge extends StatelessWidget {
  final int? visitNumber;
  final double? fontSize;

  const CustomerVisitBadge({
    super.key,
    required this.visitNumber,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final count = visitNumber;
    if (count == null || count <= 0) {
      return const SizedBox.shrink();
    }

    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final effectiveSize = fontSize ?? 11.5;
    final isNewCustomer = count == 1;
    final isVipCustomer = count >= 10;

    final Color fgColor;
    final Color bgColor;
    final Color borderColor;
    final IconData icon;
    final String label;

    if (isNewCustomer) {
      fgColor = tokens.success;
      bgColor = tokens.successSoft;
      borderColor = tokens.success.withValues(alpha: 0.35);
      icon = Icons.auto_awesome_rounded;
      label = AppStrings.newCustomer;
    } else if (isVipCustomer) {
      fgColor = tokens.warning;
      bgColor = tokens.warningSoft;
      borderColor = tokens.warning.withValues(alpha: 0.45);
      icon = Icons.workspace_premium_rounded;
      label = AppStrings.visitVipCount(count);
    } else {
      fgColor = tokens.accentInk;
      bgColor = tokens.accentSoft;
      borderColor = tokens.accentBorder;
      icon = Icons.history_rounded;
      label = AppStrings.visitNumberCount(count);
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacingTokens.s8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: effectiveSize + 2, color: fgColor),
          const SizedBox(width: AppSpacingTokens.s4),
          Text(
            label,
            style: AppTypographyTokens.overline(
              color: fgColor,
              isArabic: isArabic,
            ).copyWith(fontSize: effectiveSize, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
