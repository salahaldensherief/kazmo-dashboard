import 'package:kazmo_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_history/shift_history_screen.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../support/local_translations_loader.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/widgets/quick_discount_section.dart';

class _Login extends Mock implements LoginCubit {}

class _Permissions extends Mock implements PermissionsCubit {}

class _Shift extends Mock implements ShiftCubit {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });
  Future<void> mount(
    WidgetTester tester,
    Widget page,
    String language,
    double scale,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        startLocale: Locale(language),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const LocalTranslationsLoader(),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(
              body: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: page,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'history filters and empty state remain reachable below shift totals',
    (tester) async {
      final login = _Login();
      when(() => login.state).thenReturn(
        const LoginState(
          user: UserEntity(
            id: 'u',
            email: 'owner@example.invalid',
            name: 'Owner',
            role: UserRole.owner,
            loungeId: 'branch',
          ),
        ),
      );
      when(() => login.stream).thenAnswer((_) => const Stream.empty());
      final access = _Permissions();
      when(() => access.state).thenReturn(
        const PermissionsState(
          status: PermissionsStatus.success,
          accessStatus: PermissionsStatus.success,
          userId: 'u',
          userRole: 'owner',
          loungeId: 'branch',
        ),
      );
      when(() => access.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => access.accessLoungeIdFor('u', fallbackLoungeId: 'branch'),
      ).thenReturn('branch');
      when(
        () => access.hasLoadedAccess('owner', 'u', 'branch'),
      ).thenReturn(true);
      when(
        () =>
            access.hasPermission('shifts_view', userRole: 'owner', userId: 'u'),
      ).thenReturn(true);
      final shifts = _Shift();
      when(() => shifts.state).thenReturn(ShiftState.initial());
      when(() => shifts.stream).thenAnswer(
        (_) => Stream.value(const ShiftState(status: ShiftStatus.closed)),
      );
      when(
        () => shifts.fetchShiftHistory(loungeId: 'branch'),
      ).thenAnswer((_) async {});
      await mount(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider<LoginCubit>.value(value: login),
            BlocProvider<PermissionsCubit>.value(value: access),
            BlocProvider<ShiftCubit>.value(value: shifts),
          ],
          child: const ShiftHistoryScreen(),
        ),
        'ar',
        1.6,
      );
      final empty = find.text(AppStrings.noShiftHistoryFound);
      await tester.scrollUntilVisible(
        empty,
        320,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(empty.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('English discount fields fit a narrow profile when expanded', (
    tester,
  ) async {
    final cash = TextEditingController(), transfer = TextEditingController();
    addTearDown(cash.dispose);
    addTearDown(transfer.dispose);
    await mount(
      tester,
      SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: QuickDiscountSection(
            lounge: null,
            vodafoneCashController: cash,
            instapayController: transfer,
          ),
        ),
      ),
      'en',
      1.2,
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.discountTitleEn), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
