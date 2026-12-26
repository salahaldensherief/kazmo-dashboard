import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_status_badge.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return ScreenUtilInit(
      designSize: const Size(1920, 1080),
      builder: (context, _) => MaterialApp(home: Scaffold(body: child)),
    );
  }

  testWidgets('BookingStatusBadge renders for inProgress status', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const BookingStatusBadge(status: BookingStatus.inProgress),
      ),
    );

    expect(find.byType(BookingStatusBadge), findsOneWidget);
  });

  test('no_show parses to a real noShow status, not cancelled', () {
    expect(BookingStatusX.fromString('no_show'), BookingStatus.noShow);
    expect(BookingStatusX.fromString('noshow'), BookingStatus.noShow);
    expect(BookingStatus.noShow.toDbString(), 'no_show');
    expect(BookingStatusX.fromString('cancelled'), BookingStatus.cancelled);
  });

  testWidgets('BookingStatusBadge renders for noShow status', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const BookingStatusBadge(status: BookingStatus.noShow),
      ),
    );
    expect(find.byType(BookingStatusBadge), findsOneWidget);
  });

  testWidgets('BookingStatusBadge handles client cancelled badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestableWidget(
        const BookingStatusBadge(
          status: BookingStatus.cancelled,
          isCancelledByClient: true,
        ),
      ),
    );

    expect(find.byType(BookingStatusBadge), findsOneWidget);
  });
}
