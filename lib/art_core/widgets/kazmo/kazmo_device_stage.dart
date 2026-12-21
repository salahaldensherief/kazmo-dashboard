import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_device_chip.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_tag.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_timer_text.dart';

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
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final tint = switch (tone) {
      KazmoTone.success => 'ok',
      KazmoTone.danger => 'bad',
      KazmoTone.warning => 'warn',
      _ => 'acc',
    };
    final dir = rtl ? 'rtl' : 'ltr';
    final colors = AppColorTokens.dark;
    final screen = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          counterLabel,
          style: AppTypographyTokens.overline(
            color: colors.ink,
            isArabic: rtl,
          ).copyWith(fontSize: 10, height: 1.2),
        ),
        KazmoTimerText(
          counterValue,
          size: 20,
          weight: FontWeight.w700,
          color: colors.ink,
        ),
        if (counterSub case final subtitle?)
          Text(
            subtitle,
            style: AppTypographyTokens.caption(
              color: colors.ink2,
              isArabic: rtl,
            ).copyWith(fontSize: 10, height: 1.1),
          ),
      ],
    );
    final hardware =
        kind == KazmoDeviceKind.console || kind == KazmoDeviceKind.pc;
    final equipment = switch (kind) {
      KazmoDeviceKind.billiard => 'billiards',
      KazmoDeviceKind.vr => 'vr',
      _ => 'generic',
    };
    return ClipRRect(
      borderRadius: AppRadiusTokens.controlBorderRadius,
      child: SizedBox(
        width: double.infinity,
        height: 92,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hardware)
              SvgPicture.asset(
                'assets/kazmo/${kind.name}_${tint}_$dir.svg',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              )
            else
              ColoredBox(
                color: colors.canvas,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: .28,
                    child: SvgPicture.asset(
                      'assets/equipment/equipment-$equipment.svg',
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            Align(
              alignment: const Alignment(0, -.4375),
              child: FractionallySizedBox(
                widthFactor: 128 / 368,
                heightFactor: 60 / 92,
                child: FittedBox(fit: BoxFit.scaleDown, child: screen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
