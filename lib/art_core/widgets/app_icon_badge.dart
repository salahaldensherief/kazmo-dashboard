import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';

/// Reusable luminous icon badge widget with subtle gradient tint and matching border.
class AppIconBadge extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double? size;
  final double? iconSize;
  final double? borderRadius;
  final VoidCallback? onTap;
  final String? tooltip;

  const AppIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.size,
    this.iconSize,
    this.borderRadius,
    this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final effectiveColor = color ?? tokens.accentInk;
    final double boxSize = size ?? 34;
    final double glyphSize = iconSize ?? (boxSize * 0.52);
    final double radius = borderRadius ?? 9;

    Widget badge = Container(
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            effectiveColor.withValues(alpha: tokens.isDark ? 0.22 : 0.16),
            effectiveColor.withValues(alpha: tokens.isDark ? 0.08 : 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: effectiveColor.withValues(alpha: tokens.isDark ? 0.34 : 0.28),
        ),
      ),
      child: Center(
        child: Icon(icon, size: glyphSize, color: effectiveColor),
      ),
    );

    if (onTap != null) {
      badge = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: badge,
        ),
      );
    }

    final tip = tooltip?.trim();
    if (tip != null && tip.isNotEmpty) {
      badge = Tooltip(message: tip, child: badge);
    }

    return badge;
  }
}
