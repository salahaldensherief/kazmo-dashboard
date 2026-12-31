import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kazmo_dashboard/features/pricing/domain/entities/pricing_rule_entity.dart';
import 'package:kazmo_dashboard/features/pricing/presentation/pricing_state.dart';
import 'package:kazmo_dashboard/features/pricing/presentation/widgets/pricing_grouped_rules_list.dart';
import '../../../support/local_translations_loader.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  for (final lang in ['ar', 'en']) {
    for (final size in [const Size(360, 740), const Size(1440, 900)]) {
      testWidgets('long pricing names retain actions $lang $size', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final rule = PricingRuleEntity(
          id: 'rule',
          loungeId: 'B',
          nameAr: 'سعر الغرفة ' * 7,
          nameEn: 'Extended room pricing ' * 5,
          startTime: '10:00',
          endTime: '15:00',
          createdAt: DateTime(2026),
        );
        PricingRuleEntity? edited;
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('ar'), Locale('en')],
            startLocale: Locale(lang),
            saveLocale: false,
            path: 'assets/translations',
            assetLoader: const LocalTranslationsLoader(),
            child: ScreenUtilInit(
              designSize: size,
              builder: (context, _) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: Scaffold(
                  body: PricingGroupedRulesList(
                    rules: [rule],
                    groupBy: PricingGroupBy.lounge,
                    onEdit: (r) => edited = r,
                    onDelete: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text(lang == 'ar' ? rule.nameAr : rule.nameEn),
          findsOneWidget,
        );
        await tester.tap(find.byIcon(Icons.edit_outlined));
        expect(edited, rule);
      });
    }
  }
}
