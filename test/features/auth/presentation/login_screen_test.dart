import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_screen.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import '../../../support/local_translations_loader.dart';

class _MockLoginCubit extends Mock implements LoginCubit {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  late _MockLoginCubit loginCubit;

  setUp(() {
    loginCubit = _MockLoginCubit();
    when(() => loginCubit.state).thenReturn(const LoginState());
    when(() => loginCubit.stream).thenAnswer((_) => const Stream.empty());
  });

  Future<void> pumpLogin(
    WidgetTester tester, {
    required Size size,
    required Locale locale,
    required Brightness brightness,
    VoidCallback? onJoinTapped,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: RouterKeys.login,
      routes: [
        GoRoute(
          path: RouterKeys.login,
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: RouterKeys.join,
          builder: (_, __) {
            onJoinTapped?.call();
            return const Scaffold(body: Text('JOIN_PAGE'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);

    final tokens = brightness == Brightness.dark
        ? AppColorTokens.dark
        : AppColorTokens.light;

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        startLocale: locale,
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const LocalTranslationsLoader(),
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: size,
            builder: (_, __) => BlocProvider<LoginCubit>.value(
              value: loginCubit,
              child: MaterialApp.router(
                routerConfig: router,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                theme: ThemeData(brightness: brightness, extensions: [tokens]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('desktop 1440 EN light renders split-pane and join CTA', (
    tester,
  ) async {
    var joined = false;
    await pumpLogin(
      tester,
      size: const Size(1440, 900),
      locale: const Locale('en'),
      brightness: Brightness.light,
      onJoinTapped: () => joined = true,
    );

    expect(find.text('login_hero_title'.tr()), findsOneWidget);
    expect(find.text('login_card_title'.tr()), findsOneWidget);
    expect(find.text('login_security_note'.tr()), findsOneWidget);
    expect(find.text('join_kazmo_cta'.tr()), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('join_kazmo_cta'.tr()));
    await tester.pumpAndSettle();
    expect(joined, isTrue);
  });

  testWidgets('desktop 1440 AR dark renders split-pane without overflow', (
    tester,
  ) async {
    await pumpLogin(
      tester,
      size: const Size(1440, 900),
      locale: const Locale('ar'),
      brightness: Brightness.dark,
    );

    expect(find.text('login_hero_title'.tr()), findsOneWidget);
    expect(find.text('login_card_title'.tr()), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile 390 EN light hides brand pane and fits cleanly', (
    tester,
  ) async {
    await pumpLogin(
      tester,
      size: const Size(390, 844),
      locale: const Locale('en'),
      brightness: Brightness.light,
    );

    expect(find.text('login_hero_title'.tr()), findsNothing);
    expect(find.text('login_mobile_subtitle'.tr()), findsOneWidget);
    expect(find.text('login_card_title'.tr()), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
