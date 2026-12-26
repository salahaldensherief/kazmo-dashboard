import 'package:flutter/material.dart';

import 'app_color_tokens.dart';

/// Canonical KAZMO elevation and focus ring tokens (flat cards & buttons).
abstract final class AppElevationTokens {
  static const List<BoxShadow> none = <BoxShadow>[];

  static const List<BoxShadow> dialogLight = <BoxShadow>[
    BoxShadow(color: Color(0x2E111827), blurRadius: 48, offset: Offset(0, 20)),
  ];

  static const List<BoxShadow> dialogDark = <BoxShadow>[
    BoxShadow(color: Color(0x73000000), blurRadius: 48, offset: Offset(0, 20)),
  ];

  static List<BoxShadow> dialogShadow(Brightness brightness) =>
      brightness == Brightness.dark ? dialogDark : dialogLight;

  static List<BoxShadow> focusRing(AppColorTokens tokens) => <BoxShadow>[
    BoxShadow(color: tokens.surface, spreadRadius: 2),
    BoxShadow(color: tokens.accent, spreadRadius: 4),
  ];
}
