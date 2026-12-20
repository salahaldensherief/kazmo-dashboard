import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_state.dart';

class LiveRequestsFilterChip extends StatelessWidget {
  final String label;
  final RequestFilter filter;
  final RequestFilter currentFilter;
  final int count;
  final ValueChanged<RequestFilter> onSelected;

  const LiveRequestsFilterChip({
    super.key,
    required this.label,
    required this.filter,
    required this.currentFilter,
    this.count = 0,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = filter == currentFilter;
    return KazmoPill(
      label: label,
      count: count > 0 ? count : null,
      selected: isSelected,
      onTap: () => onSelected(filter),
    );
  }
}
