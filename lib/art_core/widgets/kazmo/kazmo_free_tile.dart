import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_device_chip.dart';

/// Interactive available-station launch tile on the Live Ops board.
class KazmoFreeTile extends StatefulWidget {
  const KazmoFreeTile({
    super.key,
    required this.name,
    required this.kind,
    required this.subtitle,
    this.onTap,
  });

  final String name;
  final KazmoDeviceKind kind;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  State<KazmoFreeTile> createState() => _KazmoFreeTileState();
}

class _KazmoFreeTileState extends State<KazmoFreeTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) {
        if (mounted && !_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (mounted && _hovered) setState(() => _hovered = false);
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: AppRadiusTokens.cardBorderRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  Color.alphaBlend(
                    tokens.success.withValues(
                      alpha: _hovered
                          ? (tokens.isDark ? 0.14 : 0.08)
                          : (tokens.isDark ? 0.06 : 0.03),
                    ),
                    tokens.surface,
                  ),
                  tokens.surface,
                ],
              ),
              borderRadius: AppRadiusTokens.cardBorderRadius,
              border: Border.all(
                color: _hovered
                    ? tokens.success.withValues(alpha: 0.65)
                    : Color.alphaBlend(
                        tokens.success.withValues(
                          alpha: tokens.isDark ? 0.22 : 0.16,
                        ),
                        tokens.border,
                      ),
                width: _hovered ? 1.3 : 1.0,
              ),
              boxShadow: [
                ...tokens.cardShadow,
                if (_hovered)
                  BoxShadow(
                    color: tokens.success.withValues(
                      alpha: tokens.isDark ? 0.18 : 0.1,
                    ),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [
                        tokens.success.withValues(
                          alpha: tokens.isDark ? 0.2 : 0.14,
                        ),
                        tokens.success.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: tokens.success.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    kazmoDeviceIcon(widget.kind),
                    size: 18,
                    color: tokens.success,
                  ),
                ),
                const SizedBox(width: AppSpacingTokens.s12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypographyTokens.label(
                          color: tokens.ink,
                          isArabic: isArabic,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: tokens.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              widget.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypographyTokens.caption(
                                color: tokens.inkSecondary,
                                isArabic: isArabic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (widget.onTap != null) ...[
                  const SizedBox(width: AppSpacingTokens.s8),
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _hovered
                          ? tokens.accentSoft
                          : tokens.surfaceSubtle,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _hovered ? tokens.accentBorder : tokens.border,
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: _hovered ? tokens.accentInk : tokens.ink2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
