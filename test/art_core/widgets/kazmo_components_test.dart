import '../../support/kazmo_fonts.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadKazmoFonts);
  testWidgets(
    'segmented control supports unconstrained toolbar and accessible selection',
    (tester) async {
      int selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                KazmoSegmentedControl<int>(
                  items: const [
                    KazmoSegmentItem(value: 0, label: 'Grid'),
                    KazmoSegmentItem(value: 1, label: 'Table'),
                  ],
                  selectedValue: selected,
                  onChanged: (v) => selected = v,
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(InkWell).first).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSemantics(find.text('Grid')).flagsCollection.isSelected.name,
        'isTrue',
      );
      await tester.tap(find.text('Table'));
      expect(selected, 1);
    },
  );
  final configs = [
    for (final width in [390.0, 1024.0, 1440.0])
      for (final dir in TextDirection.values)
        for (final theme in [PlaySpotTheme.light, PlaySpotTheme.dark])
          (
            name: '$width $dir ${theme.brightness}',
            theme: theme,
            dir: dir,
            size: Size(width, 900),
          ),
  ];

  for (final cfg in configs) {
    testWidgets(
      'KAZMO Counter v3 primitives render without overflow (${cfg.name})',
      (tester) async {
        final ar = cfg.dir == TextDirection.rtl;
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
                KazmoConnectionPill(
                  status: KazmoConnectionStatus.online,
                  label: ar ? 'متصل' : 'Online',
                ),
                const SizedBox(height: 12),
                KazmoPill(
                  label: ar ? 'الكل' : 'All',
                  count: 9,
                  selected: true,
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                KazmoSectionHeader(
                  title: ar ? 'يحتاج انتباه' : 'Needs attention',
                  count: 3,
                  caption: ar ? 'مرتب حسب الأولوية' : 'By priority',
                ),
                const SizedBox(height: 12),
                KazmoMaskedValue(
                  note: ar
                      ? 'إغلاق أعمى · يُكشف بعد الإغلاق'
                      : 'Blind close · Revealed after closing',
                ),
                const SizedBox(height: 12),
                KazmoStepper(
                  steps: [
                    KazmoStep(
                      label: ar ? 'إنهاء الجلسة' : 'End session',
                      status: KazmoStepStatus.completed,
                    ),
                    KazmoStep(
                      label: ar ? 'التحصيل' : 'Collect',
                      status: KazmoStepStatus.active,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                KazmoStationCard(
                  title: 'Open Area 2 — PS5',
                  stateLabel: ar ? 'متأخر' : 'Overtime',
                  stateTone: KazmoTone.danger,
                  kind: KazmoDeviceKind.console,
                  platformLabel: 'PlayStation 5',
                  openAreaLabel: ar ? 'منطقة مفتوحة' : 'Open area',
                  counterLabel: ar ? 'متأخر' : 'Overtime',
                  counterValue: '00:18:14',
                  counterSub: ar ? 'انتهى 11:38 م' : 'Ended 11:38 PM',
                  customerName: ar ? 'هاني سمير' : 'Hany Samir',
                  customerMeta: ar ? '2 لاعبين' : '2 players',
                  dueLabel: ar ? 'غير مدفوع' : 'Unpaid',
                  amount: '285.00',
                  currency: ar ? 'ج.م' : 'EGP',
                  manageLabel: ar ? 'إدارة الجلسة' : 'Manage session',
                  collectLabel: ar ? 'تحصيل 285.00' : 'Collect 285.00',
                  onManage: () {},
                  onCollect: () {},
                ),
                const SizedBox(height: 12),
                KazmoStationCard(
                  title: 'Open Area 1 — PC',
                  stateLabel: ar ? 'وقت مفتوح' : 'Open time',
                  stateTone: KazmoTone.success,
                  kind: KazmoDeviceKind.pc,
                  platformLabel: 'Gaming PC',
                  openAreaLabel: ar ? 'منطقة مفتوحة' : 'Open area',
                  counterLabel: ar ? 'الوقت المنقضي' : 'Elapsed time',
                  counterValue: '01:42:05',
                  customerName: ar ? 'كريم علي' : 'Karim Ali',
                  customerMeta: ar ? 'فردي' : 'Single',
                  dueLabel: ar ? 'تقديري' : 'Estimated',
                  amount: '120.00',
                  currency: ar ? 'ج.م' : 'EGP',
                  manageLabel: ar ? 'إدارة الجلسة' : 'Manage session',
                  collectLabel: ar ? 'تحصيل 120.00' : 'Collect 120.00',
                  collectDisabledReason: ar
                      ? 'التحصيل محتاج وردية مفتوحة'
                      : 'Open a shift to collect payment',
                  onManage: () {},
                ),
                const SizedBox(height: 12),
                KazmoStationRow(
                  title: ar
                      ? 'غرفة 3 — PlayStation 5'
                      : 'Room 3 — PlayStation 5',
                  kind: KazmoDeviceKind.console,
                  platformLabel: 'PS5',
                  stateLabel: ar ? 'قيد اللعب' : 'Playing',
                  stateTone: KazmoTone.accent,
                  customerName: ar ? 'أحمد حسن' : 'Ahmed Hassan',
                  timeText: '00:45:12',
                  amount: '330.00',
                  currency: ar ? 'ج.م' : 'EGP',
                  manageLabel: ar ? 'إدارة' : 'Manage',
                  onManage: () {},
                ),
                const SizedBox(height: 12),
                KazmoFreeTile(
                  name: ar
                      ? 'Open Area 5 — بلياردو'
                      : 'Open Area 5 — Billiards',
                  kind: KazmoDeviceKind.billiard,
                  subtitle: ar ? 'متاح الآن' : 'Available now',
                ),
              ],
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
