import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/widgets/shift_financial_summary_tab.dart';
import 'package:kazmo_dashboard/features/shifts/domain/entities/shift_entity.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/widgets/close_shift_dialog.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/widgets/shift_modal_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/local_translations_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  for (final size in [const Size(360, 740), const Size(1440, 900)]) {
    testWidgets(
      'shift header and blind close fit $size and reject invalid cash',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final confirmed = <double>[];
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('en'), Locale('ar')],
            startLocale: size.width < 600
                ? const Locale('ar')
                : const Locale('en'),
            saveLocale: false,
            path: 'assets/translations',
            assetLoader: const LocalTranslationsLoader(),
            child: ScreenUtilInit(
              designSize: size.width < 600
                  ? const Size(390, 844)
                  : const Size(1440, 900),
              builder: (context, _) => MaterialApp(
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: Scaffold(
                  body: Builder(
                    builder: (context) => Column(
                      children: [
                        ShiftModalHeader(
                          shift: ShiftEntity(
                            id: '12345678-aaaa-bbbb-cccc-123456789abc',
                            cashierId: 'staff',
                            startingCash: 0,
                            status: 'closed',
                            startTime: DateTime(2026),
                            cashierName: 'A long cashier display name',
                          ),
                        ),
                        Expanded(
                          child: ShiftFinancialSummaryTab(
                            shift: ShiftEntity(
                              id: 'test',
                              cashierId: 'staff',
                              startingCash: 1250000.50,
                              status: 'open',
                              startTime: DateTime(2026),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.lock),
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (_) => CloseShiftDialog(
                              onConfirm: (amount, _) => confirmed.add(amount),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byIcon(Icons.lock));
        await tester.pumpAndSettle();
        expect(confirmed, isEmpty);
        final submit = find.byWidgetPredicate(
          (w) => w is AppButton && w.variant == AppButtonVariant.danger,
        );
        expect(submit, findsOneWidget);
        for (final input in ['-1', 'NaN', '123.50']) {
          await tester.enterText(find.byType(EditableText).first, input);
          await tester.ensureVisible(submit);
          await tester.tap(submit);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        expect(confirmed, [123.50]);
      },
    );
  }
}
