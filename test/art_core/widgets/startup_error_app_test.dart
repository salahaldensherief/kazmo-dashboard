import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/art_core/widgets/startup_error_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/local_translations_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('renders missing Supabase config message in English', (
    tester,
  ) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        startLocale: const Locale('en'),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const LocalTranslationsLoader(),
        child: const StartupErrorApp(
          reason: StartupFailureReason.missingSupabaseConfig,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Configuration Required'), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
  });

  testWidgets('renders local guard message in Arabic', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        startLocale: const Locale('ar'),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const LocalTranslationsLoader(),
        child: const StartupErrorApp(
          reason: StartupFailureReason.localAcceptanceGuard,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مطلوب إعدادات تشغيل لوحة التحكم'), findsOneWidget);
    expect(find.textContaining('وضع التحقق المحلي'), findsOneWidget);
  });
}
