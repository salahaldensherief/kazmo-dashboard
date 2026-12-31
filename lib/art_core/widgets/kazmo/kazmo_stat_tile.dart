import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';

/// Shared KPI metric card with luminous accent wash, tabular numerals, and hover lift.
class KazmoStatTile extends StatefulWidget {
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
  State<KazmoStatTile> createState() => _KazmoStatTileState();
}

class _KazmoStatTileState extends State<KazmoStatTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    final accent = widget.accentColor;

    return MouseRegion(
      onEnter: (_) {
        if (mounted && !_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (mounted && _hovered) setState(() => _hovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadiusTokens.card),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color.alphaBlend(
                accent.withValues(alpha: colors.isDark ? 0.11 : 0.055),
                colors.surface,
              ),
              colors.surface,
            ],
          ),
          border: Border.all(
            color: _hovered
                ? accent.withValues(alpha: 0.55)
                : Color.alphaBlend(
                    accent.withValues(alpha: colors.isDark ? 0.2 : 0.14),
                    colors.border,
                  ),
          ),
          boxShadow: [
            ...colors.cardShadow,
            if (_hovered)
              BoxShadow(
                color: accent.withValues(alpha: colors.isDark ? 0.16 : 0.1),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    accent.withValues(alpha: 0.85),
                    accent.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: compact ? 30 : 34,
                        height: compact ? 30 : 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: [
                              accent.withValues(
                                alpha: colors.isDark ? 0.22 : 0.15,
                              ),
                              accent.withValues(
                                alpha: colors.isDark ? 0.08 : 0.05,
                              ),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(
                            AppRadiusTokens.control,
                          ),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(
                          widget.icon,
                          size: compact ? 15 : 17,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Tooltip(
                          message: widget.label,
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.inkSecondary,
                              fontSize: compact ? 12 : 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 10 : 12),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          widget.value,
                          maxLines: 1,
                          style: TextStyle(
                            color: colors.ink,
                            fontSize: compact ? 21 : 25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (widget.unit != null && widget.unit!.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Text(
                            widget.unit!,
                            maxLines: 1,
                            style: TextStyle(
                              color: colors.inkSecondary,
                              fontSize: compact ? 11.5 : 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (widget.subtitle != null ||
                      widget.trailingBadge != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (widget.subtitle != null)
                          Expanded(
                            child: Text(
                              widget.subtitle!,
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
                        if (widget.trailingBadge != null) ...[
                          const SizedBox(width: 6),
                          Flexible(child: widget.trailingBadge!),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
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
    if (tiles.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final cols = maxW >= 1040
            ? math.min(4, tiles.length)
            : maxW >= 780 && tiles.length == 3
            ? 3
            : maxW >= 460
            ? math.min(2, tiles.length)
            : 1;
        final gap = maxW < 500 ? 10.0 : 12.0;

        if (cols <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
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
          mainAxisSize: MainAxisSize.min,
          children: rows,
        );
      },
    );
  }
}
