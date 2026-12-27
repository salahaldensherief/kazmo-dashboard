import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';

/// Single constant for the cashier refund re-prompt interval (30 minutes).
/// Matches server-side `public.refund_reprompt_interval_minutes()`.
const int kRefundRepromptIntervalMinutes = 30;

/// Short fallback poll so a new refund request still appears promptly even if
/// Realtime delivery is temporarily disconnected.
const int kRefundFallbackPollSeconds = 45;

/// Always-visible cashier refund confirmation loop.
///
/// Loads open refund requests from `list_pending_lounge_refund_requests` so
/// unanswered refunds survive logout, shift close, and page reload. Re-asks on
/// a fixed 30-minute interval and whenever a new shift starts until answered.
class PendingRefundsPanel extends StatefulWidget {
  final Future<dynamic> Function(String, Map<String, dynamic>)? rpc;
  final String loungeId;
  final String? activeShiftId;

  const PendingRefundsPanel({
    super.key,
    required this.loungeId,
    this.activeShiftId,
    this.rpc,
  });

  @override
  State<PendingRefundsPanel> createState() => _PendingRefundsPanelState();
}

class _PendingRefundsPanelState extends State<PendingRefundsPanel> {
  Timer? _repromptTimer;
  Timer? _fallbackPollTimer;
  RealtimeChannel? _refundChannel;
  List<Map<String, dynamic>> _requests = const [];
  String? _busyRequestId;
  String? _lastShiftId;
  bool _needsRefresh = false;
  int _scope = 0;
  int _loadId = 0;

  Future<dynamic> _rpc(String name, Map<String, dynamic> params) =>
      widget.rpc?.call(name, params) ??
      Supabase.instance.client.rpc(name, params: params);

  @override
  void initState() {
    super.initState();
    _lastShiftId = widget.activeShiftId;
    unawaited(_loadPendingRefunds(isNewShift: false));
    _repromptTimer = Timer.periodic(
      const Duration(minutes: kRefundRepromptIntervalMinutes),
      (_) => unawaited(_loadPendingRefunds(isNewShift: false)),
    );
    _fallbackPollTimer = Timer.periodic(
      const Duration(seconds: kRefundFallbackPollSeconds),
      (_) => unawaited(_loadPendingRefunds(isNewShift: false)),
    );
    _subscribeRealtime();
  }

