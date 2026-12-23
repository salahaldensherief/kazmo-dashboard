import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';

void main() {
  Widget wrap(Widget child, {Brightness brightness = Brightness.light}) {
    final tokens = brightness == Brightness.dark
        ? AppColorTokens.dark
        : AppColorTokens.light;
    return MaterialApp(
      theme: ThemeData(brightness: brightness, extensions: [tokens]),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('disabled primary button in light mode uses muted foreground', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const AppButton(
          text: 'Save',
          variant: AppButtonVariant.primary,
          icon: Icons.save,
          onPressed: null,
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Save'));
    final icon = tester.widget<Icon>(find.byIcon(Icons.save));
    expect(text.style?.color, AppColorTokens.light.inkMuted);
    expect(icon.color, AppColorTokens.light.inkMuted);
    expect(text.style?.color, isNot(AppColorTokens.light.onAccent));
  });

  testWidgets('disabled button respects custom disabledForegroundColor', (
    tester,
  ) async {
    const customDisabled = Color(0xFF334155);
    await tester.pumpWidget(
      wrap(
        const AppButton(
          text: 'Submit',
          variant: AppButtonVariant.gradient,
          disabledForegroundColor: customDisabled,
          onPressed: null,
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Submit'));
    expect(text.style?.color, customDisabled);
  });

  testWidgets('loading button uses muted foreground for progress indicator', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        AppButton(
          text: 'Approve',
          variant: AppButtonVariant.primary,
          isLoading: true,
          onPressed: () {},
        ),
      ),
    );

    final indicator = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(indicator.color, AppColorTokens.light.inkMuted);
  });
}
