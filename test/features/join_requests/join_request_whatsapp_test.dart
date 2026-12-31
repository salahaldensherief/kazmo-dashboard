import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/features/join_requests/presentation/widgets/join_request_whatsapp_dialog.dart';

void main() {
  test('normalizes Egyptian and international phone numbers for wa.me', () {
    expect(
      JoinRequestWhatsappDialog.normalizePhoneForWhatsapp('01012345678'),
      '201012345678',
    );
    expect(
      JoinRequestWhatsappDialog.normalizePhoneForWhatsapp('+20 101 234 5678'),
      '201012345678',
    );
    expect(
      JoinRequestWhatsappDialog.normalizePhoneForWhatsapp('00201012345678'),
      '201012345678',
    );
    expect(
      JoinRequestWhatsappDialog.normalizePhoneForWhatsapp('1012345678'),
      '201012345678',
    );
  });

  test('builds valid wa.me URI with encoded message text', () {
    final uri = JoinRequestWhatsappDialog.buildWhatsappUri(
      phone: '01012345678',
      message: 'Welcome to KAZMO',
    );
    expect(uri.scheme, 'https');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/201012345678');
    expect(uri.queryParameters['text'], 'Welcome to KAZMO');
  });
}
