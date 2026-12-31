import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_status_badge.dart';
import 'package:kazmo_dashboard/features/audit/presentation/widgets/audit_timeline.dart';
import 'booking_details_action_panel.dart';
import '../../../permissions/presentation/cubit/permissions_cubit.dart';
import '../../../../art_core/di/provider_scope.dart';
import '../../../analytics/presentation/dashboard_cubit.dart';
import 'booking_details_customer_card.dart';
import 'booking_details_financial_summary.dart';
import 'booking_receipt_card.dart';
import 'booking_specifications_card.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';

class BookingDetailsDialog extends StatefulWidget {
  final Booking booking;
  final Future<bool> Function(
    double discountAmount,
    double discountPercentage,
    String? reason,
  )?
  onConfirmPayment;
  final VoidCallback? onCancel;

  const BookingDetailsDialog({
    super.key,
    required this.booking,
    this.onConfirmPayment,
    this.onCancel,
  });

  static Future<void> show(
    BuildContext context, {
    required Booking booking,
    VoidCallback? onCancel,
  }) {
    final bookings = context.read<BookingCubit>();
    final login = context.read<LoginCubit>();
    final dashboard = context.read<DashboardCubit?>();
    final shifts = context.read<ShiftCubit>();
    final permissions = context.read<PermissionsCubit?>();
    final rooms = context.read<RoomCubit?>();
    return showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => MultiBlocProviderScope(
        providers: [
          BlocProvider.value(value: bookings),
          BlocProvider.value(value: login),
          BlocProvider.value(value: shifts),
          if (rooms != null) BlocProvider.value(value: rooms),
          if (permissions != null) BlocProvider.value(value: permissions),
          if (dashboard != null) BlocProvider.value(value: dashboard),
        ],
        child: BookingDetailsDialog(booking: booking, onCancel: onCancel),
      ),
    );
  }

  @override
  State<BookingDetailsDialog> createState() => _BookingDetailsDialogState();
}

class _BookingDetailsDialogState extends State<BookingDetailsDialog> {
  final _discountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _leftScrollController = ScrollController();
  final _rightScrollController = ScrollController();
  final _mobileScrollController = ScrollController();
  final bool _isPercentage = false;
  bool _isConfirmingPayment = false;

  @override
  void dispose() {
    _discountController.dispose();
    _reasonController.dispose();
    _leftScrollController.dispose();
    _rightScrollController.dispose();
    _mobileScrollController.dispose();
    super.dispose();
  }

  double get _discountValue => double.tryParse(_discountController.text) ?? 0.0;

