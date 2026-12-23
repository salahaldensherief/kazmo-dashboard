import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';

/// Shared senior-grade page header used across redesigned KAZMO screens.
class KazmoPageHeader extends StatelessWidget {
  const KazmoPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.accentColor,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final barColor = accentColor ?? colors.accentInk;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 4,
              height: subtitle != null ? 36 : 24,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: colors.inkSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (actions.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
      ],
    );
  }
}
