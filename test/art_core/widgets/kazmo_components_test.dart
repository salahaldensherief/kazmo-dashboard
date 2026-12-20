import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';

Widget _wrap({
  required Widget child,
  required ThemeData theme,
  required TextDirection direction,
  required Size size,
}) {
  return ScreenUtilInit(
    designSize: size,
    builder: (context, _) => MaterialApp(
      theme: theme,
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
}

void main() {
  final configs = [
    (name: 'light AR 1440', theme: PlaySpotTheme.light, dir: TextDirection.rtl, size: const Size(1440, 900)),
    (name: 'dark AR 1440', theme: PlaySpotTheme.dark, dir: TextDirection.rtl, size: const Size(1440, 900)),
    (name: 'light EN 390', theme: PlaySpotTheme.light, dir: TextDirection.ltr, size: const Size(390, 844)),
    (name: 'dark EN 390', theme: PlaySpotTheme.dark, dir: TextDirection.ltr, size: const Size(390, 844)),
  ];

  for (final cfg in configs) {
    testWidgets('KAZMO Counter v3 primitives render without overflow (${cfg.name})', (tester) async {
      tester.view.physicalSize = cfg.size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          theme: cfg.theme,
          direction: cfg.dir,
          size: cfg.size,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const KazmoConnectionPill(
                status: KazmoConnectionStatus.online,
                label: 'متصل',
              ),
              const SizedBox(height: 12),
              KazmoPill(
                label: 'الكل',
                count: 9,
                selected: true,
                onTap: () {},
              ),
              const SizedBox(height: 12),
              const KazmoSectionHeader(
                title: 'يحتاج انتباه',
                count: 3,
                caption: 'مرتب حسب الأولوية',
              ),
              const SizedBox(height: 12),
              const KazmoMaskedValue(
                note: 'إغلاق أعمى · يُكشف بعد الإغلاق',
              ),
              const SizedBox(height: 12),
              const KazmoStepper(
                steps: [
                  KazmoStep(label: 'إنهاء الجلسة', status: KazmoStepStatus.completed),
                  KazmoStep(label: 'التحصيل', status: KazmoStepStatus.active),
                ],
              ),
              const SizedBox(height: 12),
              KazmoStationCard(
                title: 'Open Area 2 — PS5',
                stateLabel: 'متأخر',
                stateTone: KazmoTone.danger,
                kind: KazmoDeviceKind.console,
                platformLabel: 'PlayStation 5',
                openAreaLabel: 'منطقة مفتوحة',
                counterLabel: 'متأخر',
                counterValue: '00:18:14',
                counterSub: 'انتهى 11:38 م',
                customerName: 'هاني سمير',
                customerMeta: '2 لاعبين',
                dueLabel: 'غير مدفوع',
                amount: '285.00',
                currency: 'ج.م',
                manageLabel: 'إدارة الجلسة',
                collectLabel: 'تحصيل 285.00',
                onManage: () {},
                onCollect: () {},
              ),
              const SizedBox(height: 12),
              KazmoStationCard(
                title: 'Open Area 1 — PC',
                stateLabel: 'وقت مفتوح',
                stateTone: KazmoTone.success,
                kind: KazmoDeviceKind.pc,
                platformLabel: 'Gaming PC',
                openAreaLabel: 'منطقة مفتوحة',
                counterLabel: 'الوقت المنقضي',
                counterValue: '01:42:05',
                customerName: 'كريم علي',
                customerMeta: 'فردي',
                dueLabel: 'تقديري',
                amount: '120.00',
                currency: 'ج.م',
                manageLabel: 'إدارة الجلسة',
                collectLabel: 'تحصيل 120.00',
                collectDisabledReason: 'التحصيل محتاج وردية مفتوحة',
                onManage: () {},
              ),
              const SizedBox(height: 12),
              KazmoStationRow(
                title: 'غرفة 3 — PlayStation 5',
                kind: KazmoDeviceKind.console,
                platformLabel: 'PS5',
                stateLabel: 'قيد اللعب',
                stateTone: KazmoTone.accent,
                customerName: 'أحمد حسن',
                timeText: '00:45:12',
                amount: '330.00',
                currency: 'ج.م',
                manageLabel: 'إدارة',
                onManage: () {},
              ),
              const SizedBox(height: 12),
              const KazmoFreeTile(
                name: 'Open Area 5 — بلياردو',
                kind: KazmoDeviceKind.billiard,
                subtitle: 'متاح الآن',
              ),
            ],
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
