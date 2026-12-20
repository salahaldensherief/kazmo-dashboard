import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

/// Compact KAZMO segmented switcher for 2–4 mutually exclusive options.
class KazmoSegmentedControl<T> extends StatelessWidget {
  const KazmoSegmentedControl({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<KazmoSegmentItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Container(
      padding: const EdgeInsetsDirectional.all(3),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            Flexible(
              child: _SegmentButton(
                label: item.label,
                selected: item.value == selectedValue,
                isArabic: isArabic,
                onTap: () => onChanged(item.value),
              ),
            ),
        ],
      ),
    );
  }
}

class KazmoSegmentItem<T> {
  const KazmoSegmentItem({required this.value, required this.label});

  final T value;
  final String label;
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.isArabic,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? tokens.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadiusTokens.control - 3),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadiusTokens.control - 3),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacingTokens.s48,
              minWidth: AppSpacingTokens.s48,
            ),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacingTokens.s12,
              vertical: 6,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypographyTokens.label(
                color: selected ? tokens.ink : tokens.ink2,
                isArabic: isArabic,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
