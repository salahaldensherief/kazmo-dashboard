import 'package:flutter/material.dart';

/// Canonical KAZMO motion tokens (`<= 200 ms`, reduced-motion aware).
abstract final class AppMotionTokens {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 160);
  static const Duration emphasized = Duration(milliseconds: 200);
  static const Duration shimmerCycle = Duration(milliseconds: 1400);

  static const Curve standardCurve = Curves.easeOutCubic;

  static Duration resolveDuration(BuildContext context, Duration duration) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return duration;
  }

  static bool shouldAnimateShimmer(BuildContext context) {
    return !MediaQuery.disableAnimationsOf(context);
  }
}
