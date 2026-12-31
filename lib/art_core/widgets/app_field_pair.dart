import 'package:flutter/material.dart';
import '../theme/app_spacing_tokens.dart';
import '../theme/app_component_tokens.dart';

/// Keeps paired controls in reading order as their available width changes.
class AppFieldPair extends StatelessWidget {
  const AppFieldPair({
    super.key,
    required this.first,
    required this.second,
    this.alignment = WrapCrossAlignment.start,
  });
  final Widget first;
  final Widget second;
  final WrapCrossAlignment alignment;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = AppSpacingTokens.s16;
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final wide =
          box.maxWidth >= 2 * AppComponentTokens.inlineCellWidth * scale + gap;
      final width = wide ? (box.maxWidth - gap) / 2 : box.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: alignment,
        children: [
          SizedBox(width: width, child: first),
          SizedBox(width: width, child: second),
        ],
      );
    },
  );
}
