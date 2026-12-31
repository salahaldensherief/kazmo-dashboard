import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/features/audit/presentation/widgets/audit_timeline.dart';

class ShiftAuditLogsTab extends StatelessWidget {
  final String? shiftId;
  final String? loungeId;

  const ShiftAuditLogsTab({super.key, this.shiftId, this.loungeId});

  @override
  Widget build(BuildContext context) {
    final id = shiftId;
    if (id == null || id.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      child: AuditTimeline(
        entityType: 'shift',
        entityId: id,
        loungeId: loungeId,
        showRestrictedNotice: true,
      ),
    );
  }
}
