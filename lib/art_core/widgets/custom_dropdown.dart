import 'package:flutter/material.dart';
import '../theme/app_color_tokens.dart';
import '../theme/app_radius_tokens.dart';

class CustomDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?>? onChanged;
  final String? Function(T?)? validator;

  const CustomDropdown({
    super.key,
    required this.label,
    this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final textStyle = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: colors.ink, fontSize: 14);
    final effectiveItems = items.toSet().toList();
    if (value != null && !effectiveItems.contains(value)) {
      effectiveItems.add(value as T);
    }
    final hasLabel = label.trim().isNotEmpty;

    final field = DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      dropdownColor: colors.surface,
      style: textStyle,
      decoration: InputDecoration(
        filled: true,
        fillColor: colors.surfaceSunken,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: colors.accent, width: 1.5),
        ),
      ),
      items: effectiveItems
          .map(
            (e) => DropdownMenuItem<T>(
              value: e,
              child: Text(
                itemLabel(e),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: validator,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: colors.inkSecondary,
        size: 20,
      ),
    );

    if (!hasLabel) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: textStyle?.copyWith(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}
