import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/kyc/presentation/pages/kyc_pending_page.dart';
import 'package:play_spot_dashboard/features/lounges/domain/entities/lounge.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/local_translations_loader.dart';

class _MockLoginCubit extends Mock implements LoginCubit {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await (FontLoader('IBMPlexSansArabic')..addFont(
          rootBundle.load(
            'assets/fonts/IBMPlexSansArabic/IBMPlexSansArabic-Regular.ttf',
          ),
        ))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  const owner = UserEntity(
    id: 'owner-1',
    email: 'owner@example.invalid',
    name: 'Test Owner',
    role: UserRole.owner,
    loungeId: 'lounge-1',
    isSetupCompleted: true,
  );

  const unassignedStaff = UserEntity(
    id: 'staff-1',
    email: 'staff@example.invalid',
    name: 'Test Staff',
    role: UserRole.staff,
    loungeId: null,
  );

  Lounge makeLounge(String status) => Lounge(
    id: 'lounge-1',
    name: 'KAZMO Arena',
    imageUrl: '',
    opensAt: '10:00',
    closesAt: '02:00',
    status: status,
    isActive: false,
    isOpen: false,
  );

  Future<void> pumpPending(
    WidgetTester tester, {
    required LoginCubit login,
    required Locale locale,
    required Brightness brightness,
    required double width,
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tokens = brightness == Brightness.dark
        ? AppColorTokens.dark
        : AppColorTokens.light;
    final baseTheme = brightness == Brightness.dark
        ? ThemeData.dark()
        : ThemeData.light();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        startLocale: locale,
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const LocalTranslationsLoader(),
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: baseTheme.copyWith(extensions: [tokens]),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child ?? const SizedBox.shrink(),
            ),
            home: BlocProvider<LoginCubit>.value(
              value: login,
              child: const KycPendingPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final scenarios = <(String, LoginState)>[
    (
      'pending',
      LoginState(
        status: LoginStatus.authenticated,
        user: owner,
        userLounge: makeLounge('pending'),
      ),
    ),
    (
      'rejected',
      LoginState(
        status: LoginStatus.authenticated,
        user: owner,
        userLounge: makeLounge('rejected'),
      ),
    ),
    (
      'unassigned',
      const LoginState(
        status: LoginStatus.authenticated,
        user: unassignedStaff,
      ),
    ),
    (
      'unavailable',
      const LoginState(status: LoginStatus.authenticated, user: owner),
    ),
    (
      'disabled',
      LoginState(
        status: LoginStatus.authenticated,
        user: owner,
        userLounge: makeLounge('suspended'),
      ),
    ),
  ];

  for (final (name, state) in scenarios) {
    for (final lang in ['ar', 'en']) {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        for (final width in [360.0, 1440.0]) {
          final scale = width == 360.0 ? 1.6 : 1.0;
          testWidgets(
            'KycPendingPage $name $lang ${brightness.name} ${width.toInt()}px scale $scale',
            (tester) async {
              final login = _MockLoginCubit();
              when(() => login.state).thenReturn(state);
              when(() => login.stream).thenAnswer((_) => const Stream.empty());
              when(() => login.checkInitialAuth()).thenAnswer((_) async {});
              when(() => login.logout()).thenAnswer((_) async {});

              await pumpPending(
                tester,
                login: login,
                locale: Locale(lang),
                brightness: brightness,
                width: width,
                textScale: scale,
              );

              expect(tester.takeException(), isNull);
              expect(
                Directionality.of(tester.element(find.byType(KycPendingPage))),
                lang == 'ar' ? ui.TextDirection.rtl : ui.TextDirection.ltr,
              );
              expect(find.byType(AppButton), findsNWidgets(2));
              expect(find.textContaining('kyc_pending.'), findsNothing);
              if (name == 'pending' ||
                  name == 'rejected' ||
                  name == 'disabled') {
                expect(find.text('KAZMO Arena'), findsOneWidget);
              }
            },
          );
        }
      }
    }
  }

  testWidgets(
    'KycPendingPage wires refresh and logout and disables refresh while busy',
    (tester) async {
      final controller = StreamController<LoginState>.broadcast();
      addTearDown(controller.close);

      final initialState = LoginState(
        status: LoginStatus.authenticated,
        user: owner,
        userLounge: makeLounge('pending'),
      );
      final busyState = LoginState(
        status: LoginStatus.checking,
        user: owner,
        userLounge: makeLounge('pending'),
      );

      final login = _MockLoginCubit();
      when(() => login.state).thenReturn(initialState);
      when(() => login.stream).thenAnswer((_) => controller.stream);
      when(() => login.checkInitialAuth()).thenAnswer((_) async {});
      when(() => login.logout()).thenAnswer((_) async {});

      await pumpPending(
        tester,
        login: login,
        locale: const Locale('en'),
        brightness: Brightness.dark,
        width: 1440,
      );

      final buttons = tester.widgetList<AppButton>(find.byType(AppButton));
      final refreshButton = buttons.first;
      final logoutButton = buttons.last;
      expect(refreshButton.isLoading, isFalse);
      refreshButton.onPressed?.call();
      logoutButton.onPressed?.call();
      verify(() => login.checkInitialAuth()).called(1);
      verify(() => login.logout()).called(1);

      when(() => login.state).thenReturn(busyState);
      controller.add(busyState);
      await tester.pump();
      await tester.pump();
      final busyRefresh = tester
          .widgetList<AppButton>(find.byType(AppButton))
          .first;
      expect(busyRefresh.isLoading, isTrue);
      expect(busyRefresh.onPressed, isNull);
    },
  );
}
