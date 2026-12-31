import 'package:flutter/material.dart';

/// Canonical KAZMO border-radius scale from `ui-handoff/02-tokens.md`.
abstract final class AppRadiusTokens {
  static const double control = 12.0;
  static const double card = 16.0;
  static const double dialog = 20.0;
  static const double pill = 999.0;

  static const BorderRadius controlBorderRadius = BorderRadius.all(
    Radius.circular(control),
  );
  static const BorderRadius cardBorderRadius = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius dialogBorderRadius = BorderRadius.all(
    Radius.circular(dialog),
  );
  static const BorderRadius pillBorderRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}
