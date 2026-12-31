import 'package:flutter/material.dart';
import '../theme/app_color_tokens.dart';
import '../theme/app_radius_tokens.dart';
import '../theme/app_spacing_tokens.dart';
import '../theme/app_typography_tokens.dart';

class SectionContainer extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  const SectionContainer({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final sub = subtitle?.trim();

    return Container(
      padding: padding ?? const EdgeInsets.all(AppSpacingTokens.s24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: colors.accentInk,
                  borderRadius: AppRadiusTokens.pillBorderRadius,
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypographyTokens.title(
                        color: colors.ink,
                        isArabic: isArabic,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (sub != null && sub.isNotEmpty) ...[
                      const SizedBox(height: AppSpacingTokens.s4),
                      Text(
                        sub,
                        style: AppTypographyTokens.caption(
                          color: colors.ink2,
                          isArabic: isArabic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacingTokens.s12),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s24),
          ...children,
        ],
      ),
    );
  }
}
