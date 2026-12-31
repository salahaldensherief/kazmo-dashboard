import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_component_tokens.dart';
import 'package:flutter/material.dart';

/// Keep dashboard metrics wide enough to read on desktop and tablet.
class DashboardKpiLayout extends StatelessWidget {
  const DashboardKpiLayout({super.key, required this.children});
  final List<Widget> children;
  static double minHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return (MediaQuery.sizeOf(context).width <
                AppComponentTokens.inlineHeaderWidth
            ? AppComponentTokens.metricCompactHeight
            : AppComponentTokens.metricHeight) *
        scale;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      const gap = AppSpacingTokens.s12;
      final maxColumns = children.length == 4 || constraints.maxWidth >= 1600
          ? 4
          : 3;
      final capacity =
          ((constraints.maxWidth + gap) /
                  (AppComponentTokens.metricMinWidth * scale + gap))
              .floor()
              .clamp(
                1,
                children.isEmpty ? 1 : children.length.clamp(1, maxColumns),
              );
      final columns = children.length == 4 && capacity == 3 ? 2 : capacity;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children)
            SizedBox(
              width: width,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight(context)),
                child: child,
              ),
            ),
        ],
      );
    },
  );
}
