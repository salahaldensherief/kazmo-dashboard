import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/widgets/room_open_time_section.dart';
import '../../support/local_translations_loader.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets(
    'open time surcharge percentage shows live effective rate preview',
    (tester) async {
      final singleCtrl = TextEditingController(text: '100');
      final multiCtrl = TextEditingController(text: '140');
      final pctCtrl = TextEditingController(text: '25');
      final customCtrl = TextEditingController();
      final minCtrl = TextEditingController(text: '30');
      addTearDown(() {
        singleCtrl.dispose();
        multiCtrl.dispose();
        pctCtrl.dispose();
        customCtrl.dispose();
        minCtrl.dispose();
      });

      String mode = 'hourly_plus_percentage';
      bool enabled = true;
      int rounding = 15;

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          startLocale: const Locale('en'),
          saveLocale: false,
          path: 'assets/translations',
          assetLoader: const LocalTranslationsLoader(),
          child: Builder(
            builder: (context) => ScreenUtilInit(
              designSize: const Size(1280, 900),
              builder: (_, _) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                theme: ThemeData(extensions: const [AppColorTokens.light]),
                home: StatefulBuilder(
                  builder: (context, setState) => Scaffold(
                    body: SingleChildScrollView(
                      child: RoomOpenTimeSection(
                        enabled: enabled,
                        onEnabledChanged: (v) => setState(() => enabled = v),
                        pricingMode: mode,
                        onPricingModeChanged: (m) => setState(() => mode = m),
                        surchargePercentController: pctCtrl,
                        customRateController: customCtrl,
                        minMinutesController: minCtrl,
                        roundingMinutes: rounding,
                        onRoundingMinutesChanged: (v) =>
                            setState(() => rounding = v),
                        hourlyRateSingleController: singleCtrl,
                        hourlyRateMultiController: multiCtrl,
                        supportsMultiRate: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('125.00'), findsOneWidget);
      expect(find.textContaining('175.00'), findsOneWidget);

      pctCtrl.text = '10';
      await tester.pump();
      expect(find.textContaining('110.00'), findsOneWidget);
      expect(find.textContaining('154.00'), findsOneWidget);
    },
  );
}
