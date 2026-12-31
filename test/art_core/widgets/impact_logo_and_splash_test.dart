import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/logo/impact_painter.dart';
import 'package:kazmo_dashboard/art_core/widgets/logo/logo_widget.dart';
import 'package:kazmo_dashboard/features/splash/presentation/splash_screen.dart';

ThemeData _theme(bool dark) =>
    (dark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true))
        .copyWith(
          extensions: [dark ? AppColorTokens.dark : AppColorTokens.light],
        );

void main() {
  for (final rtl in [false, true]) {
    for (final dark in [false, true]) {
      testWidgets(
        'Dashboard ImpactReveal renders KAZMO->KO cleanly rtl=$rtl dark=$dark',
        (tester) async {
          await tester.binding.setSurfaceSize(const Size(360, 740));
          addTearDown(() => tester.binding.setSurfaceSize(null));
          for (final step in [
            (0.0, false),
            (0.5, false),
            (1.0, false),
            (0.0, true),
          ]) {
            await tester.pumpWidget(
              MaterialApp(
                theme: _theme(dark),
                home: MediaQuery(
                  data: MediaQueryData(disableAnimations: step.$2),
                  child: Directionality(
                    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                    child: Scaffold(
                      body: Center(
                        child: ImpactReveal(
                          animation: AlwaysStoppedAnimation(step.$1),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            final painted = find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is ImpactPainter,
            );
            expect(painted, findsOneWidget);
            final painter =
                tester.widget<CustomPaint>(painted).painter! as ImpactPainter;
            expect(painter.progress, step.$2 ? 1.0 : step.$1);
            expect(tester.takeException(), isNull);
          }
        },
      );
    }
  }

  testWidgets('LogoWidget with showMark keeps IMPACT mark left of KAZMO in RTL', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(true),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(
              child: LogoWidget(
                fontSize: 24,
                color: AppColorTokens.dark.ink,
                showMark: true,
              ),
            ),
          ),
        ),
      ),
    );
    final mark = find.byKey(const ValueKey('kazmo-logo-mark'));
    final word = find.text('KAZMO');
    expect(mark, findsOneWidget);
    expect(word, findsOneWidget);
    expect(tester.getTopLeft(mark).dx, lessThan(tester.getTopLeft(word).dx));
  });

  testWidgets('Dashboard SplashScreen plays ImpactReveal without error', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: _theme(true), home: const SplashScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.byType(ImpactReveal), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
