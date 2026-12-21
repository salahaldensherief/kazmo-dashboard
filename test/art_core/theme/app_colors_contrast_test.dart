import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';

void main() {
  test('muted dashboard text remains readable on dark surfaces', () {
    for (final surface in [
      AppColorTokens.darkSurface,
      AppColorTokens.darkSurfaceSubtle,
      AppColorTokens.darkCanvas,
    ]) {
      final light = math.max(
        AppColorTokens.darkInk2.computeLuminance(),
        surface.computeLuminance(),
      );
      final dark = math.min(
        AppColorTokens.darkInk2.computeLuminance(),
        surface.computeLuminance(),
      );
      expect((light + 0.05) / (dark + 0.05), greaterThanOrEqualTo(4.5));
    }
  });
}
