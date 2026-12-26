import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/logo/logo_widget.dart';

class LoginBrandMark extends StatelessWidget {
  const LoginBrandMark({
    super.key,
    required this.subtitle,
    this.onDarkSurface = false,
  });

  final String subtitle;
  final bool onDarkSurface;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final titleColor = onDarkSurface ? AppColorTokens.darkInk : colors.ink;
    final subtitleColor =
        onDarkSurface ? AppColorTokens.darkInk2 : colors.inkSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadiusTokens.control),
            gradient: onDarkSurface
                ? const LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      AppColorTokens.darkAccent,
                      AppColorTokens.darkAccentPress,
                    ],
                  )
                : null,
            color: onDarkSurface ? null : colors.accentSoft,
            border: Border.all(
              color: onDarkSurface
                  ? AppColorTokens.darkAccentPress.withValues(alpha: 0.45)
                  : colors.accentBorder,
            ),
            boxShadow: onDarkSurface
                ? [
                    BoxShadow(
                      color: AppColorTokens.darkAccent.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Text(
            'K',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: onDarkSurface ? AppColorTokens.darkOnAccent : colors.accent,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              LogoWidget(fontSize: 20, color: titleColor),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: subtitleColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
