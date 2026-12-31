import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/dashboard_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/extension_availability.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/requests/domain/entities/client_request_entity.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RequestCardActions extends StatelessWidget {
  final ClientRequestEntity request;
  final DashboardCubit dashboardCubit;
  final ClientRequestsCubit requestsCubit;

  const RequestCardActions({
    super.key,
    required this.request,
    required this.dashboardCubit,
    required this.requestsCubit,
  });

  void _showLiveApproveDialog(BuildContext context, String bookingId) {
    final BookingCubit? bookingCubit = _maybeReadBookingCubit(context);
    showDialog(
      context: context,
      builder: (dialogContext) => _LiveApproveExtensionDialog(
        parentContext: context,
        bookingId: bookingId,
        requestedMinutes: request.metadata.requestedExtensionMinutes,
        dashboardCubit: dashboardCubit,
        loadedBookings: bookingCubit?.state.bookings ?? const [],
      ),
    );
  }

  BookingCubit? _maybeReadBookingCubit(BuildContext context) {
    try {
      return context.read<BookingCubit>();
    } on Object {
      return null;
    }
  }

  void _showLiveRejectDialog(BuildContext context, String bookingId) {
    showDialog(
      context: context,
      builder: (dialogContext) => _LiveRejectExtensionDialog(
        parentContext: context,
        bookingId: bookingId,
        dashboardCubit: dashboardCubit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (request.isAttended) {
      return Center(child: StatusBadge.success(AppStrings.attended));
    }

    final isExtension = request.type == ClientRequestType.extendSession;
    final isCanteen = request.isCanteenOrder;
    final bookingId = request.bookingId ?? request.id.replaceFirst('ext_', '');

    if (isExtension) {
      return Row(
        children: [
          Expanded(
            child: AppButton(
              text: AppStrings.rejectRequest,
              icon: Icons.close_rounded,
              variant: AppButtonVariant.danger,
              height: 34.h,
              onPressed: () => _showLiveRejectDialog(context, bookingId),
            ),
          ),
          SizedBox(width: AppSpacingTokens.s8.w),
          Expanded(
            child: AppButton(
              text: AppStrings.approveRequest,
              icon: Icons.check_rounded,
              variant: AppButtonVariant.success,
              height: 34.h,
              onPressed: () => _showLiveApproveDialog(context, bookingId),
            ),
          ),
        ],
      );
    }

    return AppButton(
      text: AppStrings.markAsAttended,
      icon: Icons.done_all_rounded,
      variant: AppButtonVariant.primary,
      height: 34.h,
      onPressed: () {
        requestsCubit.markAsAttended(request.id, isCanteenOrder: isCanteen);
      },
    );
  }
}

class _LiveApproveExtensionDialog extends StatefulWidget {
  final BuildContext parentContext;
  final String bookingId;
  final int? requestedMinutes;
  final DashboardCubit dashboardCubit;
  final List<Booking> loadedBookings;

  const _LiveApproveExtensionDialog({
    required this.parentContext,
    required this.bookingId,
    required this.requestedMinutes,
    required this.dashboardCubit,
    required this.loadedBookings,
  });

  @override
  State<_LiveApproveExtensionDialog> createState() =>
      _LiveApproveExtensionDialogState();
}

class _LiveApproveExtensionDialogState
    extends State<_LiveApproveExtensionDialog> {
  bool _checking = true;
  bool _submitting = false;
  ExtensionAvailability _availability = const ExtensionAvailability.available();

  @override
  void initState() {
    super.initState();
    unawaited(_checkAvailability());
  }

  Future<void> _checkAvailability() async {
    final cleanId = widget.bookingId.trim().startsWith('ext_')
        ? widget.bookingId.trim().substring(4)
        : widget.bookingId.trim();

    // 1. Immediate local schedule check against loaded bookings on the same room
    Booking? current;
    for (final b in widget.loadedBookings) {
      if (b.id == cleanId) {
        current = b;
        break;
      }
    }
    final minutes = widget.requestedMinutes ?? 30;
    ExtensionAvailability result = const ExtensionAvailability.available();
    if (current != null && minutes > 0) {
      result = ExtensionAvailability.checkLocal(
        current: current,
        additionalMinutes: minutes,
        roomBookings: widget.loadedBookings,
      );
    }

    // 2. Authoritative server-side availability check (includes active holds & latest DB bookings)
    if (result.available && minutes > 0) {
      try {
        final rpc = await Supabase.instance.client.rpc(
          'check_booking_extension_availability',
          params: {'p_booking_id': cleanId, 'p_additional_minutes': minutes},
        );
        if (rpc is Map) {
          result = ExtensionAvailability.fromRpcJson(
            Map<String, dynamic>.from(rpc),
          );
        }
      } on Object {
        // Older local DB without the pre-check RPC still enforces conflicts on approve_booking_extension.
      }
    }

    if (!mounted) return;
    setState(() {
      _availability = result;
      _checking = false;
    });
  }

  String _formatConflictTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '--:--';
    final parts = raw.trim().split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      final now = DateTime.now();
      return DateFormat(
        'hh:mm a',
      ).format(DateTime(now.year, now.month, now.day, h, m));
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final hasConflict = !_checking && !_availability.available;
    final maxMins = _availability.maxAvailableMinutes;

    return AppDialog(
      title: AppStrings.approveExtensionTitle,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.text,
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          key: const ValueKey('approve-extension-confirm-btn'),
          text: AppStrings.approveRequest,
          variant: AppButtonVariant.success,
          isLoading: _submitting,
          onPressed: (_checking || hasConflict || _submitting)
              ? null
              : () async {
                  setState(() => _submitting = true);
                  final navigator = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(widget.parentContext);
                  final successColor = AppColorTokens.of(context).success;
                  final dangerColor = AppColorTokens.of(context).danger;
                  final success = await widget.dashboardCubit
                      .reviewExtensionRequest(
                        bookingId: widget.bookingId,
                        isApproved: true,
                      );
                  if (!mounted) return;
                  navigator.pop();
                  if (!messenger.mounted) return;
                  if (success) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(AppStrings.requestApproved),
                        backgroundColor: successColor,
                      ),
                    );
                  } else {
                    final err = widget.dashboardCubit.state.errorMessage;
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          (err != null && err.trim().isNotEmpty)
                              ? err
                              : AppStrings.extensionConflictGenericError,
                        ),
                        backgroundColor: dangerColor,
                      ),
                    );
                  }
                },
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.body(AppStrings.approveExtensionCostLabel, fontSize: 13.sp),
          if (_checking) ...[
            const SizedBox(height: AppSpacingTokens.s12),
            Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: tokens.accentInk,
                  ),
                ),
                const SizedBox(width: AppSpacingTokens.s8),
                Expanded(
                  child: AppText.body(
                    AppStrings.extensionConflictChecking,
                    fontSize: 12.sp,
                    color: tokens.ink2,
                  ),
                ),
              ],
            ),
          ] else if (hasConflict) ...[
            const SizedBox(height: AppSpacingTokens.s12),
            Container(
              key: const ValueKey('extension-conflict-warning'),
              padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
              decoration: BoxDecoration(
                color: tokens.danger.withValues(alpha: 0.12),
                borderRadius: AppRadiusTokens.controlBorderRadius,
                border: Border.all(color: tokens.danger),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.event_busy_rounded,
                    color: tokens.danger,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText.body(
                          _availability.conflictType == 'hold'
                              ? AppStrings.extensionConflictBlockedHold(
                                  _formatConflictTime(
                                    _availability.nextStartTime,
                                  ),
                                )
                              : AppStrings.extensionConflictBlocked(
                                  _formatConflictTime(
                                    _availability.nextStartTime,
                                  ),
                                ),
                          color: tokens.danger,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5.sp,
                        ),
                        const SizedBox(height: AppSpacingTokens.s4),
                        AppText.body(
                          (maxMins != null && maxMins > 0)
                              ? AppStrings.extensionConflictMaxMinutes(maxMins)
                              : AppStrings.extensionConflictNoMinutes,
                          color: tokens.ink,
                          fontSize: 12.sp,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LiveRejectExtensionDialog extends StatefulWidget {
  final BuildContext parentContext;
  final String bookingId;
  final DashboardCubit dashboardCubit;

  const _LiveRejectExtensionDialog({
    required this.parentContext,
    required this.bookingId,
    required this.dashboardCubit,
  });

  @override
  State<_LiveRejectExtensionDialog> createState() =>
      _LiveRejectExtensionDialogState();
}

class _LiveRejectExtensionDialogState
    extends State<_LiveRejectExtensionDialog> {
  bool _rejecting = false;
  late final TextEditingController _reasonController;

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController(
      text: AppStrings.noTimeAfterBooking,
    );
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: AppStrings.rejectExtensionTitle,
      maxWidth: 440.w,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.text,
          onPressed: _rejecting ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          text: AppStrings.rejectRequest,
          variant: AppButtonVariant.danger,
          isLoading: _rejecting,
          onPressed: _rejecting
              ? null
              : () async {
                  if (_rejecting) return;
                  setState(() => _rejecting = true);
                  final reason = _reasonController.text.trim();
                  final success = await widget.dashboardCubit
                      .reviewExtensionRequest(
                        bookingId: widget.bookingId,
                        isApproved: false,
                        reason: reason.isEmpty
                            ? AppStrings.rejectReasonDefault
                            : reason,
                      );
                  if (!context.mounted) return;
                  setState(() => _rejecting = false);
                  if (!success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppStrings.actionFailed)),
                    );
                    return;
                  }
                  Navigator.of(context).pop();
                  if (widget.parentContext.mounted) {
                    ScaffoldMessenger.of(widget.parentContext).showSnackBar(
                      SnackBar(
                        content: Text(AppStrings.requestRejected),
                        backgroundColor: AppColorTokens.of(
                          widget.parentContext,
                        ).danger,
                      ),
                    );
                  }
                },
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.body(AppStrings.rejectReasonLabel, fontSize: 13.sp),
          SizedBox(height: 10.h),
          AppTextField(
            controller: _reasonController,
            maxLines: 2,
            label: AppStrings.rejectionReasonField,
          ),
        ],
      ),
    );
  }
}
