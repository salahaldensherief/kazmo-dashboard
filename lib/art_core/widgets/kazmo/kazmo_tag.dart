import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

enum KazmoTone { accent, success, warning, danger, muted, neutral }

/// Semantic status tag pairing text, color, border, and optional icon or dot.
class KazmoTag extends StatelessWidget {
  const KazmoTag({
    super.key,
    required this.label,
    this.tone = KazmoTone.neutral,
    this.icon,
    this.showDot = false,
  });

  final String label;
  final KazmoTone tone;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final palette = _resolvePalette(tokens, tone);

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s8,
        vertical: AppSpacingTokens.s4,
      ),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: palette.foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacingTokens.s4),
          ],
          if (icon != null) ...[
            Icon(icon, size: 13, color: palette.foreground),
            const SizedBox(width: AppSpacingTokens.s4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: AppTypographyTokens.chip(
                color: palette.foreground,
                isArabic: isArabic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _TagPalette _resolvePalette(AppColorTokens tokens, KazmoTone tone) {
    return switch (tone) {
      KazmoTone.accent => _TagPalette(
        foreground: tokens.accentInk,
        background: tokens.accentSoft,
        border: tokens.accentBorder,
      ),
      KazmoTone.success => _TagPalette(
        foreground: tokens.success,
        background: tokens.successSoft,
        border: tokens.success.withValues(alpha: tokens.isDark ? 0.35 : 0.25),
      ),
      KazmoTone.warning => _TagPalette(
        foreground: tokens.warning,
        background: tokens.warningSoft,
        border: tokens.warning.withValues(alpha: tokens.isDark ? 0.35 : 0.28),
      ),
      KazmoTone.danger => _TagPalette(
        foreground: tokens.danger,
        background: tokens.dangerSoft,
        border: tokens.danger.withValues(alpha: tokens.isDark ? 0.35 : 0.28),
      ),
      KazmoTone.muted => _TagPalette(
        foreground: tokens.inkMuted,
        background: tokens.surfaceSubtle,
        border: tokens.border,
      ),
      KazmoTone.neutral => _TagPalette(
        foreground: tokens.ink2,
        background: tokens.surfaceSubtle,
        border: tokens.border,
      ),
    };
  }
}

class _TagPalette {
  const _TagPalette({
    required this.foreground,
    required this.background,
    required this.border,
  });

  final Color foreground;
  final Color background;
  final Color border;
}
