import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/layouts/shell/shell_route_resolver.dart';
import 'package:play_spot_dashboard/art_core/layouts/sidebar/sidebar_navigation_items.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import '../../support/local_translations_loader.dart';

class _MockLoginCubit extends Mock implements LoginCubit {}

class _MockPermissionsCubit extends Mock implements PermissionsCubit {}

UserEntity _user(UserRole role) => UserEntity(
  id: 'u1',
  email: 'user@kazmo.test',
  name: 'Test User',
  role: role,
  loungeId: 'l1',
  isSetupCompleted: true,
);

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  late _MockLoginCubit loginCubit;
  late _MockPermissionsCubit permissionsCubit;

  setUp(() {
    loginCubit = _MockLoginCubit();
    permissionsCubit = _MockPermissionsCubit();
    when(() => loginCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => permissionsCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => permissionsCubit.state).thenReturn(
      const PermissionsState(
        status: PermissionsStatus.success,
        accessStatus: PermissionsStatus.success,
      ),
    );
    when(
      () => permissionsCubit.hasPermission(
        any(),
        userRole: any(named: 'userRole'),
        userId: any(named: 'userId'),
      ),
    ).thenReturn(false);
  });

  Future<void> pumpSidebar(
    WidgetTester tester, {
    required UserEntity user,
    required String activeRoute,
    Set<String> granted = const {},
    void Function(String)? onNavigate,
  }) async {
    when(
      () => loginCubit.state,
    ).thenReturn(LoginState(status: LoginStatus.authenticated, user: user));
    when(
      () => permissionsCubit.hasPermission(
        any(),
        userRole: any(named: 'userRole'),
        userId: any(named: 'userId'),
      ),
    ).thenAnswer((inv) => granted.contains(inv.positionalArguments.first));

    final routes = [
      '/',
      RouterKeys.superAdminDashboard,
      RouterKeys.superAdminLounges,
      RouterKeys.superAdminUsers,
      RouterKeys.superAdminCategories,
      RouterKeys.superAdminMarketing,
      RouterKeys.superAdminPayouts,
      RouterKeys.superAdminKyc,
      RouterKeys.superAdminLoyalty,
      RouterKeys.superAdminTournaments,
      RouterKeys.superAdminSupportSettings,
      RouterKeys.superAdminPolicies,
      RouterKeys.superAdminFaqs,
      RouterKeys.superAdminTickets,
      RouterKeys.superAdminSystemSettings,
      RouterKeys.loungeAdminDashboard,
      RouterKeys.loungeAdminLiveOps,
      RouterKeys.loungeAdminRooms,
      RouterKeys.loungeAdminExtras,
      RouterKeys.loungeAdminReviews,
      RouterKeys.loungeAdminMarketing,
      RouterKeys.loungeAdminTournaments,
      RouterKeys.loungeAdminStaff,
      RouterKeys.loungeAdminShifts,
      RouterKeys.loungeAdminPricing,
      RouterKeys.loungeAdminPayouts,
      RouterKeys.loungeAdminReports,
      RouterKeys.loungeAdminAudit,
      RouterKeys.loungeAdminProfile,
      RouterKeys.loungeAdminKnowledge,
      RouterKeys.loungeAdminSupport,
      RouterKeys.profile,
    ];

    final router = GoRouter(
      initialLocation: activeRoute,
      routes: [
        for (final path in routes)
          GoRoute(
            path: path,
            builder: (context, state) {
              onNavigate?.call(state.matchedLocation);
              return Scaffold(
                body: SingleChildScrollView(
                  child: SidebarNavigationItems(
                    isSuperAdmin: user.isSuperAdmin,
                    user: user,
                    activeRoute: state.matchedLocation,
                  ),
                ),
              );
            },
          ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        startLocale: const Locale('en'),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const LocalTranslationsLoader(),
        child: Builder(
          builder: (context) => BlocProvider<LoginCubit>.value(
            value: loginCubit,
            child: BlocProvider<PermissionsCubit>.value(
              value: permissionsCubit,
              child: MaterialApp.router(
                routerConfig: router,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('super admin sidebar exposes users, categories, and marketing', (
    tester,
  ) async {
    final visited = <String>[];
    await pumpSidebar(
      tester,
      user: _user(UserRole.superAdmin),
      activeRoute: RouterKeys.superAdminDashboard,
      onNavigate: visited.add,
    );

    expect(find.text(AppStrings.loungeAdministrators), findsOneWidget);
    expect(find.text(AppStrings.categories), findsOneWidget);
    expect(find.text(AppStrings.marketing), findsOneWidget);

    await tester.tap(find.text(AppStrings.loungeAdministrators));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.categories));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.marketing));
    await tester.pumpAndSettle();

    expect(visited, contains(RouterKeys.superAdminUsers));
    expect(visited, contains(RouterKeys.superAdminCategories));
    expect(visited, contains(RouterKeys.superAdminMarketing));
  });

  testWidgets('lounge owner sidebar exposes pricing and payouts', (
    tester,
  ) async {
    final visited = <String>[];
    await pumpSidebar(
      tester,
      user: _user(UserRole.owner),
      activeRoute: RouterKeys.loungeAdminDashboard,
      granted: const {'financials_view'},
      onNavigate: visited.add,
    );

    expect(find.text(AppStrings.pricingEngineTitle), findsOneWidget);
    expect(find.text(AppStrings.myPayouts), findsOneWidget);

    await tester.tap(find.text(AppStrings.pricingEngineTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.myPayouts));
    await tester.pumpAndSettle();

    expect(visited, contains(RouterKeys.loungeAdminPricing));
    expect(visited, contains(RouterKeys.loungeAdminPayouts));
  });

  testWidgets(
    'cashier without pricing or financial permissions does not see pricing or payouts',
    (tester) async {
      await pumpSidebar(
        tester,
        user: _user(UserRole.cashier),
        activeRoute: RouterKeys.loungeAdminDashboard,
      );

      expect(find.text(AppStrings.pricingEngineTitle), findsNothing);
      expect(find.text(AppStrings.myPayouts), findsNothing);
    },
  );

  testWidgets('staff with pricing.manage sees pricing route only', (
    tester,
  ) async {
    await pumpSidebar(
      tester,
      user: _user(UserRole.cashier),
      activeRoute: RouterKeys.loungeAdminDashboard,
      granted: const {'pricing.manage'},
    );

    expect(find.text(AppStrings.pricingEngineTitle), findsOneWidget);
    expect(find.text(AppStrings.myPayouts), findsNothing);
  });

  test('ShellRouteResolver resolves lounge pricing and audit routes', () {
    final pricing = ShellRouteResolver.resolve(
      location: RouterKeys.loungeAdminPricing,
      isSuperAdmin: false,
    );
    expect(pricing.activeRoute, RouterKeys.loungeAdminPricing);
    expect(pricing.title, AppStrings.pricingEngineTitle);

    final audit = ShellRouteResolver.resolve(
      location: RouterKeys.loungeAdminAudit,
      isSuperAdmin: false,
    );
    expect(audit.activeRoute, RouterKeys.loungeAdminAudit);
    expect(audit.title, AppStrings.auditLogs);
  });
}