  Future<void> _handleConfirmPayment(Booking activeBooking) async {
    if (_isConfirmingPayment) return;
    final user = context.read<LoginCubit>().state.user;
    final isCashier = user?.isCashier == true;
    final discount = _discountValue;
    final percent = _isPercentage
        ? discount
        : (activeBooking.totalPrice > 0
              ? (discount / activeBooking.totalPrice * 100)
              : 0.0);

    final tokens = AppColorTokens.of(context);
    if (isCashier && percent > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.managerOverrideRequired),
          backgroundColor: tokens.danger,
        ),
      );
      return;
    }

    if (discount > 0 && _reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.reasonRequired),
          backgroundColor: tokens.danger,
        ),
      );
      return;
    }

    final submittedAmount = _isPercentage ? 0.0 : discount;
    final submittedPercentage = _isPercentage ? discount : 0.0;

    final cubit = context.read<BookingCubit>();
    setState(() => _isConfirmingPayment = true);
    try {
      final confirm = widget.onConfirmPayment;
      final success = confirm != null
          ? await confirm(
              submittedAmount,
              submittedPercentage,
              _reasonController.text.trim(),
            )
          : await cubit.confirmCashPayment(
              activeBooking.id,
              shiftId: context.read<ShiftCubit>().state.activeShift?.id,
              discountAmount: submittedAmount,
              discountPercentage: submittedPercentage,
              discountReason: _reasonController.text.trim(),
            );
      if (!mounted) return;
      if (success) {
        Navigator.of(context, rootNavigator: false).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cubit.state.errorMessage ?? AppStrings.actionFailed),
            backgroundColor: tokens.danger,
          ),
        );
      }
    } on Object catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.actionFailed),
            backgroundColor: tokens.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isConfirmingPayment = false);
    }
  }

  Widget _buildHeader(BuildContext context, Booking booking) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s8),
                decoration: BoxDecoration(
                  color: tokens.accentSoft,
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                ),
                child: Icon(
                  Icons.confirmation_number_outlined,
                  color: tokens.accentInk,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacingTokens.s8,
                      runSpacing: AppSpacingTokens.s4,
                      children: [
                        Text(
                          AppStrings.bookingDetails,
                          style: AppTypographyTokens.heading(
                            color: tokens.ink,
                            isArabic: isArabic,
                          ),
                        ),
                        BookingStatusBadge.fromBooking(booking),
                      ],
                    ),
                    const SizedBox(height: 2),
                    KazmoNumText(
                      '#${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id}',
                      size: 12,
                      weight: FontWeight.w500,
                      color: tokens.ink2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context, rootNavigator: false).pop(),
          icon: Icon(Icons.close_rounded, color: tokens.ink2),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final isDesktopOrTablet = screenSize.width >= 850;

    return Dialog(
      backgroundColor: tokens.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadiusTokens.dialogBorderRadius,
        side: BorderSide(color: tokens.border),
      ),
      child: Container(
        width: isDesktopOrTablet
            ? math.min(900.0, screenSize.width - 32)
            : double.infinity,
        constraints: BoxConstraints(maxHeight: screenSize.height * 0.9),
        padding: const EdgeInsetsDirectional.all(20),
        child: BlocBuilder<BookingCubit, BookingState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status || prev.bookings != curr.bookings,
          builder: (context, state) {
            final activeBookingList = state.bookings
                .where((b) => b.id == widget.booking.id)
                .toList();
            final currentBooking = activeBookingList.isNotEmpty
                ? activeBookingList.first
                : widget.booking;
            final isLoading = state.status == BookingStatusState.loading;
            final showReceiptCard =
                !currentBooking.isCashPayment ||
                (currentBooking.receiptUrl?.trim().isNotEmpty ?? false);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, currentBooking),
                const SizedBox(height: AppSpacingTokens.s16),
                Divider(color: tokens.border, height: 1),
                const SizedBox(height: AppSpacingTokens.s16),
                Expanded(
                  child: isDesktopOrTablet
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Scrollbar(
                                thumbVisibility: true,
                                controller: _leftScrollController,
                                child: SingleChildScrollView(
                                  controller: _leftScrollController,
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 8,
                                    bottom: 12,
                                  ),
                                  child: Column(
                                    children: [
                                      BookingDetailsCustomerCard(
                                        booking: currentBooking,
                                      ),
                                      SizedBox(height: 12.h),
                                      AuditTimeline(
                                        entityType: 'booking',
                                        entityId: currentBooking.id,
                                        loungeId: currentBooking.loungeId,
                                      ),
                                      SizedBox(height: 12.h),
                                      BookingSpecificationsCard(
                                        booking: currentBooking,
                                      ),
                                      if (showReceiptCard) ...[
                                        SizedBox(height: 12.h),
                                        BookingReceiptCard(
                                          booking: currentBooking,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              flex: 5,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Scrollbar(
                                      thumbVisibility: true,
                                      controller: _rightScrollController,
                                      child: SingleChildScrollView(
                                        controller: _rightScrollController,
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              end: 8,
                                              bottom: 12,
                                            ),
                                        child: BookingDetailsFinancialSummary(
                                          booking: currentBooking,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacingTokens.s12),
                                  BookingDetailsActionPanel(
                                    booking: currentBooking,
                                    isLoading:
                                        isLoading || _isConfirmingPayment,
                                    onConfirmCashPayment: () =>
                                        _handleConfirmPayment(currentBooking),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : Scrollbar(
                          thumbVisibility: true,
                          controller: _mobileScrollController,
                          child: SingleChildScrollView(
                            controller: _mobileScrollController,
                            child: Column(
                              children: [
                                BookingDetailsCustomerCard(
                                  booking: currentBooking,
                                ),
                                SizedBox(height: 12.h),
                                AuditTimeline(
                                  entityType: 'booking',
                                  entityId: currentBooking.id,
                                  loungeId: currentBooking.loungeId,
                                ),
                                SizedBox(height: 12.h),
                                BookingSpecificationsCard(
                                  booking: currentBooking,
                                ),
                                SizedBox(height: 12.h),
                                BookingDetailsFinancialSummary(
                                  booking: currentBooking,
                                ),
                                if (showReceiptCard) ...[
                                  SizedBox(height: 12.h),
                                  BookingReceiptCard(booking: currentBooking),
                                ],
                                SizedBox(height: 16.h),
                                BookingDetailsActionPanel(
                                  booking: currentBooking,
                                  isLoading: isLoading || _isConfirmingPayment,
                                  onConfirmCashPayment: () =>
                                      _handleConfirmPayment(currentBooking),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
