import 'package:equatable/equatable.dart';
import 'booking.dart';

/// Result of checking whether a fixed session can be extended by a given number
/// of minutes without overlapping another booking or active hold on the same room.
class ExtensionAvailability extends Equatable {
  final bool available;
  final String? conflictType;
  final String? nextStartTime;
  final int? maxAvailableMinutes;

  const ExtensionAvailability({
    required this.available,
    this.conflictType,
    this.nextStartTime,
    this.maxAvailableMinutes,
  });

  const ExtensionAvailability.available()
    : available = true,
      conflictType = null,
      nextStartTime = null,
      maxAvailableMinutes = null;

  factory ExtensionAvailability.fromRpcJson(Map<String, dynamic> json) {
    return ExtensionAvailability(
      available: json['available'] == true,
      conflictType: json['conflict_type']?.toString(),
      nextStartTime: json['next_start_time']?.toString(),
      maxAvailableMinutes: (json['max_available_minutes'] as num?)?.toInt(),
    );
  }

  /// Local schedule defense-in-depth check against loaded bookings on the same
  /// room, mirroring the server's non-cancelled/non-rejected overlap check.
  static ExtensionAvailability checkLocal({
    required Booking current,
    required int additionalMinutes,
    required List<Booking> roomBookings,
  }) {
    final currentStart = current.startDateTime?.toUtc();
    final currentEnd = current.endDateTime?.toUtc();
    if (currentStart == null || currentEnd == null || additionalMinutes <= 0) {
      return const ExtensionAvailability.available();
    }
    final newEnd = currentEnd.add(Duration(minutes: additionalMinutes));
    DateTime? earliestConflict;
    String? earliestRawStart;

    for (final other in roomBookings) {
      if (other.id == current.id) continue;
      if (other.roomId != current.roomId) continue;
      if (other.status != BookingStatus.pending &&
          other.status != BookingStatus.upcoming &&
          other.status != BookingStatus.inProgress) {
        continue;
      }
      final otherStart = other.startDateTime?.toUtc();
      final otherEnd = other.endDateTime?.toUtc();
      if (otherStart == null || otherEnd == null) continue;
      final overlaps =
          otherStart.isBefore(newEnd) && otherEnd.isAfter(currentStart);
      if (!overlaps) continue;
      if (earliestConflict == null || otherStart.isBefore(earliestConflict)) {
        earliestConflict = otherStart;
        earliestRawStart = other.startTime;
      }
    }

    if (earliestConflict == null) {
      return const ExtensionAvailability.available();
    }
    final gapMinutes = earliestConflict.difference(currentEnd).inMinutes;
    return ExtensionAvailability(
      available: false,
      conflictType: 'booking',
      nextStartTime: earliestRawStart,
      maxAvailableMinutes: gapMinutes < 0 ? 0 : gapMinutes,
    );
  }

  @override
  List<Object?> get props => [
    available,
    conflictType,
    nextStartTime,
    maxAvailableMinutes,
  ];
}
