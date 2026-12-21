import 'package:play_spot_dashboard/art_core/layouts/dashboard_sidebar.dart';
import 'package:play_spot_dashboard/art_core/layouts/dashboard_top_bar.dart';
import 'package:play_spot_dashboard/art_core/layouts/shell/kazmo_icon_rail.dart';
import 'package:play_spot_dashboard/art_core/layouts/shell/kazmo_mobile_bottom_nav.dart';
import 'package:play_spot_dashboard/core/di/di.dart';
import 'package:play_spot_dashboard/core/audio/audio_service.dart';
import 'package:play_spot_dashboard/core/router/router_keys.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_cubit.dart';
import 'package:play_spot_dashboard/features/permissions/presentation/cubit/permissions_state.dart';
import 'package:play_spot_dashboard/features/lounges/presentation/cubit/lounge_cubit.dart';
import 'package:play_spot_dashboard/features/lounges/presentation/cubit/lounge_state.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/bookings_requests_sidebar.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/widgets/shift_header_banner.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../support/local_translations_loader.dart';
import '../../support/kazmo_fonts.dart';
import '../../../tool/equipment_cards_preview.dart' hide main;
import 'package:play_spot_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/kazmo_live_ops_board.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/session_clock_host.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/domain/entities/shift_entity.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

class _Login extends Mock implements LoginCubit {}

class _Access extends Mock implements PermissionsCubit {}

class _Lounges extends Mock implements LoungeCubit {}

class _Sound extends Mock implements AudioService {}

class _Shift extends Mock implements ShiftCubit {}

