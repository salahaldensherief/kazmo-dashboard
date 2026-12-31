import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kazmo_dashboard/features/analytics/domain/entities/lounge_stats_entity.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/lounge_stats_cubit.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/lounge_stats_state.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/widgets/needs_attention_panel.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:kazmo_dashboard/features/bookings/data/models/booking_model.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_products_preview.dart';
import 'package:kazmo_dashboard/features/requests/data/datasources/requests_fallback_fetcher.dart';
import 'package:kazmo_dashboard/features/requests/data/datasources/requests_remote_data_source_impl.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_state.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

class _MockLoginCubit extends Mock implements LoginCubit {}

class _MockBookingCubit extends Mock implements BookingCubit {}

class _MockClientRequestsCubit extends Mock implements ClientRequestsCubit {}

class _MockLoungeStatsCubit extends Mock implements LoungeStatsCubit {}

class _MockShiftCubit extends Mock implements ShiftCubit {}

void main() {
  const loungeId = '0d67a040-798d-4248-a7c8-61b4f1243c39';

  group('Canteen order lifecycle — Dashboard requests & product rendering', () {
    test(
      'RequestsRemoteDataSourceImpl keeps RPC customer/room names without calling table fallback when RPC succeeds',
      () async {
        final requestedPaths = <String>[];
        final client = SupabaseClient(
          'https://example.invalid',
          'fixture-public-key',
          httpClient: MockClient((request) async {
            requestedPaths.add(request.url.path);
            if (request.url.path.endsWith('get_active_lounge_requests_page')) {
              return http.Response(
                jsonEncode([
                  {
                    'data': {
                      'id': 'canteen_11111111-2222-3333-4444-555555555555',
                      'lounge_id': loungeId,
                      'booking_id': 'bbbbbbbb-2222-3333-4444-555555555555',
                      'type': 'canteen_order',
                      'status': 'pending',
                      'created_at': '2026-12-29T12:00:00Z',
                      'user_name': 'QA device',
                      'user_phone': '01000000871',
                      'room_name': 'كمبيوتر 12 — اختبار محلي',
                      'total_price': 45,
                      'items': [
                        {
                          'name': 'قهوة',
                          'quantity': 1,
                          'unit_price': 45,
                          'total_price': 45,
                        },
                      ],
                    },
                    'total_count': 1,
                    'page': 1,
                    'page_size': 50,
                  },
                ]),
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            if (request.url.path.endsWith('get_pending_extension_requests')) {
              return http.Response(
                '[]',
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            fail('Unexpected fallback table query: ${request.url.path}');
          }),
        );
        addTearDown(client.dispose);

        final source = RequestsRemoteDataSourceImpl(client);
        final list = await source.getClientRequests(loungeId: loungeId);

        expect(list, hasLength(1));
        expect(list.single.userName, 'QA device');
        expect(list.single.roomName, 'كمبيوتر 12 — اختبار محلي');
        expect(list.single.totalPrice, 45);
        expect(
          requestedPaths.any((p) => p.contains('canteen_orders')),
          isFalse,
        );
      },
    );

    test(
      'RequestsFallbackFetcher filters out pending/future booking canteen orders and keeps in_progress customer/room names',
      () async {
        final client = SupabaseClient(
          'https://example.invalid',
          'fixture-public-key',
          httpClient: MockClient((request) async {
            if (request.url.path.endsWith('/client_requests')) {
              return http.Response(
                jsonEncode([
                  {
                    'id': '33333333-3333-3333-3333-333333333333',
                    'booking_id': 'b-closed',
                    'lounge_id': loungeId,
                    'status': 'pending',
                    'is_attended': false,
                    'bookings': {'status': 'completed', 'lounge_id': loungeId},
                  },
                ]),
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            if (request.url.path.endsWith('/canteen_orders')) {
              return http.Response(
                jsonEncode([
                  {
                    'id': '11111111-1111-1111-1111-111111111111',
                    'lounge_id': loungeId,
                    'booking_id': 'b-pending',
                    'status': 'pending',
                    'is_attended': false,
                    'total_price': 40,
                    'created_at': '2026-12-29T12:00:00Z',
                    'items': [
                      {'name': 'Cola', 'quantity': 2, 'price': 20},
                    ],
                    'bookings': {
                      'lounge_id': loungeId,
                      'room_id': 'r1',
                      'status': 'pending',
                      'user_name': 'Future Player',
                      'rooms': {'name_ar': 'PC 10', 'name_en': 'PC 10'},
                    },
                  },
                  {
                    'id': '22222222-2222-2222-2222-222222222222',
                    'lounge_id': loungeId,
                    'booking_id': 'b-active',
                    'status': 'pending',
                    'is_attended': false,
                    'total_price': 45,
                    'created_at': '2026-12-29T12:05:00Z',
                    'items': [
                      {'name': 'Coffee', 'quantity': 1, 'price': 45},
                    ],
                    'bookings': {
                      'lounge_id': loungeId,
                      'room_id': 'r2',
                      'status': 'in_progress',
                      'user_name': 'Active Player',
                      'user_phone': '01099999999',
                      'rooms': {'name_ar': 'PC 12', 'name_en': 'PC 12'},
                    },
                  },
                ]),
                200,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
            return http.Response(
              '[]',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
        );
        addTearDown(client.dispose);

        final fetcher = RequestsFallbackFetcher(client);
        final results = await fetcher.fetchFallbackRequests(loungeId);

        expect(results, hasLength(1));
        expect(results.single.bookingId, 'b-active');
        expect(results.single.userName, 'Active Player');
        expect(results.single.roomName, 'PC 12');
      },
    );

    testWidgets(
      'BookingProductsPreview renders two legitimate identical canteen orders without collapsing them',
      (tester) async {
        final booking = BookingModel.fromJson({
          'id': 'b-repeat',
          'room_id': 'r1',
          'lounge_id': loungeId,
          'date': '2030-01-01',
          'start_time': '14:00',
          'end_time': '15:00',
          'status': 'in_progress',
          'canteen_orders': [
            {
              'id': 'ord-1',
              'status': 'completed',
              'total_price': 40,
              'items': [
                {
                  'extra_id': 'cola',
                  'name': 'Cola',
                  'quantity': 2,
                  'unit_price': 20,
                  'total_price': 40,
                },
              ],
            },
            {
              'id': 'ord-2',
              'status': 'pending',
              'total_price': 40,
              'items': [
                {
                  'extra_id': 'cola',
                  'name': 'Cola',
                  'quantity': 2,
                  'unit_price': 20,
                  'total_price': 40,
                },
              ],
            },
          ],
        });

        await tester.pumpWidget(
          ScreenUtilInit(
            builder: (_, _) => MaterialApp(
              home: Scaffold(body: BookingProductsPreview(booking: booking)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('2x Cola'), findsNWidgets(2));
      },
    );
  });

  group('NeedsAttentionPanel — partial-data warning truthfulness', () {
    late _MockLoginCubit loginCubit;
    late _MockBookingCubit bookingCubit;
    late _MockClientRequestsCubit requestsCubit;
    late _MockLoungeStatsCubit statsCubit;
    late _MockShiftCubit shiftCubit;

    setUp(() {
      loginCubit = _MockLoginCubit();
      bookingCubit = _MockBookingCubit();
      requestsCubit = _MockClientRequestsCubit();
      statsCubit = _MockLoungeStatsCubit();
      shiftCubit = _MockShiftCubit();

      when(() => loginCubit.state).thenReturn(const LoginState());
      when(() => loginCubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => bookingCubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => requestsCubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => statsCubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => shiftCubit.stream).thenAnswer((_) => const Stream.empty());
    });

    Widget wrapPanel() {
      return MultiBlocProvider(
        providers: [
          BlocProvider<LoginCubit>.value(value: loginCubit),
          BlocProvider<BookingCubit>.value(value: bookingCubit),
          BlocProvider<ClientRequestsCubit>.value(value: requestsCubit),
          BlocProvider<LoungeStatsCubit>.value(value: statsCubit),
          BlocProvider<ShiftCubit>.value(value: shiftCubit),
        ],
        child: const MaterialApp(home: Scaffold(body: NeedsAttentionPanel())),
      );
    }

    testWidgets(
      'shows loading indicator (not false unavailable error) while data is still loading',
      (tester) async {
        when(
          () => bookingCubit.state,
        ).thenReturn(const BookingState(status: BookingStatusState.loading));
        when(() => requestsCubit.state).thenReturn(
          const ClientRequestsState(status: ClientRequestsStatus.success),
        );
        when(
          () => statsCubit.state,
        ).thenReturn(const LoungeStatsState(status: LoungeStatsStatus.success));
        when(() => shiftCubit.state).thenReturn(ShiftState.initial());

        await tester.pumpWidget(wrapPanel());

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.text('dashboard_data_unavailable'), findsNothing);
      },
    );

    testWidgets(
      'never suppresses real failure: displays dashboard_data_unavailable when any cubit fails',
      (tester) async {
        when(
          () => bookingCubit.state,
        ).thenReturn(const BookingState(status: BookingStatusState.success));
        when(() => requestsCubit.state).thenReturn(
          const ClientRequestsState(status: ClientRequestsStatus.failure),
        );
        when(
          () => statsCubit.state,
        ).thenReturn(const LoungeStatsState(status: LoungeStatsStatus.success));
        when(() => shiftCubit.state).thenReturn(ShiftState.initial());

        await tester.pumpWidget(wrapPanel());

        expect(find.text('dashboard_data_unavailable'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      'renders all-clear state only when all cubits are verified with zero alerts',
      (tester) async {
        when(
          () => bookingCubit.state,
        ).thenReturn(const BookingState(status: BookingStatusState.success));
        when(() => requestsCubit.state).thenReturn(
          const ClientRequestsState(status: ClientRequestsStatus.success),
        );
        when(() => statsCubit.state).thenReturn(
          const LoungeStatsState(
            status: LoungeStatsStatus.success,
            stats: LoungeStatsEntity(
              success: true,
              loungeId: loungeId,
              todayRevenue: 0,
              monthlyRevenue: 0,
              totalRooms: 4,
              occupiedRooms: 0,
              occupancyRate: 0,
              activeBookings: 0,
              openShifts: 1,
              lowStockItems: 0,
            ),
          ),
        );
        when(() => shiftCubit.state).thenReturn(ShiftState.initial());

        await tester.pumpWidget(wrapPanel());

        expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
        expect(find.text('dashboard_data_unavailable'), findsNothing);
      },
    );
  });
}
