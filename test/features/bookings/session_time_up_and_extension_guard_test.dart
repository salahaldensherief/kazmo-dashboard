import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/extension_availability.dart';

void main() {
  group('AppButton semantic approve/reject variants', () {
    testWidgets('success variant uses colors.success and danger uses colors.danger', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppButton(
                  key: const ValueKey('approve-btn'),
                  text: 'Approve',
                  variant: AppButtonVariant.success,
                  onPressed: () {},
                ),
                AppButton(
                  key: const ValueKey('reject-btn'),
                  text: 'Reject',
                  variant: AppButtonVariant.danger,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      final tokens = AppColorTokens.of(tester.element(find.byType(Scaffold)));
      final approveElevated = tester.widget<ElevatedButton>(
        find.descendant(
          of: find.byKey(const ValueKey('approve-btn')),
          matching: find.byType(ElevatedButton),
        ),
      );
      final rejectElevated = tester.widget<ElevatedButton>(
        find.descendant(
          of: find.byKey(const ValueKey('reject-btn')),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(
        approveElevated.style?.backgroundColor?.resolve({}),
        tokens.success,
      );
      expect(
        rejectElevated.style?.backgroundColor?.resolve({}),
        tokens.danger,
      );
    });
  });

  group('ExtensionAvailability.checkLocal', () {
    final baseDay = DateTime.utc(2026, 12, 30);
    Booking makeBooking({
      required String id,
      required String roomId,
      required int startHour,
      required int endHour,
      BookingStatus status = BookingStatus.upcoming,
    }) => Booking(
      id: id,
      userId: 'u-$id',
      loungeId: 'l1',
      roomId: roomId,
      date: baseDay,
      startTime: '${startHour.toString().padLeft(2, '0')}:00',
      endTime: '${endHour.toString().padLeft(2, '0')}:00',
      scheduledStartUtc: baseDay.add(Duration(hours: startHour)),
      scheduledEndUtc: baseDay.add(Duration(hours: endHour)),
      durationMinutes: (endHour - startHour) * 60,
      status: status,
      totalPrice: 100,
    );

    test('blocks extension overlapping an upcoming booking on the same room', () {
      final current = makeBooking(
        id: 'b1',
        roomId: 'r1',
        startHour: 14,
        endHour: 15,
        status: BookingStatus.inProgress,
      );
      final next = makeBooking(
        id: 'b2',
        roomId: 'r1',
        startHour: 15,
        endHour: 16,
        status: BookingStatus.upcoming,
      );

      final result = ExtensionAvailability.checkLocal(
        current: current,
        additionalMinutes: 30,
        roomBookings: [current, next],
      );
      expect(result.available, isFalse);
      expect(result.conflictType, 'booking');
      expect(result.nextStartTime, '15:00');
      expect(result.maxAvailableMinutes, 0);
    });

    test('ignores cancelled bookings and bookings on other rooms', () {
      final current = makeBooking(
        id: 'b1',
        roomId: 'r1',
        startHour: 14,
        endHour: 15,
        status: BookingStatus.inProgress,
      );
      final cancelledSameRoom = makeBooking(
        id: 'b2',
        roomId: 'r1',
        startHour: 15,
        endHour: 16,
        status: BookingStatus.cancelled,
      );
      final otherRoom = makeBooking(
        id: 'b3',
        roomId: 'r2',
        startHour: 15,
        endHour: 16,
        status: BookingStatus.upcoming,
      );

      final result = ExtensionAvailability.checkLocal(
        current: current,
        additionalMinutes: 60,
        roomBookings: [current, cancelledSameRoom, otherRoom],
      );
      expect(result.available, isTrue);
      expect(result.conflictType, isNull);
    });

    test('reports exact maxAvailableMinutes when a partial gap exists', () {
      final current = makeBooking(
        id: 'b1',
        roomId: 'r1',
        startHour: 14,
        endHour: 15,
        status: BookingStatus.inProgress,
      );
      final next = Booking(
        id: 'b2',
        userId: 'u2',
        loungeId: 'l1',
        roomId: 'r1',
        date: baseDay,
        startTime: '15:30',
        endTime: '16:30',
        scheduledStartUtc: baseDay.add(const Duration(hours: 15, minutes: 30)),
        scheduledEndUtc: baseDay.add(const Duration(hours: 16, minutes: 30)),
        durationMinutes: 60,
        status: BookingStatus.upcoming,
        totalPrice: 100,
      );

      final blocked60 = ExtensionAvailability.checkLocal(
        current: current,
        additionalMinutes: 60,
        roomBookings: [current, next],
      );
      expect(blocked60.available, isFalse);
      expect(blocked60.maxAvailableMinutes, 30);

      final fits30 = ExtensionAvailability.checkLocal(
        current: current,
        additionalMinutes: 30,
        roomBookings: [current, next],
      );
      expect(fits30.available, isTrue);
    });
  });
}
