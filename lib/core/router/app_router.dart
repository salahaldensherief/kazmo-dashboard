import 'package:flutter/material.dart';
import 'access_loading_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/di/provider_scope.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_shell.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/core/di/di.dart';
import 'package:kazmo_dashboard/core/router/go_router_refresh_stream.dart';
import 'package:kazmo_dashboard/core/utils/web_splash.dart';
import 'package:kazmo_dashboard/core/router/lounge_admin_routes.dart';
import 'package:kazmo_dashboard/core/router/router_guards.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/core/router/super_admin_routes.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/dashboard_cubit.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/lounge_stats_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_screen.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/categories/presentation/categories/category_cubit.dart';
import 'package:kazmo_dashboard/features/kyc/presentation/cubit/kyc_cubit.dart';
import 'package:kazmo_dashboard/features/kyc/presentation/pages/kyc_pending_page.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/cubit/extras_cubit.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/cubit/lounge_cubit.dart';
import 'package:kazmo_dashboard/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:kazmo_dashboard/features/onboarding/presentation/pages/lounge_setup_page.dart'
    as onboarding;
import 'package:kazmo_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/reviews/presentation/reviews_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/system/presentation/cubit/app_status_cubit.dart';
import 'package:kazmo_dashboard/features/canteen/presentation/canteen_cubit.dart';
import 'package:kazmo_dashboard/features/join_requests/presentation/join_request_cubit.dart';
import 'package:kazmo_dashboard/features/join_requests/presentation/public_join_request_screen.dart';

class AppRouter {
  final LoginCubit authCubit;

  AppRouter(this.authCubit);

  late final router = GoRouter(
    initialLocation: RouterKeys.root,
    refreshListenable: GoRouterRefreshStream(
      authCubit.stream,
      additionalStreams: [sl<PermissionsCubit>().stream],
    ),
    redirect: (context, state) => RouterGuards.redirect(
      context,
      state,
      authCubit,
      permissionCubit: sl<PermissionsCubit>(),
    ),
    routes: [
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) {
          return BlocProvider<LoginCubit>.value(
            value: authCubit,
            child: BlocBuilder<LoginCubit, LoginState>(
              buildWhen: (previous, current) =>
                  previous.status != current.status,
              builder: (context, authState) {
                if (authState.status == LoginStatus.initial ||
                    authState.status == LoginStatus.checking) {
                  return Scaffold(
                    backgroundColor: AppColorTokens.of(context).canvas,
                  );
                }
                hideWebSplash();
                return child;
              },
            ),
          );
        },
        routes: [
          GoRoute(
            path: RouterKeys.root,
            pageBuilder: (context, state) => NoTransitionPage(
              child: Scaffold(
                backgroundColor: AppColorTokens.of(context).canvas,
              ),
            ),
          ),
          GoRoute(
            path: RouterKeys.accessLoading,
            pageBuilder: (context, state) => NoTransitionPage(
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<LoginCubit>.value(value: authCubit),
                  BlocProvider<PermissionsCubit>.value(
                    value: sl<PermissionsCubit>(),
                  ),
                ],
                child: const AccessLoadingPage(),
              ),
            ),
          ),
          GoRoute(
            path: RouterKeys.login,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: LoginScreen()),
          ),
          GoRoute(
            path: RouterKeys.join,
            pageBuilder: (context, state) => NoTransitionPage(
              child: BlocProvider(
                create: (_) => sl<JoinRequestCubit>(),
                child: const PublicJoinRequestScreen(),
              ),
            ),
          ),
          GoRoute(
            path: RouterKeys.loungeOnboarding,
            pageBuilder: (context, state) => NoTransitionPage(
              child: MultiBlocProviderScope(
                providers: [
                  BlocProvider(create: (_) => sl<OnboardingCubit>()),
                  BlocProvider(create: (_) => sl<CategoryCubit>()),
                  BlocProvider(create: (_) => sl<RoomCubit>()),
                  BlocProvider(create: (_) => sl<KycCubit>()),
                  BlocProvider<PermissionsCubit>.value(
                    value: sl<PermissionsCubit>(),
                  ),
                ],
                child: const onboarding.LoungeSetupPage(),
              ),
            ),
          ),
          GoRoute(
            path: RouterKeys.kycPending,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: KycPendingPage()),
          ),

          // Core dashboard shell with hoisted persistent Cubits
          ShellRoute(
            builder: (BuildContext context, GoRouterState state, Widget child) {
              return MultiBlocProviderScope(
                providers: [
                  BlocProvider<ShiftCubit>(create: (_) => sl<ShiftCubit>()),
                  BlocProvider<BookingCubit>(create: (_) => sl<BookingCubit>()),
                  BlocProvider<LoungeCubit>(create: (_) => sl<LoungeCubit>()),
                  BlocProvider<RoomCubit>(create: (_) => sl<RoomCubit>()),
                  BlocProvider<LoungeStatsCubit>(
                    create: (_) => sl<LoungeStatsCubit>(),
                  ),
                  BlocProvider<DashboardCubit>(
                    create: (_) => sl<DashboardCubit>(),
                  ),
                  BlocProvider<ExtrasCubit>(create: (_) => sl<ExtrasCubit>()),
                  BlocProvider<CanteenCubit>(create: (_) => sl<CanteenCubit>()),
                  BlocProvider<ReviewsCubit>(create: (_) => sl<ReviewsCubit>()),
                  BlocProvider<ClientRequestsCubit>.value(
                    value: sl<ClientRequestsCubit>(),
                  ),
                  BlocProvider<PermissionsCubit>.value(
                    value: sl<PermissionsCubit>(),
                  ),
                  BlocProvider<AppStatusCubit>.value(
                    value: sl<AppStatusCubit>(),
                  ),
                ],
                child: DashboardShell(
                  location: state.uri.toString(),
                  child: child,
                ),
              );
            },
            routes: [
              ...getSuperAdminRoutes(),
              ...getLoungeAdminRoutes(authCubit),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppStrings.pageNotFound,
              style: TextStyle(
                color: AppColorTokens.of(context).ink,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              onPressed: () => context.go(RouterKeys.root),
              text: AppStrings.goHome,
            ),
          ],
        ),
      ),
    ),
  );
}
