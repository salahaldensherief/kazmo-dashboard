import 'package:flutter/services.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

Future<void> loadKazmoFonts() async {
  for (final family in [
    AppTypographyTokens.uiFontFamily,
    AppTypographyTokens.monoFontFamily,
  ]) {
    final loader = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        rootBundle.load('assets/fonts/$family/$family-$weight.ttf'),
      );
    }
    await loader.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
}
