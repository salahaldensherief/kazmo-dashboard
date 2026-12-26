import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/play_spot_theme.dart';
import 'package:kazmo_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_details_financial_summary.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_financials_card.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/manual_payment_verification_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/session_financial_summary.dart';
import 'package:kazmo_dashboard/features/shifts/domain/entities/shift_entity.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_state.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/local_translations_loader.dart';

class _MockBookingCubit extends Mock implements BookingCubit {}

class _MockLoginCubit extends Mock implements LoginCubit {}

class _MockShiftCubit extends Mock implements ShiftCubit {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  const actor = UserEntity(
    id: 'staff-1',
    email: 'cashier@example.invalid',
    name: 'Cashier',
    role: UserRole.cashier,
    loungeId: 'lounge-1',
    isActive: true,
    isBanned: false,
  );

  Widget buildHost({
    required Widget child,
    BookingCubit? bookingCubit,
    LoginCubit? loginCubit,
    ShiftCubit? shiftCubit,
  }) {
    Widget body = child;
    if (bookingCubit != null && loginCubit != null && shiftCubit != null) {
      body = MultiBlocProvider(
        providers: [
          BlocProvider<BookingCubit>.value(value: bookingCubit),
          BlocProvider<LoginCubit>.value(value: loginCubit),
          BlocProvider<ShiftCubit>.value(value: shiftCubit),
        ],
        child: child,
      );
    }
    return EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: const Locale('ar'),
      saveLocale: false,
      path: 'assets/translations',
      assetLoader: const LocalTranslationsLoader(),
      child: ScreenUtilInit(
        designSize: const Size(1280, 900),
        builder: (context, _) => MaterialApp(
          theme: PlaySpotTheme.dark,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          home: Scaffold(body: SingleChildScrollView(child: body)),
        ),
      ),
    );
  }

  test(
    'Booking subtracts creditApplied from netPayableAfterCredit and due',
    () {
      final unpaidWithCredit = Booking(
        id: 'b-credit-1',
        userId: 'u-1',
        loungeId: 'l-1',
        roomId: 'r-1',
        date: DateTime(2026, 12, 26),
        startTime: '18:00:00',
        endTime: '19:00:00',
        status: BookingStatus.upcoming,
        paymentStatus: PaymentStatus.unpaid,
        totalPrice: 100.0,
        creditApplied: 20.0,
        financialAmountsConfirmed: true,
        netCollectedMinor: 0,
        balanceDueMinor: 10000,
      );

      expect(unpaidWithCredit.netPayableAfterCredit, 80.0);
      expect(unpaidWithCredit.confirmedBalanceDueAmount, 80.0);

      for (final balance in [7000, 5000]) {
        expect(
          unpaidWithCredit
              .copyWith(netCollectedMinor: 3000, balanceDueMinor: balance)
              .confirmedBalanceDueAmount,
          50,
        );
      }
      final collectedAfterCredit = Booking(
        id: 'b-credit-2',
        userId: 'u-1',
        loungeId: 'l-1',
        roomId: 'r-1',
        date: DateTime(2026, 12, 26),
        startTime: '18:00:00',
        endTime: '19:00:00',
        status: BookingStatus.completed,
        paymentStatus: PaymentStatus.paid,
        totalPrice: 100.0,
        creditApplied: 20.0,
        financialAmountsConfirmed: true,
        netCollectedMinor: 8000,
        balanceDueMinor: 2000,
      );

      expect(collectedAfterCredit.confirmedBalanceDueAmount, 0.0);
    },
  );

  testWidgets(
    'ManualPaymentVerificationDialog shows total 100, credit 20, collect 80 in Arabic and verifies 8000 minor',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bookingCubit = _MockBookingCubit();
      final loginCubit = _MockLoginCubit();
      final shiftCubit = _MockShiftCubit();

      when(() => bookingCubit.state).thenReturn(const BookingState());
      when(
        () => bookingCubit.stream,
      ).thenAnswer((_) => const Stream<BookingState>.empty());
      when(() => bookingCubit.close()).thenAnswer((_) async {});

      when(() => loginCubit.state).thenReturn(
        const LoginState(status: LoginStatus.authenticated, user: actor),
      );
      when(
        () => loginCubit.stream,
      ).thenAnswer((_) => const Stream<LoginState>.empty());
      when(() => loginCubit.close()).thenAnswer((_) async {});

      final openShift = ShiftEntity(
        id: 'shift-open-1',
        loungeId: 'l-1',
        cashierId: 'staff-1',
        startingCash: 0,
        status: 'open',
        startTime: DateTime(2026, 12, 26, 10),
      );
      when(() => shiftCubit.state).thenReturn(
        ShiftState(status: ShiftStatus.active, activeShift: openShift),
      );
      when(
        () => shiftCubit.stream,
      ).thenAnswer((_) => const Stream<ShiftState>.empty());
      when(() => shiftCubit.close()).thenAnswer((_) async {});

      when(
        () => bookingCubit.verifyNoDepositTransfer(
          bookingId: 'b-credit-100',
          shiftId: 'shift-open-1',
          evidenceReference: 'TX-100',
          expectedAmountMinor: 8000,
        ),
      ).thenAnswer((_) async => true);

      final booking = Booking(
        id: 'b-credit-100',
        userId: 'u-1',
        roomId: 'r-1',
        loungeId: 'l-1',
        date: DateTime(2026, 12, 26),
        startTime: '18:00:00',
        endTime: '19:00:00',
        durationMinutes: 60,
        totalPrice: 100,
        creditApplied: 20,
        status: BookingStatus.pendingVerification,
        paymentStatus: PaymentStatus.unpaid,
        roomName: 'VIP 1',
        userName: 'أحمد علي',
        senderWalletPhone: '01099887766',
      );

      await tester.pumpWidget(
        buildHost(
          bookingCubit: bookingCubit,
          loginCubit: loginCubit,
          shiftCubit: shiftCubit,
          child: ManualPaymentVerificationDialog(
            booking: booking,
            receiptUrlResolver: (_) async => null,
            contractLoader: (_) async => {
              'deposit_required': false,
              'deposit_paid': false,
              'deposit_amount': 0,
              'confirmation_status': 'confirmed',
              'status': 'completed',
              'total_price': 100.0,
              'credit_applied': 20.0,
              'payment_status': 'unpaid',
              'payment_method': 'manual_transfer',
              'selected_activity_id': 'act-1',
              'pricing_snapshot': {
                'total_price': 100.0,
                'payment_after_play_allowed': true,
              },
              'transaction_reference': 'TX-100',
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Three numbers clearly shown in Arabic: total 100, credit -20, collect 80
      expect(find.text('100.00 ${AppStrings.egp}'), findsOneWidget);
      expect(find.text('-20.00 ${AppStrings.egp}'), findsOneWidget);
      expect(find.text('80.00 ${AppStrings.egp}'), findsOneWidget);
      expect(find.text(AppStrings.loungeCreditApplied), findsOneWidget);
      expect(find.text(AppStrings.amountToCollect), findsOneWidget);

      // Enter transfer reference, tap verify button -> confirm dialog -> verify RPC receives 8000 minor
      final refField = find.byType(TextField);
      expect(refField, findsOneWidget);
      await tester.enterText(refField, 'TX-100');
      await tester.pumpAndSettle();

      final verifyBtn = find.text('verify_final_transfer'.tr());
      expect(verifyBtn, findsOneWidget);
      await tester.ensureVisible(verifyBtn);
      await tester.tap(verifyBtn);
      await tester.pumpAndSettle();

      final confirmBtn = find.text('verify_final_transfer'.tr()).last;
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      verify(
        () => bookingCubit.verifyNoDepositTransfer(
          bookingId: 'b-credit-100',
          shiftId: 'shift-open-1',
          evidenceReference: 'TX-100',
          expectedAmountMinor: 8000,
        ),
      ).called(1);
    },
  );

  testWidgets(
    'ManualPaymentVerificationDialog clamps deposit amount to remaining owed after credit',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bookingCubit = _MockBookingCubit();
      final loginCubit = _MockLoginCubit();
      final shiftCubit = _MockShiftCubit();

      when(() => bookingCubit.state).thenReturn(const BookingState());
      when(
        () => bookingCubit.stream,
      ).thenAnswer((_) => const Stream<BookingState>.empty());
      when(() => bookingCubit.close()).thenAnswer((_) async {});
      when(() => loginCubit.state).thenReturn(
        const LoginState(status: LoginStatus.authenticated, user: actor),
      );
      when(
        () => loginCubit.stream,
      ).thenAnswer((_) => const Stream<LoginState>.empty());
      when(() => loginCubit.close()).thenAnswer((_) async {});
      when(
        () => shiftCubit.state,
      ).thenReturn(const ShiftState(status: ShiftStatus.initial));
      when(
        () => shiftCubit.stream,
      ).thenAnswer((_) => const Stream<ShiftState>.empty());
      when(() => shiftCubit.close()).thenAnswer((_) async {});

      final booking = Booking(
        id: 'b-deposit-credit',
        userId: 'u-1',
        roomId: 'r-1',
        loungeId: 'l-1',
        date: DateTime(2026, 12, 26),
        startTime: '18:00:00',
        endTime: '19:00:00',
        durationMinutes: 60,
        totalPrice: 100,
        creditApplied: 90,
        status: BookingStatus.pendingVerification,
        paymentStatus: PaymentStatus.unpaid,
        roomName: 'VIP 1',
        userName: 'أحمد علي',
      );

      await tester.pumpWidget(
        buildHost(
          bookingCubit: bookingCubit,
          loginCubit: loginCubit,
          shiftCubit: shiftCubit,
          child: ManualPaymentVerificationDialog(
            booking: booking,
            receiptUrlResolver: (_) async => null,
            contractLoader: (_) async => {
              'deposit_required': true,
              'deposit_paid': false,
              'deposit_amount': 20.0,
              'confirmation_status': 'pending_verification',
              'status': 'pending_verification',
              'total_price': 100.0,
              'credit_applied': 90.0,
              'payment_status': 'unpaid',
              'payment_method': 'manual_transfer',
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Total 100, credit -90, remaining owed 10 -> both amount to collect & deposit clamped to 10
      expect(find.text('100.00 ${AppStrings.egp}'), findsOneWidget);
      expect(find.text('-90.00 ${AppStrings.egp}'), findsOneWidget);
      expect(find.text('10.00 ${AppStrings.egp}'), findsNWidgets(2));
    },
  );

  testWidgets(
    'SessionFinancialSummary, BookingDetailsFinancialSummary, and BookingFinancialsCard show 80 after 20 credit on 100 booking',
    (tester) async {
      final booking = Booking(
        id: 'b-summary-100',
        userId: 'u-1',
        loungeId: 'l-1',
        roomId: 'r-1',
        date: DateTime(2026, 12, 26),
        startTime: '18:00:00',
        endTime: '19:00:00',
        status: BookingStatus.inProgress,
        paymentStatus: PaymentStatus.unpaid,
        totalPrice: 100.0,
        creditApplied: 20.0,
        financialAmountsConfirmed: true,
        netCollectedMinor: 0,
        balanceDueMinor: 10000,
      );

      await tester.pumpWidget(
        buildHost(
          child: Column(
            children: [
              SessionFinancialSummary(booking: booking),
              BookingDetailsFinancialSummary(booking: booking),
              BookingFinancialsCard(booking: booking),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.loungeCreditApplied), findsNWidgets(3));
      expect(find.text('80.00 ${AppStrings.egp}'), findsNWidgets(3));
    },
  );

  test(
    'Shift close uses actual collected amount (80), not booking total (100)',
    () {
      final shift = ShiftEntity(
        id: 'shift-1',
        loungeId: 'l-1',
        cashierId: 'staff-1',
        startingCash: 0.0,
        cashRevenue: 80.0,
        expectedCash: 80.0,
        status: 'closed',
        startTime: DateTime(2026, 12, 26, 12),
        endTime: DateTime(2026, 12, 26, 20),
      );

      expect(shift.calculatedExpectedCash, 80.0);
      expect(shift.totalRevenue, 80.0);
    },
  );
}
