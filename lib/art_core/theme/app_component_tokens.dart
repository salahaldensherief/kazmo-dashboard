import 'app_radius_tokens.dart';

/// Canonical KAZMO Dashboard component dimensions from `04-components/dashboard.md`.
abstract final class AppComponentTokens {
  static const double buttonHeight = 48.0;
  static const double buttonRadius = AppRadiusTokens.control;
  static const double buttonHorizontalPadding = 16.0;
  static const double buttonIconSize = 16.0;

  static const double fieldHeight = 56.0;
  static const double fieldMultilineMinHeight = 104.0;
  static const double fieldRadius = AppRadiusTokens.control;
  static const double fieldHorizontalPadding = 14.0;

  static const double statusChipHeight = 28.0;
  static const double statusChipDot = 6.0;

  static const double metricMinWidth = 250;
  static const double metricCompactHeight = 100;
  static const double metricHeight = 128;
  static const double metricIconBox = 40;
  static const double filterFieldWidth = 232;
  static const double inlineHeaderWidth = 760;
  static const double desktopTableWidth = 1000;
  static const double tableCardWidth = 334;
  static const double inlineCellWidth = 280;
  static const double tableRowMaxHeight = 80;
  static const double tableToolbarHeight = 64.0;
  static const double tableBulkBarHeight = 48.0;
  static const double tableHeaderHeight = 44.0;
  static const double tableRowStandardHeight = 56.0;
  static const double tableRowDenseHeight = 44.0;
  static const double tableFooterHeight = 52.0;

  static const double dialogStandardWidth = 390.0;
  static const double dialogMoneyWidth = 470.0;
  static const double dialogMaxHeight = 700.0;
  static const double drawerWidth = 480.0;

  static const double topBarHeight = 64.0;
  static const double sideNavWidth = 240.0;
  static const double minHitTarget = 48.0;
}
