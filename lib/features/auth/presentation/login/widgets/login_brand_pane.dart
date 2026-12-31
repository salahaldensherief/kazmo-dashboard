import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'login_brand_mark.dart';

class LoginBrandPane extends StatelessWidget {
  const LoginBrandPane({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = compact ? 32.0 : 56.0;
    final verticalPadding = compact ? 32.0 : 48.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColorTokens.darkCanvas,
        border: BorderDirectional(
          end: BorderSide(color: AppColorTokens.dark.border),
        ),
      ),
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RepaintBoundary(
              child: CustomPaint(painter: _LoginAmbientGridPainter()),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                horizontalPadding,
                verticalPadding,
                horizontalPadding,
                verticalPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LoginBrandMark(
                    subtitle: 'login_brand_subtitle'.tr(),
                    onDarkSurface: true,
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _LiveStatusPill(label: 'login_live_badge'.tr()),
                            const SizedBox(height: 20),
                            Text(
                              'login_hero_title'.tr(),
                              style:
                                  (compact
                                  ? AppTypographyTokens.title
                                  : AppTypographyTokens.heading)(
                                    color: AppColorTokens.darkInk,
                                    isArabic:
                                        Localizations.localeOf(
                                          context,
                                        ).languageCode ==
                                        "ar",
                                  ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'login_hero_desc'.tr(),
                              style: AppTypographyTokens.body(
                                color: AppColorTokens.darkInk2,
                                isArabic:
                                    Localizations.localeOf(
                                      context,
                                    ).languageCode ==
                                    "ar",
                              ).copyWith(height: 1.6),
                            ),
                            const SizedBox(height: 28),
                            _AuthPillarCard(
                              icon: Icons.monitor_heart_outlined,
                              accentColor: AppColorTokens.darkAccentPress,
                              title: 'login_pillar_1_title'.tr(),
                              subtitle: 'login_pillar_1_desc'.tr(),
                            ),
                            const SizedBox(height: AppSpacingTokens.s12),
                            _AuthPillarCard(
                              icon: Icons.lock_outline_rounded,
                              accentColor: AppColorTokens.darkSuccess,
                              title: 'login_pillar_2_title'.tr(),
                              subtitle: 'login_pillar_2_desc'.tr(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'login_footer_copyright'.tr(),
                        style: AppTypographyTokens.caption(
                          color: AppColorTokens.dark.inkMuted,
                          isArabic:
                              Localizations.localeOf(context).languageCode ==
                              "ar",
                        ).copyWith(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        'login_footer_region'.tr(),
                        textDirection: TextDirection.ltr,
                        style:
                            AppTypographyTokens.caption(
                              color: AppColorTokens.dark.inkMuted,
                              isArabic:
                                  Localizations.localeOf(
                                    context,
                                  ).languageCode ==
                                  "ar",
                            ).copyWith(
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveStatusPill extends StatelessWidget {
  const _LiveStatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColorTokens.darkSuccess.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColorTokens.darkSuccess.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppColorTokens.darkSuccess,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s8),
          Text(
            label,
            style: AppTypographyTokens.caption(
              color: AppColorTokens.darkSuccess,
              isArabic: Localizations.localeOf(context).languageCode == "ar",
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _AuthPillarCard extends StatelessWidget {
  const _AuthPillarCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColorTokens.darkSurface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: AppColorTokens.dark.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadiusTokens.control),
              border: Border.all(color: accentColor.withValues(alpha: 0.32)),
            ),
            child: Icon(icon, size: 17, color: accentColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypographyTokens.label(
                    color: AppColorTokens.darkInk,
                    isArabic:
                        Localizations.localeOf(context).languageCode == "ar",
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTypographyTokens.label(
                    color: AppColorTokens.darkInk2,
                    isArabic:
                        Localizations.localeOf(context).languageCode == "ar",
                  ).copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginAmbientGridPainter extends CustomPainter {
  const _LoginAmbientGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Soft ambient radial glow (indigo top-center + emerald bottom-edge)
    final indigoGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.7),
        radius: 0.9,
        colors: [
          AppColorTokens.darkAccent.withValues(alpha: 0.2),
          AppColorTokens.dark.accent.withAlpha(0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, indigoGlow);

    final emeraldGlow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.75, 0.85),
        radius: 0.7,
        colors: [
          AppColorTokens.darkSuccess.withValues(alpha: 0.08),
          AppColorTokens.dark.accent.withAlpha(0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, emeraldGlow);

    // Subtle architectural grid
    const step = 44.0;
    final gridPaint = Paint()
      ..color = AppColorTokens.darkAccent.withValues(alpha: 0.065)
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
