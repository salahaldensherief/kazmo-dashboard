import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/logo/impact_painter.dart';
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
        KazmoImpactBadge(size: 44, onDarkSurface: onDarkSurface),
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
