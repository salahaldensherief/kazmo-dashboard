import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/di/provider_scope.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_cached_image.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/art_core/widgets/custom_dropdown.dart';
import 'package:kazmo_dashboard/core/utils/app_logger.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManualPaymentVerificationDialog extends StatefulWidget {
  static Future<void> show(BuildContext context, Booking booking) {
    final bookings = context.read<BookingCubit>();
    final login = context.read<LoginCubit>();
    final shifts = context.read<ShiftCubit>();
    return showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => MultiBlocProviderScope(
        providers: [
          BlocProvider.value(value: bookings),
          BlocProvider.value(value: login),
          BlocProvider.value(value: shifts),
        ],
        child: ManualPaymentVerificationDialog(booking: booking),
      ),
    );
  }

  final Booking booking;
  final Future<String?> Function(Booking booking)? receiptUrlResolver;
  final Future<Map<String, dynamic>> Function(String bookingId)? contractLoader;

  const ManualPaymentVerificationDialog({
    super.key,
    required this.booking,
    this.receiptUrlResolver,
    this.contractLoader,
  });

  @override
  State<ManualPaymentVerificationDialog> createState() =>
      _ManualPaymentVerificationDialogState();
}

class _ManualPaymentVerificationDialogState
    extends State<ManualPaymentVerificationDialog> {
  final _scrollController = ScrollController();
  String? _signedReceiptUrl;
  bool _isLoadingReceipt = true;
  String? _selectedRejectionReason;
  bool _isRejecting = false;
  bool _isSubmitting = false;
  bool _isLoadingContract = true;
  bool _requiresDeposit = false;
  bool _depositPaid = false;
  bool _canSettleFinal = false;
  double? _finalTotal;
  double _creditApplied = 0;
  double? _depositAmount;
  String? _contractError;
  String? _actionError;
  String? _confirmationStatus;
  String? _serverStatus;
  String? _transactionReference;
  final _evidenceReference = TextEditingController();

  List<String> get _rejectionReasons => [
    AppStrings.rejectionReasonUnclear,
    AppStrings.rejectionReasonAmountMismatch,
    AppStrings.rejectionReasonDuplicate,
    AppStrings.rejectionReasonUnknownSender,
    AppStrings.rejectionReasonOther,
  ];

  @override
  void initState() {
    super.initState();
    _creditApplied = widget.booking.creditApplied;
    _resolveReceiptUrl();
    _loadPaymentContract();
  }

  double get _rawBookingTotal => _finalTotal ?? widget.booking.totalPrice;

  double get _amountToCollect => (_rawBookingTotal - _creditApplied)
      .clamp(0.0, double.infinity)
      .toDouble();

  double? get _effectiveDepositAmount {
    final dep = _depositAmount;
    if (dep == null) return null;
    final net = _amountToCollect;
    return dep > net ? net : dep;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _evidenceReference.dispose();
    super.dispose();
  }

  Future<void> _loadPaymentContract() async {
    try {
      final row = widget.contractLoader != null
          ? await widget.contractLoader!(widget.booking.id)
          : await Supabase.instance.client
                .from('bookings')
                .select(
                  'deposit_required,deposit_paid,deposit_amount,confirmation_status,status,total_price,credit_applied,payment_status,payment_method,selected_activity_id,pricing_snapshot,transaction_reference',
                )
                .eq('id', widget.booking.id)
                .single();
      if (!mounted) return;
      if (row['deposit_required'] is! bool ||
          (row['deposit_required'] == true && row['deposit_paid'] is! bool)) {
        setState(() {
          _contractError = 'payment_contract_incompatible'.tr();
          _isLoadingContract = false;
        });
        return;
      }
      setState(() {
        _requiresDeposit = row['deposit_required'] == true;
        _depositPaid = row['deposit_paid'] == true;
        _depositAmount = (row['deposit_amount'] as num?)?.toDouble();
        _confirmationStatus = row['confirmation_status']?.toString();
        _serverStatus = row['status']?.toString();
        _finalTotal = (row['total_price'] as num?)?.toDouble();
        _creditApplied =
            (row['credit_applied'] as num?)?.toDouble() ??
            widget.booking.creditApplied;
        final loadedRef = row['transaction_reference']?.toString().trim();
        _transactionReference = (loadedRef != null && loadedRef.isNotEmpty)
            ? loadedRef
            : null;
        final snapshot = row['pricing_snapshot'];
        _canSettleFinal =
            row['status'] == 'completed' &&
            row['payment_status'] == 'unpaid' &&
            row['payment_method'] == 'manual_transfer' &&
            row['selected_activity_id'] != null &&
            row['deposit_required'] == false &&
            snapshot is Map &&
            snapshot['payment_after_play_allowed'] == true;
        _isLoadingContract = false;
      });
    } on Object catch (e, stack) {
      AppLogger.error(
        'ManualPaymentVerificationDialog._loadPaymentContract failed (bookingId=${widget.booking.id})',
        e,
        stack,
      );
      if (!mounted) return;
      setState(() {
        _contractError =
            e is PostgrestException &&
                (e.code == '42703' || e.code == 'PGRST204')
            ? 'payment_contract_incompatible'.tr()
            : 'deposit_contract_unavailable'.tr();
        _isLoadingContract = false;
      });
    }
  }

  Future<void> _resolveReceiptUrl() async {
    if (widget.receiptUrlResolver != null) {
      String? url;
      try {
        url = await widget.receiptUrlResolver!(widget.booking);
      } on Object catch (e, stack) {
        AppLogger.error(
          'ManualPaymentVerificationDialog.receiptUrlResolver failed (bookingId=${widget.booking.id})',
          e,
          stack,
        );
      }
      if (mounted) {
        setState(() {
          _signedReceiptUrl = url;
          _isLoadingReceipt = false;
        });
      }
      return;
    }

    String? path = widget.booking.receiptUrl;
    if (path == null || path.trim().isEmpty || path == 'null') {
      try {
        final res = await Supabase.instance.client
            .from('bookings')
            .select('receipt_url')
            .eq('id', widget.booking.id)
            .maybeSingle();
        if (res != null) {
          path = res['receipt_url']?.toString().trim();
        }
      } on Object catch (e, stack) {
        AppLogger.error(
          'ManualPaymentVerificationDialog._resolveReceiptUrl lookup failed (bookingId=${widget.booking.id})',
          e,
          stack,
        );
      }
    }

    if (path == null || path.isEmpty || path == 'null') {
      if (mounted) setState(() => _isLoadingReceipt = false);
      return;
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      if (mounted) {
        setState(() {
          _signedReceiptUrl = path;
          _isLoadingReceipt = false;
        });
      }
      return;
    }

    final isLegacyReceipt = path.startsWith('receipts/');
    final bucket = isLegacyReceipt ? 'receipts' : 'payment-proofs';
    final cleanPath = path.replaceFirst(
      RegExp(r'^(payment-proofs|receipts)/'),
      '',
    );

    try {
      final url = await Supabase.instance.client.storage
          .from(bucket)
          .createSignedUrl(cleanPath, 600);
      if (mounted) {
        setState(() {
          _signedReceiptUrl = url;
          _isLoadingReceipt = false;
        });
      }
      return;
    } on Object catch (e, stack) {
      AppLogger.error(
        'ManualPaymentVerificationDialog.createSignedUrl failed (bookingId=${widget.booking.id}, bucket=$bucket)',
        e,
        stack,
      );
    }

    if (mounted) setState(() => _isLoadingReceipt = false);
  }

  Future<void> _handleApprove(BuildContext context) async {
    if (_isSubmitting) return;

    if (_isLoadingContract || _contractError != null) return;
    setState(() => _actionError = null);
    if (_canSettleFinal) {
      await _handleFinalTransfer(context);
      return;
    }
    if (_requiresDeposit) {
      await _handleDepositVerification(context);
      return;
    }

    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'approve_manual_booking'.tr(),
      message: AppStrings.confirmApprovePaymentProof,
      confirmText: 'approve_manual_booking'.tr(),
      confirmColor: AppColorTokens.of(context).success,
    );

    if (confirmed != true || !mounted || !context.mounted) return;

    setState(() {
      _isSubmitting = true;
      _actionError = null;
    });
    final user = context.read<LoginCubit>().state.user;
    final cubit = context.read<BookingCubit>();

    var success = false;
    try {
      success = await cubit.approveManualBooking(
        widget.booking.id,
        user?.id ?? '',
      );
    } on Object catch (e, stack) {
      AppLogger.error(
        'ManualPaymentVerificationDialog.approveManualBooking failed (bookingId=${widget.booking.id})',
        e,
        stack,
      );
      success = false;
    }
    if (mounted && context.mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(
          SnackBar(
            content: Text('manual_booking_approved'.tr()),
            backgroundColor: AppColorTokens.of(context).success,
          ),
        );
      } else {
        setState(() => _actionError = AppStrings.actionFailed);
      }
    }
  }

  Future<void> _handleFinalTransfer(BuildContext context) async {
    final actor = context.read<LoginCubit>().state.user?.id;
    final shift = context.read<ShiftCubit>().state.activeShift;
    final reference = _evidenceReference.text.trim();
    final amount = _finalTotal == null ? null : _amountToCollect;
    if (actor == null ||
        shift == null ||
        shift.cashierId != actor ||
        shift.status != 'open' ||
        reference.isEmpty ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0) {
      setState(() => _actionError = 'deposit_verification_requirements'.tr());
      return;
    }
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'verify_final_transfer'.tr(),
      message: 'confirm_actual_final_transfer'.tr(
        args: [amount.toStringAsFixed(2), AppStrings.egp],
      ),
      confirmText: 'verify_final_transfer'.tr(),
      confirmColor: AppColorTokens.of(context).success,
    );
    if (confirmed != true || !mounted || !context.mounted) return;
    setState(() {
      _isSubmitting = true;
      _actionError = null;
    });
    var success = false;
    try {
      success = await context.read<BookingCubit>().verifyNoDepositTransfer(
        bookingId: widget.booking.id,
        shiftId: shift.id,
        evidenceReference: reference,
        expectedAmountMinor: (amount * 100).round(),
      );
    } on Object catch (e, stack) {
      AppLogger.error(
        'ManualPaymentVerificationDialog.verifyNoDepositTransfer failed (bookingId=${widget.booking.id}, shiftId=${shift.id})',
        e,
        stack,
      );
      success = false;
    }
    if (!mounted || !context.mounted) return;
    setState(() => _isSubmitting = false);
    if (success) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text('final_transfer_verified'.tr()),
          backgroundColor: AppColorTokens.of(context).success,
        ),
      );
    } else {
      setState(() => _actionError = 'transfer_settlement_unconfirmed'.tr());
    }
  }

  Future<void> _handleDepositVerification(BuildContext context) async {
    final actorId = context.read<LoginCubit>().state.user?.id;
    final shift = context.read<ShiftCubit>().state.activeShift;
    final reference = _evidenceReference.text.trim();
    final depositAmount = _effectiveDepositAmount;
    // Verification records the stored deposit, not the preview's capped value.
    if (depositAmount != _depositAmount) {
      setState(() => _actionError = 'credit_settlement_unavailable'.tr());
      return;
    }
    if (_depositPaid ||
        depositAmount == null ||
        depositAmount <= 0 ||
        _confirmationStatus != 'confirmed' ||
        !{'pending', 'upcoming'}.contains(_serverStatus) ||
        actorId == null ||
        shift == null ||
        shift.cashierId != actorId ||
        shift.status != 'open' ||
        reference.isEmpty) {
      setState(() => _actionError = 'deposit_verification_requirements'.tr());
      return;
    }
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'verify_deposit_received'.tr(),
      message: 'confirm_actual_deposit_received'.tr(
        args: [depositAmount.toStringAsFixed(2), AppStrings.egp],
      ),
      confirmText: 'verify_deposit_received'.tr(),
      confirmColor: AppColorTokens.of(context).success,
    );
    if (confirmed != true || !mounted || !context.mounted) return;
    setState(() {
      _isSubmitting = true;
      _actionError = null;
    });
    var success = false;
    try {
      success = await context.read<BookingCubit>().verifyManualDeposit(
        bookingId: widget.booking.id,
        shiftId: shift.id,
        evidenceReference: reference,
        fundsHolder: 'lounge',
      );
    } on Object catch (e, stack) {
      AppLogger.error(
        'ManualPaymentVerificationDialog.verifyManualDeposit failed (bookingId=${widget.booking.id}, shiftId=${shift.id})',
        e,
        stack,
      );
      success = false;
    }
    if (!mounted || !context.mounted) return;
    setState(() => _isSubmitting = false);
    if (success) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text('deposit_verified_partial'.tr()),
          backgroundColor: AppColorTokens.of(context).success,
        ),
      );
    } else {
      setState(() => _actionError = AppStrings.actionFailed);
    }
  }

  Future<void> _handleReject(BuildContext context) async {
    if (_isSubmitting) return;
    final selectedReason = _selectedRejectionReason;
    if (selectedReason == null || selectedReason.isEmpty) {
      setState(() => _actionError = 'select_rejection_reason_required'.tr());
      return;
    }

    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'reject_manual_booking'.tr(),
      message: AppStrings.confirmRejectPaymentProof,
      confirmText: 'reject_manual_booking'.tr(),
      confirmColor: AppColorTokens.of(context).danger,
    );

    if (confirmed != true || !mounted || !context.mounted) return;

    setState(() {
      _isSubmitting = true;
      _actionError = null;
    });
    final user = context.read<LoginCubit>().state.user;
    final cubit = context.read<BookingCubit>();

    var success = false;
    try {
      success = await cubit.rejectManualBooking(
        widget.booking.id,
        selectedReason,
        user?.id ?? '',
      );
    } on Object catch (e, stack) {
      AppLogger.error(
        'ManualPaymentVerificationDialog.rejectManualBooking failed (bookingId=${widget.booking.id})',
        e,
        stack,
      );
      success = false;
    }

    if (mounted && context.mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context);
        messenger.showSnackBar(
          SnackBar(
            content: Text('manual_booking_rejected'.tr()),
            backgroundColor: AppColorTokens.of(context).danger,
          ),
        );
      } else {
        setState(() => _actionError = AppStrings.actionFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final b = widget.booking;
    final formattedDate = DateFormat('yyyy-MM-dd').format(b.date);
    final formattedTime = '${b.startTime} - ${b.endTime}';
    final screenSize = MediaQuery.sizeOf(context);
    final dialogWidth = math.min(800.0, screenSize.width - 32);
    final colors = AppColorTokens.of(context);

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: EdgeInsets.all(12.r),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: colors.border),
      ),
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(maxHeight: screenSize.height * 0.88),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(24.r, 20.r, 24.r, 16.r),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          color: colors.accent,
                          size: 26.r,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: AppText.heading(
                            'manual_payment_verification'.tr(),
                            fontSize: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: colors.inkSecondary),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Divider(color: colors.border, height: 1),
            Flexible(
              child: Scrollbar(
                thumbVisibility: true,
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.all(24.r),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final details = _buildPaymentDetails(
                        b,
                        formattedDate,
                        formattedTime,
                      );
                      final receipt = _buildReceiptPreview();
                      if (constraints.maxWidth < 680) {
                        return Column(
                          children: [
                            details,
                            SizedBox(height: 24.h),
                            receipt,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: details),
                          SizedBox(width: 24.w),
                          Expanded(child: receipt),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            if (_actionError != null) ...[
              Divider(color: colors.border, height: 1),
              Container(
                key: const Key('manual_payment_inline_error'),
                color: AppColorTokens.of(
                  context,
                ).danger.withValues(alpha: 0.10),
                padding: EdgeInsets.symmetric(horizontal: 24.r, vertical: 10.r),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: AppColorTokens.of(context).danger,
                      size: 18.r,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: AppText.body(
                        _actionError ?? AppStrings.actionFailed,
                        color: AppColorTokens.of(context).danger,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            Divider(color: colors.border, height: 1),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.r, vertical: 16.r),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 12.w,
                runSpacing: 8.h,
                children: [
                  if (!_isRejecting) ...[
                    if (!_canSettleFinal)
                      AppButton(
                        text: 'reject_manual_booking'.tr(),
                        variant: AppButtonVariant.danger,
                        onPressed: _isSubmitting
                            ? null
                            : () => setState(() => _isRejecting = true),
                      ),
                    AppButton(
                      text: _canSettleFinal
                          ? 'verify_final_transfer'.tr()
                          : _requiresDeposit
                          ? 'verify_deposit_received'.tr()
                          : 'approve_manual_booking'.tr(),
                      variant: AppButtonVariant.success,
                      isLoading: _isSubmitting,
                      onPressed:
                          _isSubmitting ||
                              _isLoadingContract ||
                              _contractError != null ||
                              (_serverStatus == 'completed' &&
                                  !_canSettleFinal) ||
                              (_requiresDeposit && _depositPaid)
                          ? null
                          : () => _handleApprove(context),
                    ),
                  ] else ...[
                    AppButton(
                      text: AppStrings.cancel,
                      variant: AppButtonVariant.outlined,
                      onPressed: _isSubmitting
                          ? null
                          : () => setState(() => _isRejecting = false),
                    ),
                    AppButton(
                      text: 'confirm_rejection'.tr(),
                      variant: AppButtonVariant.danger,
                      isLoading: _isSubmitting,
                      onPressed: _isSubmitting
                          ? null
                          : () => _handleReject(context),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetails(
    Booking b,
    String formattedDate,
    String formattedTime,
  ) {
        final effectiveDeposit = _effectiveDepositAmount;
        final contractError = _contractError;
        return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('customer_info'.tr(), Icons.person_outline),
        SizedBox(height: 8.h),
        _buildMetaTile('name'.tr(), b.userName ?? 'N/A'),
        _buildMetaTile('phone'.tr(), b.userPhone ?? 'N/A', copyable: true),
        SizedBox(height: 16.h),
        _buildSectionHeader(
          'booking_details'.tr(),
          Icons.meeting_room_outlined,
        ),
        SizedBox(height: 8.h),
        _buildMetaTile('room'.tr(), b.roomName.isNotEmpty ? b.roomName : 'N/A'),
        _buildMetaTile('date'.tr(), formattedDate),
        _buildMetaTile('time'.tr(), formattedTime),
        _buildMetaTile(
          'amount'.tr(),
          '${_rawBookingTotal.toStringAsFixed(2)} ${AppStrings.egp}',
        ),
        if (_creditApplied > 0)
          _buildMetaTile(
            AppStrings.loungeCreditApplied,
            '-${_creditApplied.toStringAsFixed(2)} ${AppStrings.egp}',
          ),
        _buildMetaTile(
          AppStrings.amountToCollect,
          '${(_requiresDeposit && effectiveDeposit != null ? effectiveDeposit : _amountToCollect).toStringAsFixed(2)} ${AppStrings.egp}',
        ),
        SizedBox(height: 16.h),
        _buildSectionHeader(
          'payment_details'.tr(),
          Icons.account_balance_wallet_outlined,
        ),
        SizedBox(height: 8.h),
        _buildMetaTile(
          'sender_wallet_phone'.tr(),
          b.senderWalletPhone ?? b.userPhone ?? 'N/A',
          copyable: true,
        ),
        if ((_transactionReference ?? b.transactionReference?.trim())
            case final String transferRef when transferRef.isNotEmpty)
          _buildMetaTile(
            'transfer_reference'.tr(),
            transferRef,
            copyable: true,
          ),
        _buildMetaTile('transaction_ref'.tr(), b.id, copyable: true),
        if (_isLoadingContract)
          const LinearProgressIndicator()
        else if (contractError != null)
          AppText.body(
            contractError,
            color: AppColorTokens.of(context).danger,
          )
        else if (_canSettleFinal) ...[
          Text('final_transfer_no_deposit_notice'.tr()),
          SizedBox(height: 12.h),
          AppTextField(
            controller: _evidenceReference,
            maxLength: 500,
            label: 'bank_transfer_reference'.tr(),
          ),
          _buildMetaTile('deposit_funds_holder'.tr(), 'funds_at_lounge'.tr()),
        ] else if (_requiresDeposit) ...[
          SizedBox(height: 12.h),
          _buildMetaTile(
            'required_deposit'.tr(),
            '${(effectiveDeposit ?? 0).toStringAsFixed(2)} ${AppStrings.egp}',
          ),
          AppText.body(
            _depositPaid
                ? 'deposit_already_verified'.tr()
                : 'deposit_not_full_payment'.tr(),
            color: AppColorTokens.of(context).warning,
          ),
          if (!_depositPaid) ...[
            SizedBox(height: 12.h),
            AppTextField(
              controller: _evidenceReference,
              maxLength: 500,
              label: 'bank_transfer_reference'.tr(),
            ),
            _buildMetaTile('deposit_funds_holder'.tr(), 'funds_at_lounge'.tr()),
          ],
        ],
        if (_isRejecting) ...[
          SizedBox(height: 20.h),
          CustomDropdown<String>(
            label: 'select_rejection_reason'.tr(),
            value: _selectedRejectionReason,
            items: _rejectionReasons,
            itemLabel: (item) => item,
            onChanged: (val) {
              if (!_isSubmitting) {
                setState(() => _selectedRejectionReason = val);
              }
            },
          ),
        ],
      ],
    );
  }

  Widget _buildReceiptPreview() {
    final colors = AppColorTokens.of(context);
    final signedReceiptUrl = _signedReceiptUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('proof_receipt'.tr(), Icons.image_search_rounded),
        SizedBox(height: 12.h),
        Container(
          height: 320.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surfaceSunken,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: colors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: _isLoadingReceipt
                ? Center(child: CircularProgressIndicator(color: colors.accent))
                : (signedReceiptUrl != null && signedReceiptUrl.isNotEmpty
                      ? InteractiveViewer(
                          minScale: 0.8,
                          maxScale: 4.0,
                          child: AppCachedImage(
                            imageUrl: signedReceiptUrl,
                            fit: BoxFit.contain,
                          ),
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image_rounded,
                                color: colors.inkMuted,
                                size: 48.r,
                              ),
                              SizedBox(height: 8.h),
                              AppText.body(
                                'no_receipt_image'.tr(),
                                color: colors.inkMuted,
                              ),
                            ],
                          ),
                        )),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    final colors = AppColorTokens.of(context);
    return Row(
      children: [
        Icon(icon, color: colors.accent, size: 18.r),
        SizedBox(width: 8.w),
        AppText.subHeading(title, fontSize: 14.sp, color: colors.accent),
      ],
    );
  }

  Widget _buildMetaTile(String label, String value, {bool copyable = false}) {
    final colors = AppColorTokens.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: AppText.body(
              label,
              color: colors.inkSecondary,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: AppText.body(
                    value,
                    color: colors.ink,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (copyable && value != 'N/A') ...[
                  SizedBox(width: 6.w),
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: value));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('copied_to_clipboard'.tr()),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Icon(
                      Icons.copy_rounded,
                      color: colors.accent,
                      size: 14.r,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
