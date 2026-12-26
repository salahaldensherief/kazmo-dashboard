import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/pending_refunds_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/local_translations_loader.dart';

Map<String, dynamic> items(String branch) => {
  'items': [
    {
      'id': branch,
      'lounge_id': branch,
      'customer_name': 'Customer $branch',
      'amount': 10,
    },
  ],
};

Widget app(Widget panel) => EasyLocalization(
  supportedLocales: const [Locale('en'), Locale('ar')],
  startLocale: const Locale('en'),
  saveLocale: false,
  path: 'assets/translations',
  assetLoader: const LocalTranslationsLoader(),
  child: Builder(
    builder: (context) => MaterialApp(
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      home: Scaffold(body: panel),
    ),
  ),
);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  testWidgets('late branch response cannot replace current refunds', (
    tester,
  ) async {
    final old = Completer<dynamic>();
    final branch = ValueNotifier('A');
    await tester.pumpWidget(
      app(
        ValueListenableBuilder<String>(
          valueListenable: branch,
          builder: (_, value, child) => PendingRefundsPanel(
            loungeId: value,
            rpc: (name, params) async =>
                value == 'A' ? old.future : items(value),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    branch.value = 'B';
    await tester.pumpAndSettle();
    old.complete(items('A'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Customer B'), findsOneWidget);
    expect(find.textContaining('Customer A'), findsNothing);
    branch.value = '';
    await tester.pumpAndSettle();
    expect(find.textContaining('Customer B'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    branch.dispose();
  });
  testWidgets('lost response requires a read before another action', (
    tester,
  ) async {
    var writes = 0;
    await tester.pumpWidget(
      app(
        PendingRefundsPanel(
          loungeId: 'A',
          rpc: (name, params) async {
            if (name == 'respond_to_refund_request') {
              writes++;
              throw TimeoutException('fixture');
            }
            return items('A');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, returned'));
    await tester.pumpAndSettle();
    expect(find.text('Refresh refunds'), findsOneWidget);
    expect(find.text('Yes, returned'), findsNothing);
    await tester.tap(find.text('Refresh refunds'));
    await tester.pumpAndSettle();
    expect(find.text('Yes, returned'), findsOneWidget);
    expect(writes, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