  void _subscribeRealtime() {
    final loungeId = widget.loungeId.trim();
    if (loungeId.isEmpty || widget.rpc != null) return;
    try {
      final client = Supabase.instance.client;
      _refundChannel = client
          .channel('public:customer_refund_requests:lounge_$loungeId')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'customer_refund_requests',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'lounge_id',
              value: loungeId,
            ),
            callback: (_) {
              if (mounted) {
                unawaited(_loadPendingRefunds(isNewShift: false));
              }
            },
          )
          .subscribe();
    } on Object {
      // Fallback poll above still refreshes pending refunds promptly.
    }
  }

  void _unsubscribeRealtime() {
    final channel = _refundChannel;
    _refundChannel = null;
    if (channel != null) {
      unawaited(Supabase.instance.client.removeChannel(channel));
    }
  }

  @override
  void didUpdateWidget(covariant PendingRefundsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shiftChanged =
        widget.activeShiftId != null && widget.activeShiftId != _lastShiftId;
    if (widget.loungeId != oldWidget.loungeId) {
      _scope++;
      _loadId++;
      _requests = const [];
      _needsRefresh = false;
      _busyRequestId = null;
      _unsubscribeRealtime();
      _subscribeRealtime();
    }
    if (widget.loungeId != oldWidget.loungeId || shiftChanged) {
      _lastShiftId = widget.activeShiftId;
      unawaited(_loadPendingRefunds(isNewShift: shiftChanged));
    }
  }

  @override
  void dispose() {
    _repromptTimer?.cancel();
    _fallbackPollTimer?.cancel();
    _unsubscribeRealtime();
    super.dispose();
  }

  Future<void> _loadPendingRefunds({required bool isNewShift}) async {
    final loadId = ++_loadId;
    final lounge = widget.loungeId;
    if (lounge.trim().isEmpty) return;
    try {
      final response = await _rpc('list_pending_lounge_refund_requests', {
        'p_lounge_id': lounge,
        'p_is_new_shift': isNewShift,
      });
      if (!mounted || loadId != _loadId) return;
      if (response is Map && response['items'] is List) {
        final items = (response['items'] as List)
            .whereType<Map>()
            .where((item) => item['lounge_id'] == lounge)
            .map((e) => Map<String, dynamic>.from(e))
            .toList(growable: false);
        setState(() {
          _requests = items;
          _needsRefresh = false;
        });
      } else {
        setState(() => _needsRefresh = true);
      }
    } on Object {
      if (mounted && loadId == _loadId) setState(() => _needsRefresh = true);
    }
  }

  Future<void> _respond(
    String requestId,
    String action, {
    String? rejectionReason,
  }) async {
    if (_busyRequestId != null || requestId.isEmpty) return;
    final scope = _scope;
    setState(() => _busyRequestId = requestId);
    try {
      final result = await _rpc('respond_to_refund_request', {
        'p_request_id': requestId,
        'p_action': action,
        if (rejectionReason != null && rejectionReason.trim().isNotEmpty)
          'p_rejection_reason': rejectionReason.trim(),
      });
      if (!mounted || scope != _scope) return;
      final expected = switch (action) {
        'yes' => 'returned',
        'reject' => 'rejected',
        _ => 'pending_cashier_confirmation',
      };
      if (result is! Map ||
          result['request_id'] != requestId ||
          result['status'] != expected) {
        throw const FormatException();
      }
      await _loadPendingRefunds(isNewShift: false);
    } on Object {
      if (!mounted || scope != _scope) return;
      _loadId++;
      setState(() => _needsRefresh = true);
    } finally {
      if (mounted && scope == _scope) setState(() => _busyRequestId = null);
    }
  }

  Future<void> _promptRejectReason(String requestId) async {
    final scope = _scope;
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.pendingRefundRejectTitle,
          style: AppTypographyTokens.title(
            color: AppColorTokens.of(dialogContext).ink,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: AppStrings.pendingRefundReasonHint,
          ),
        ),
        actions: [
          AppButton(
            text: 'cancel'.tr(),
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          AppButton(
            text: AppStrings.pendingRefundConfirmReject,
            variant: AppButtonVariant.danger,
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.of(dialogContext).pop(text);
            },
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || scope != _scope || reason == null || reason.isEmpty) return;
    await _respond(requestId, 'reject', rejectionReason: reason);
  }

  @override
  Widget build(BuildContext context) {
    if (_requests.isEmpty && !_needsRefresh) return const SizedBox.shrink();
    final tokens = AppColorTokens.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacingTokens.s12),
      padding: const EdgeInsets.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: tokens.warningSoft,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: tokens.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.payments_outlined, color: tokens.warning, size: 20),
              const SizedBox(width: AppSpacingTokens.s8),
              Expanded(
                child: Text(
                  AppStrings.pendingRefundsTitleCount(_requests.length),
                  style: AppTypographyTokens.title(color: tokens.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          if (_needsRefresh) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                AppStrings.refundRefreshRequired,
                style: AppTypographyTokens.bodyStrong(color: tokens.danger),
              ),
            ),
            AppButton(
              text: AppStrings.refreshRefunds,
              variant: AppButtonVariant.outlined,
              onPressed: () => _loadPendingRefunds(isNewShift: false),
            ),
          ] else
            for (final req in _requests) ...[
              _RefundRequestRow(
                request: req,
                busy: _busyRequestId == req['id']?.toString(),
                onYes: () => _respond(req['id']?.toString() ?? '', 'yes'),
                onNo: () => _respond(req['id']?.toString() ?? '', 'no'),
                onReject: () =>
                    _promptRejectReason(req['id']?.toString() ?? ''),
              ),
              const SizedBox(height: AppSpacingTokens.s8),
            ],
        ],
      ),
    );
  }
}

class _RefundRequestRow extends StatelessWidget {
  final Map<String, dynamic> request;
  final bool busy;
  final VoidCallback onYes;
  final VoidCallback onNo;
  final VoidCallback onReject;

  const _RefundRequestRow({
    required this.request,
    required this.busy,
    required this.onYes,
    required this.onNo,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final customerName = request['customer_name']?.toString() ?? 'عميل';
    final amount = (request['amount'] as num?)?.toDouble() ?? 0;
    final method = request['refund_method']?.toString() == 'lounge_credit'
        ? AppStrings.pendingRefundMethodCredit
        : AppStrings.pendingRefundMethodCash;
    final dueNow = request['due_for_prompt'] == true;

    return Container(
      padding: const EdgeInsets.all(AppSpacingTokens.s12),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.control),
        border: Border.all(color: dueNow ? tokens.warning : tokens.border),
      ),
      child: Wrap(
        spacing: AppSpacingTokens.s12,
        runSpacing: AppSpacingTokens.s8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$customerName — ${amount.toStringAsFixed(2)} ج.م ($method)',
                style: AppTypographyTokens.bodyStrong(color: tokens.ink),
              ),
              const SizedBox(height: AppSpacingTokens.s4),
              Text(
                AppStrings.pendingRefundAskReturned,
                style: AppTypographyTokens.caption(color: tokens.ink2),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                text: AppStrings.pendingRefundYesReturned,
                variant: AppButtonVariant.primary,
                isLoading: busy,
                onPressed: busy ? null : onYes,
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              AppButton(
                text: AppStrings.pendingRefundNotYet,
                variant: AppButtonVariant.outlined,
                onPressed: busy ? null : onNo,
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              AppButton(
                text: AppStrings.reject,
                variant: AppButtonVariant.danger,
                onPressed: busy ? null : onReject,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
