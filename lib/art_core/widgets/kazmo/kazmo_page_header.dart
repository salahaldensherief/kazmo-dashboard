import 'package:flutter/material.dart';
import '../app_adaptive_page_header.dart';

class KazmoPageHeader extends StatelessWidget {
  const KazmoPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.accentColor,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) => AppAdaptivePageHeader(
    title: title,
    subtitle: subtitle,
    accentColor: accentColor,
    additionalActions: actions,
  );
}
