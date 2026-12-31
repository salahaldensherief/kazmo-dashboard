import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/features/bookings/data/models/booking_model.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_financials_canteen_orders.dart';

void main() {
  test('a booking mirror never hides another identical canteen order', () {
    const item = {
      'extra_id': 'cola',
      'quantity': 2,
      'unit_price': 20,
      'name': 'Cola',
    };
    BookingModel decode(int orders) => BookingModel.fromJson({
      'id': 'b',
      'room_id': 'r',
      'date': '2030-01-01',
      'start_time': '14:00',
      'end_time': '15:00',
      'extras': [
        {...item, 'id': 'booking-line'},
      ],
      'canteen_orders': List.generate(
        orders,
        (i) => {
          'id': 'order-$i',
          'items': [item],
          'canteen_order_items': [item],
        },
      ),
    });
    expect(decode(0).extras, hasLength(1));
    expect(decode(1).extras, hasLength(1));
    expect(decode(2).extras, hasLength(2));
  });
  testWidgets('cashier switches bookings without leaking items between rooms', (
    tester,
  ) async {
    for (final name in ['Coffee', 'Water']) {
      final booking = BookingModel.fromJson({
        'id': name,
        'room_id': name,
        'date': '2030-01-01',
        'start_time': '14:00',
        'end_time': '15:00',
        'canteen_orders': [
          {
            'id': 'order-id-$name',
            'total_price': 30,
            'items': [
              {'name': name, 'quantity': 2, 'unit_price': 15},
            ],
          },
        ],
      });
      expect(booking.roomId, name);
      await tester.pumpWidget(
        ScreenUtilInit(
          builder: (_, _) => MaterialApp(
            home: Scaffold(
              body: BookingFinancialsCanteenOrders(
                canteenOrders: booking.canteenOrders,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining(name), findsWidgets);
      expect(
        find.textContaining(name == 'Coffee' ? 'Water' : 'Coffee'),
        findsNothing,
      );
    }
  });
}
