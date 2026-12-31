import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/cash_contact_actions.dart';

void main() {
  test(
    'cashier contact links normalize Egyptian numbers and reject unsafe input',
    () {
      for (final value in [
        '010 1234 5678',
        '+201012345678',
        '00201012345678',
      ]) {
        expect(CashContactActions.internationalPhone(value), '201012345678');
      }
      for (final value in [
        null,
        'No Phone',
        'tel:123456789',
        '#123456789',
        '010',
      ]) {
        expect(CashContactActions.internationalPhone(value), isNull);
      }
    },
  );
}
