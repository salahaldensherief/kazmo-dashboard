import 'package:flutter/material.dart';
import '../theme/app_color_tokens.dart';
import '../theme/app_spacing_tokens.dart';
import '../theme/app_typography_tokens.dart';

class AppAdaptivePageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? primaryAction;
  final Widget? secondaryAction;

  const AppAdaptivePageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.primaryAction,
    this.secondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final ar = Directionality.of(context) == TextDirection.rtl;
    final detail = subtitle?.trim();
    final heading = DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: colors.accent, width: AppSpacingTokens.s4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacingTokens.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: AppTypographyTokens.heading(
                  color: colors.ink,
                  isArabic: ar,
                ),
              ),
            ),
            if (detail != null && detail.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: AppSpacingTokens.s4,
                ),
                child: Text(
                  detail,
                  style: AppTypographyTokens.body(
                    color: colors.ink2,
                    isArabic: ar,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (primaryAction == null && secondaryAction == null) return heading;
    final actions = Wrap(
      spacing: AppSpacingTokens.s8,
      runSpacing: AppSpacingTokens.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [?secondaryAction, ?primaryAction],
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth ||
            box.maxWidth < 760 ||
            MediaQuery.textScalerOf(context).scale(16) > 20) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacingTokens.s12,
            children: [heading, actions],
          );
        }
        return Row(
          spacing: AppSpacingTokens.s16,
          children: [
            Expanded(child: heading),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: actions,
              ),
            ),
          ],
        );
      },
    );
  }
}
