import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';

class ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final accent = widget.color;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (mounted && !_isHovered) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _isHovered = true);
          });
        }
      },
      onExit: (_) {
        if (mounted && _isHovered) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _isHovered = false);
          });
        }
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: AppRadiusTokens.controlBorderRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacingTokens.s12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  Color.alphaBlend(
                    accent.withValues(
                      alpha: _isHovered
                          ? (colors.isDark ? 0.22 : 0.16)
                          : (colors.isDark ? 0.11 : 0.08),
                    ),
                    colors.surfaceSubtle,
                  ),
                  colors.surfaceSubtle,
                ],
              ),
              borderRadius: AppRadiusTokens.controlBorderRadius,
              border: Border.all(
                color: _isHovered
                    ? accent.withValues(alpha: 0.7)
                    : accent.withValues(alpha: colors.isDark ? 0.26 : 0.24),
                width: _isHovered ? 1.3 : 1.0,
              ),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: accent.withValues(
                          alpha: colors.isDark ? 0.22 : 0.14,
                        ),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: colors.isDark ? 0.2 : 0.14),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: accent.withValues(alpha: 0.3)),
                  ),
                  child: Icon(widget.icon, color: accent, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypographyTokens.label(
                      color: colors.ink,
                      isArabic: isArabic,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: _isHovered ? accent : colors.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
