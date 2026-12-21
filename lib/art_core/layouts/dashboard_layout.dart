import 'package:flutter/material.dart';
import '../theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/core/responsive/app_breakpoints.dart';

class DashboardLayout extends StatelessWidget {
  final Widget child;
  final String? title; // Keep for backward compatibility or remove later
  final String? activeRoute;
  final bool isScrollable;

  const DashboardLayout({
    super.key,
    required this.child,
    this.title,
    this.activeRoute,
    this.isScrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final compact = AppBreakpoints.isMobile(context);
    final gutter = compact
        ? AppSpacingTokens.s16
        : AppBreakpoints.isTablet(context)
        ? AppSpacingTokens.s24
        : AppSpacingTokens.s32;
    final body = Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: gutter,
        vertical: compact ? AppSpacingTokens.s12 : AppSpacingTokens.s16,
      ),
      child: child,
    );

    if (isScrollable) {
      return SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: body,
      );
    }

    return body;
  }
}
