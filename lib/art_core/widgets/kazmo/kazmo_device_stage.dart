import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_device_chip.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_tag.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_timer_text.dart';

/// Counter v3 device stage frame with RTL-mirrored tint gradient, schematic device
/// artwork, and a native Flutter screen overlay bound to the station's state.
class KazmoDeviceStage extends StatelessWidget {
  const KazmoDeviceStage({
    super.key,
    required this.kind,
    required this.tone,
    required this.counterLabel,
    required this.counterValue,
    this.counterSub,
  });

  final KazmoDeviceKind kind;
  final KazmoTone tone;
  final String counterLabel;
  final String counterValue;
  final String? counterSub;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final accent = switch (tone) {
      KazmoTone.success => tokens.success,
      KazmoTone.danger => tokens.danger,
      KazmoTone.warning => tokens.warning,
      KazmoTone.accent => tokens.accentInk,
      _ => tokens.ink2,
    };

    return ClipRRect(
      borderRadius: AppRadiusTokens.controlBorderRadius,
      child: Container(
        height: 92,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          border: Border.all(color: accent.withValues(alpha: 0.28)),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              accent.withValues(alpha: tokens.isDark ? 0.16 : 0.10),
              tokens.surfaceSubtle,
            ],
          ),
        ),
        child: RepaintBoundary(
          child: Directionality(
            // Device illustration geometry stays consistent across locales.
            textDirection: TextDirection.ltr,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _StageArtworkPainter(
                      kind: kind,
                      accent: accent,
                      muted: tokens.inkMuted.withValues(alpha: 0.45),
                    ),
                  ),
                ),
                Container(
                  width: 146,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacingTokens.s8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.live,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        counterLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypographyTokens.overline(
                          color: accent,
                          isArabic: isArabic,
                        ).copyWith(fontSize: 10, height: 1.2),
                      ),
                      const SizedBox(height: 2),
                      KazmoTimerText(
                        counterValue,
                        size: 20,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      if (counterSub != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          counterSub ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypographyTokens.overline(
                            color: Colors.white.withValues(alpha: 0.68),
                            isArabic: isArabic,
                          ).copyWith(fontSize: 9.5, height: 1.1),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StageArtworkPainter extends CustomPainter {
  const _StageArtworkPainter({
    required this.kind,
    required this.accent,
    required this.muted,
  });

  final KazmoDeviceKind kind;
  final Color accent;
  final Color muted;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = muted
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final fill = Paint()
      ..color = accent.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;

    if (kind == KazmoDeviceKind.pc) {
      final tower = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 108, cy + 4), width: 28, height: 52),
        const Radius.circular(4),
      );
      canvas.drawRRect(tower, fill);
      canvas.drawRRect(tower, stroke);
      canvas.drawCircle(Offset(cx + 108, cy - 8), 6, stroke);
      canvas.drawCircle(Offset(cx + 108, cy + 12), 6, stroke);
    } else if (kind == KazmoDeviceKind.console) {
      final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx - 108, cy + 6), width: 22, height: 48),
        const Radius.circular(5),
      );
      canvas.drawRRect(body, fill);
      canvas.drawRRect(body, stroke);
      canvas.drawLine(Offset(cx - 108, cy - 12), Offset(cx - 108, cy + 20), Paint()..color = accent..strokeWidth = 1.5);
    } else if (kind == KazmoDeviceKind.billiard) {
      final table = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 230, height: 68),
        const Radius.circular(10),
      );
      canvas.drawRRect(table, stroke);
    } else if (kind == KazmoDeviceKind.room) {
      final door = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx + 108, cy + 2), width: 28, height: 56),
        const Radius.circular(4),
      );
      canvas.drawRRect(door, stroke);
      canvas.drawCircle(Offset(cx + 116, cy + 4), 2, Paint()..color = accent);
    }
  }

  @override
  bool shouldRepaint(covariant _StageArtworkPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.accent != accent ||
        oldDelegate.muted != muted;
  }
}
