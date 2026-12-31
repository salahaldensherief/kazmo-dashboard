import 'dart:js_interop';
import 'package:flutter/foundation.dart';
import 'package:kazmo_dashboard/core/utils/app_logger.dart';

@JS('removeSplash')
external void _removeWebSplash();

/// Dismisses the static HTML splash overlay in `web/index.html`.
void hideWebSplash() {
  if (!kIsWeb) return;
  try {
    _removeWebSplash();
  } on Object catch (e) {
    // If this fails the splash stays visible forever — must be visible in logs.
    AppLogger.warning('Failed to hide web splash: $e');
  }
}
