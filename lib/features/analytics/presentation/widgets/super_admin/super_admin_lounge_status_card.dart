import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import '../../dashboard_cubit.dart';
import '../../dashboard_state.dart';

class SuperAdminLoungeStatusCard extends StatelessWidget {
  const SuperAdminLoungeStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: colors.border),
      ),
      child: BlocBuilder<DashboardCubit, DashboardState>(
        buildWhen: (prev, curr) =>
            prev.totalLounges != curr.totalLounges ||
            prev.activeLounges != curr.activeLounges,
        builder: (context, state) {
          final total = state.totalLounges;
          final active = state.activeLounges.clamp(0, total);
          final other = math.max(0, total - active);
          final activePct = total > 0 ? ((active / total) * 100).round() : 0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: colors.warning,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'sa_lounge_status_title'.tr(),
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Center(
                child: SizedBox(
                  width: 168,
                  height: 168,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          size: const Size(168, 168),
                          painter: _LoungeDonutPainter(
                            active: active,
                            other: other,
                            activeColor: colors.success,
                            otherColor: colors.warning,
                            trackColor: colors.surfaceSubtle,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: TextStyle(
                              color: colors.ink,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            'sa_status_lounges_unit'.tr(),
                            style: TextStyle(
                              color: colors.inkSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _LegendRow(
                color: colors.success,
                label: 'sa_status_active'.tr(),
                count: '$active',
                badge: '$activePct%',
              ),
              const SizedBox(height: 10),
              _LegendRow(
                color: colors.warning,
                label: 'sa_status_other'.tr(),
                count: '$other',
                badge: '${total > 0 ? 100 - activePct : 0}%',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.count,
    required this.badge,
  });

  final Color color;
  final String label;
  final String count;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: colors.inkSecondary, fontSize: 13),
          ),
        ),
        Text(
          count,
          style: TextStyle(
            color: colors.ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            badge,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: colors.inkMuted,
              fontSize: 12,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _LoungeDonutPainter extends CustomPainter {
  const _LoungeDonutPainter({
    required this.active,
    required this.other,
    required this.activeColor,
    required this.otherColor,
    required this.trackColor,
  });

  final int active;
  final int other;
  final Color activeColor;
  final Color otherColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = active + other;
    const strokeWidth = 18.0;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    if (total <= 0) return;

    const startAngle = -math.pi / 2;
    final activeSweep = (active / total) * math.pi * 2;
    final otherSweep = (other / total) * math.pi * 2;

    if (active > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = other == 0 ? StrokeCap.round : StrokeCap.butt
        ..color = activeColor;
      canvas.drawArc(rect, startAngle, activeSweep, false, paint);
    }

    if (other > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = active == 0 ? StrokeCap.round : StrokeCap.butt
        ..color = otherColor;
      canvas.drawArc(rect, startAngle + activeSweep, otherSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LoungeDonutPainter oldDelegate) =>
      oldDelegate.active != active ||
      oldDelegate.other != other ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.otherColor != otherColor ||
      oldDelegate.trackColor != trackColor;
}