class _Bookings extends Mock implements BookingCubit {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await loadKazmoFonts();
    final audio = _Sound();
    when(() => audio.isMuted).thenReturn(true);
    sl.registerSingleton<AudioService>(audio);
  });
  tearDownAll(() => sl.unregister<AudioService>());
  for (final width in [390.0, 1024.0, 1440.0]) {
    for (final lang in ['ar', 'en']) {
      for (final dark in [true, false]) {
        testWidgets('Counter board $width $lang dark=$dark', (tester) async {
          tester.view.physicalSize = Size(width, 1100);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final bookings = _Bookings(), shift = _Shift(), capture = GlobalKey();
          final sameBranch = width != 1024;
          when(() => shift.stream).thenAnswer((_) => const Stream.empty());
          when(() => shift.state).thenReturn(
            ShiftState(
              status: ShiftStatus.active,
              activeShift: ShiftEntity(
                id: 'shift',
                loungeId: sameBranch ? 'fixture' : 'foreign',
                cashierId: 'agent',
                cashierName: lang == 'ar' ? 'أحمد محمود' : 'Ahmed Mahmoud',
                startingCash: 0,
                status: 'open',
                startTime: fixtureNow,
              ),
            ),
          );
          when(() => bookings.stream).thenAnswer((_) => const Stream.empty());
          when(() => bookings.state).thenReturn(
            BookingState(
              status: BookingStatusState.success,
              bookings: [
                fixtureBooking(7).copyWith(
                  userName: lang == 'ar' ? 'هاني سمير' : 'Hany Samir',
                  scheduledEndUtc: fixtureNow.subtract(
                    const Duration(minutes: 4, seconds: 32),
                  ),
                  financialAmountsConfirmed: true,
                  balanceDueMinor: 28500,
                ),
                fixtureBooking(0).copyWith(
                  userName: lang == 'ar' ? 'كريم السيد' : 'Karim Elsayed',
                  financialAmountsConfirmed: true,
                  balanceDueMinor: 33000,
                ),
                fixtureBooking(1).copyWith(
                  userName: lang == 'ar' ? 'يوسف عمرو' : 'Youssef Amr',
                  financialAmountsConfirmed: true,
                  balanceDueMinor: 20000,
                ),
                fixtureBooking(
                  2,
                ).copyWith(loungeId: 'foreign', userName: 'Other branch'),
              ],
            ),
          );
          var now = fixtureNow;
          final login = _Login(), access = _Access(), lounges = _Lounges();
          when(() => login.state).thenReturn(
            LoginState(
              user: UserEntity(
                id: 'agent',
                name: lang == 'ar' ? 'أحمد محمود' : 'Ahmed Mahmoud',
                email: 'test@example.invalid',
                role: UserRole.cashier,
                loungeId: 'fixture',
              ),
            ),
          );
          when(() => login.stream).thenAnswer((_) => const Stream.empty());
          when(() => access.state).thenReturn(PermissionsState.initial());
          when(() => access.stream).thenAnswer((_) => const Stream.empty());
          when(
            () => access.hasLoadedAccess(any(), any(), any()),
          ).thenReturn(true);
          when(
            () => access.hasPermission(
              any(),
              userRole: any(named: 'userRole'),
              userId: any(named: 'userId'),
            ),
          ).thenReturn(true);
          when(() => lounges.state).thenReturn(const LoungeState());
          when(() => lounges.stream).thenAnswer((_) => const Stream.empty());
          final frame = GlobalKey();
          final boardWidth = width == 1440
              ? 812.0
              : width == 1024
              ? 888.0
              : 358.0;
          await tester.pumpWidget(
            EasyLocalization(
              supportedLocales: const [Locale('ar'), Locale('en')],
              startLocale: Locale(lang),
              saveLocale: false,
              path: 'assets/translations',
              assetLoader: const LocalTranslationsLoader(),
              child: Builder(
                builder: (context) => ScreenUtilInit(
                  designSize: Size(width, 1100),
                  builder: (_, _) => MaterialApp(
                    debugShowCheckedModeBanner: false,
                    locale: context.locale,
                    supportedLocales: context.supportedLocales,
                    localizationsDelegates: context.localizationDelegates,
                    theme: dark ? PlaySpotTheme.dark : PlaySpotTheme.light,
                    home: Scaffold(
                      body: MultiBlocProvider(
                        providers: [
                          BlocProvider<LoginCubit>.value(value: login),
                          BlocProvider<PermissionsCubit>.value(value: access),
                          BlocProvider<LoungeCubit>.value(value: lounges),
                          BlocProvider<ClientRequestsCubit>(
                            create: (_) => FixtureRequests(),
                          ),
                          BlocProvider<BookingCubit>.value(value: bookings),
                          BlocProvider<ShiftCubit>.value(value: shift),
                          BlocProvider<RoomCubit>(
                            create: (_) => FixtureRooms(count: 8),
                          ),
                        ],
                        child: RepaintBoundary(
                          key: frame,
                          child: _Shell(
                            width: width,
                            child: SingleChildScrollView(
                              child: Center(
                                child: RepaintBoundary(
                                  key: capture,
                                  child: ColoredBox(
                                    color: dark
                                        ? PlaySpotTheme
                                              .dark
                                              .scaffoldBackgroundColor
                                        : PlaySpotTheme
                                              .light
                                              .scaffoldBackgroundColor,
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: SizedBox(
                                        width: boardWidth,
                                        child: SessionClockHost(
                                          clock: () => now,
                                          child: KazmoLiveOpsBoard(
                                            loungeId: 'fixture',
                                            isTableView: false,
                                            onToggleTableView: () {},
                                            onNewBooking: () {},
                                            onOpenBooking: (_) {},
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull);
          final cards = tester
              .widgetList<KazmoStationCard>(find.byType(KazmoStationCard))
              .toList();
          expect(
            cards.map((e) => e.amount),
            orderedEquals(['285.00', '200.00', '—']),
          );
          expect(
            cards.map((e) => e.counterValue),
            orderedEquals(['00:04:32', '00:17:00', '00:43:00']),
          );
          expect(cards.every((e) => e.onCollect != null), sameBranch);
          expect(find.text('Other branch'), findsNothing);
          expect(
            find.descendant(
              of: find.byType(ShiftHeaderBanner),
              matching: find.byType(Wrap),
            ),
            sameBranch ? findsWidgets : findsNothing,
          );
          final out = Platform.environment['KAZMO_CAPTURE'];
          if (out != null) {
            final boundary =
                capture.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            await tester.runAsync(() async {
              final whole =
                  frame.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final page = await whole.toImage();
              final data = await page.toByteData(
                format: ui.ImageByteFormat.png,
              );
              await File(
                '$out/page-$lang-${width.toInt()}-$dark.png',
              ).writeAsBytes(data!.buffer.asUint8List());
              page.dispose();
              final img = await boundary.toImage();
              final bytes = await img.toByteData(
                format: ui.ImageByteFormat.png,
              );
              await File(
                '$out/$lang-${width.toInt()}-$dark.png',
              ).writeAsBytes(bytes!.buffer.asUint8List());
              img.dispose();
            });
          }
          now = now.add(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
          expect(
            tester
                .widgetList<KazmoStationCard>(find.byType(KazmoStationCard))
                .map((c) => c.counterValue),
            orderedEquals(['00:04:33', '00:16:59', '00:43:01']),
          );
          await tester.pumpWidget(const SizedBox.shrink());
        });
      }
    }
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.child, required this.width});
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext context) {
    const route = RouterKeys.loungeAdminLiveOps;
    return Scaffold(
      bottomNavigationBar: width <= 600
          ? KazmoMobileBottomNav(
              activeRoute: route,
              isSuperAdmin: false,
              onOpenMore: () {},
            )
          : null,
      body: Row(
        children: [
          if (width >= 1200)
            const DashboardSidebar(activeRoute: route)
          else if (width > 600)
            KazmoIconRail(
              activeRoute: route,
              isSuperAdmin: false,
              onOpenDrawer: () {},
            ),
          Expanded(
            child: Column(
              children: [
                DashboardTopBar(title: 'live_operations'.tr()),
                const ShiftHeaderBanner(),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: child),
                      if (width >= 1200)
                        const SizedBox(
                          width: 328,
                          child: BookingsRequestsSidebar(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
