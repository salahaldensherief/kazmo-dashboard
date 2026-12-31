import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_page_header.dart';

void main() {
  for (final rtl in [true, false]) {
    for (final width in [300.0, 720.0, 1200.0]) {
      testWidgets('header and table adapt at $width rtl=$rtl', (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final title = rtl ? 'إدارة الموظفين' : 'Staff management';
        final label = rtl ? 'رقم الحجز' : 'Booking number';
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              brightness: rtl ? Brightness.dark : Brightness.light,
            ),
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 1000),
                  textScaler: TextScaler.linear(width == 300 ? 1.6 : 1),
                ),
                child: Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: Column(
                    children: [
                      KazmoPageHeader(
                        title: title,
                        subtitle: rtl ? 'تفاصيل الفرع' : 'Branch details',
                        actions: const [Icon(Icons.refresh), Icon(Icons.add)],
                      ),
                      DataTableWidget(
                        columns: ['Name', label],
                        rows: const [
                          DataRow(
                            cells: [
                              DataCell(Text('Ada')),
                              DataCell(Text('12345678')),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final heading = tester.getRect(find.text(title));
        final action = tester.getRect(find.byIcon(Icons.add));
        if (width < 760) {
          expect(action.top, greaterThan(heading.bottom));
        } else {
          expect(
            rtl ? action.right < heading.left : action.left > heading.right,
            isTrue,
          );
        }
        if (width == 300) {
          expect(
            tester.getTopLeft(find.text('12345678')).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(find.text(label)).dy),
          );
        }
      });
    }
  }
}
