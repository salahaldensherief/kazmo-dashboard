import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';

/// Shared KPI metric card with tabular numerals and subtle icon badge.
class KazmoStatTile extends StatelessWidget {
  const KazmoStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.subtitle,
    this.unit,
    this.trailingBadge,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final String? subtitle;
  final String? unit;
  final Widget? trailingBadge;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;

    return Container(
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.inkSecondary,
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: compact ? 28 : 32,
                height: compact ? 28 : 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadiusTokens.control),
                  border: Border.all(color: accentColor.withValues(alpha: 0.25)),
                ),
                child: Icon(icon, size: compact ? 14 : 16, color: accentColor),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.ink,
                    fontSize: compact ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Text(
                  unit!,
                  style: TextStyle(
                    color: colors.inkSecondary,
                    fontSize: compact ? 11 : 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          if (subtitle != null || trailingBadge != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                if (subtitle != null)
                  Expanded(
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.inkMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (trailingBadge != null) trailingBadge!,
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Responsive 4 -> 2 -> 1 grid for [KazmoStatTile] strips.
class KazmoStatStrip extends StatelessWidget {
  const KazmoStatStrip({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 1040
            ? math.min(4, tiles.length)
            : constraints.maxWidth >= 300
            ? math.min(2, tiles.length)
            : 1;
        final gap = constraints.maxWidth < 500 ? 10.0 : 12.0;

        if (cols <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                tiles[i],
              ],
            ],
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < tiles.length; i += cols) {
          final slice = tiles.sublist(i, math.min(i + cols, tiles.length));
          if (i > 0) rows.add(SizedBox(height: gap));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < slice.length; j++) ...[
                    if (j > 0) SizedBox(width: gap),
                    Expanded(child: slice[j]),
                  ],
                  if (slice.length < cols)
                    for (var k = slice.length; k < cols; k++) ...[
                      SizedBox(width: gap),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                ],
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
