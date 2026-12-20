import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';

class RoleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const RoleChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColorTokens.of(context).accentInk.withValues(alpha: 0.1)
              : AppColorTokens.of(context).surfaceSubtle,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? AppColorTokens.of(context).accentInk : AppColorTokens.of(context).border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColorTokens.of(context).accentInk : AppColorTokens.of(context).ink2,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
