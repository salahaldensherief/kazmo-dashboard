import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_dialog.dart';
import '../../../../art_core/widgets/app_text_field.dart';
import '../../../../art_core/widgets/data_table_widget.dart';
import '../../../../art_core/widgets/status_badge.dart';
import '../../domain/entities/tournament_participant_entity.dart';
import '../../domain/entities/tournament_entity.dart';
import 'payment_receipt_dialog.dart';

class TournamentParticipantsTable extends StatelessWidget {
  final List<TournamentParticipantEntity> participants;
  final TournamentStatus? tournamentStatus;
  final Function(TournamentParticipantEntity) onApprovePayment;
  final Function(TournamentParticipantEntity, String reason) onRejectPayment;
  final Function(TournamentParticipantEntity) onRecordCash;
  final Function(TournamentParticipantEntity) onCheckIn;
  final Function(TournamentParticipantEntity)? onWithdraw;
  final VoidCallback? onPromoteWaitlist;

  const TournamentParticipantsTable({
    super.key,
    required this.participants,
    this.tournamentStatus,
    required this.onApprovePayment,
    required this.onRejectPayment,
    required this.onRecordCash,
    required this.onCheckIn,
    this.onWithdraw,
    this.onPromoteWaitlist,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (participants.isEmpty) {
      return Container(
        padding: EdgeInsets.all(40.r),
        decoration: BoxDecoration(
          color: AppColorTokens.of(context).surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColorTokens.of(context).border),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.people_outline,
                size: 48.r,
                color: AppColorTokens.of(context).ink2,
              ),
              SizedBox(height: 12.h),
              Text(
                AppStrings.users,
                style: TextStyle(
                  color: AppColorTokens.of(context).ink2,
                  fontSize: 16.sp,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final dateFormat = DateFormat('yyyy/MM/dd hh:mm a');
    final waitlistCount = participants.where((p) => p.isWaitlist).length;
    final isCompact = MediaQuery.sizeOf(context).width < 700;
    final promoteWaitlist = onPromoteWaitlist;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onPromoteWaitlist != null || waitlistCount > 0) ...[
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Wrap(
              spacing: 12.w,
              runSpacing: 8.h,
              children: [
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    Text(
                      'tournament_participants_count'.tr(
                        args: [(participants.length).toString()],
                      ),
                      style: TextStyle(
                        color: AppColorTokens.of(context).ink,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (waitlistCount > 0) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorTokens.of(context).warning.withAlpha(30),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColorTokens.of(context).warning),
                        ),
                        child: Text(
                          'tournament_waitlist_count'.tr(
                            args: [(waitlistCount).toString()],
                          ),
                          style: TextStyle(
                            color: AppColorTokens.of(context).warning,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (promoteWaitlist != null && waitlistCount > 0)
                  AppButton(
                    text: 'promote_from_waitlist'.tr(),
                    icon: Icons.arrow_upward_rounded,
                    backgroundColor: AppColorTokens.of(context).warning,
                    fontSize: 12.sp,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    onPressed: promoteWaitlist,
                  ),
              ],
            ),
          ),
        ],
        if (isCompact)
          Expanded(
            child: ListView.separated(
              itemCount: participants.length,
              separatorBuilder: (context, index) => SizedBox(height: 8.h),
              itemBuilder: (context, index) {
                final p = participants[index];
                return Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: AppColorTokens.of(context).surface,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColorTokens.of(context).border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.userName,
                              style: TextStyle(
                                color: AppColorTokens.of(context).ink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          _buildPaymentBadge(context, p.paymentStatus),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        p.userPhone ?? '--',
                        style: TextStyle(color: AppColorTokens.of(context).ink2),
                      ),
                      Text(
                        dateFormat.format(p.registeredAt),
                        style: TextStyle(color: AppColorTokens.of(context).ink2),
                      ),
                      if (p.isWaitlist)
                        Text(
                          AppStrings.waitlistLabel,
                          style: TextStyle(color: AppColorTokens.of(context).warning),
                        ),
                      if (p.isCheckedIn)
                        Text(
                          AppStrings.attended,
                          style: TextStyle(color: AppColorTokens.of(context).success),
                        ),
                      Divider(height: 20.h, color: AppColorTokens.of(context).border),
                      _buildActions(context, p),
                    ],
                  ),
                );
              },
            ),
          )
        else
          Expanded(
            child: SingleChildScrollView(
              child: DataTableWidget(
                columns: [
                  AppStrings.customerName,
                  AppStrings.phoneNumber,
                  AppStrings.payment,
                  AppStrings.checkIn,
                  AppStrings.date,
                  AppStrings.actions,
                ],
                rows: participants.map((p) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColorTokens.of(context).accentInk.withAlpha(40),
                              child: Text(
                                p.userName.isNotEmpty
                                    ? p.userName[0].toUpperCase()
                                    : 'P',
                                style: TextStyle(
                                  color: AppColorTokens.of(context).accentInk,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  p.userName,
                                  style: TextStyle(
                                    color: AppColorTokens.of(context).ink,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (p.isWaitlist)
                                  Text(
                                    AppStrings.waitlistLabel,
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).warning,
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text(
                          p.userPhone ?? '--',
                          style: TextStyle(
                            color: AppColorTokens.of(context).ink2,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                      DataCell(_buildPaymentBadge(context, p.paymentStatus)),
                      DataCell(
                        p.isCheckedIn
                            ? Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: AppColorTokens.of(context).success,
                                    size: 18,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    AppStrings.attended,
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).success,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                AppStrings.notCheckedIn,
                                style: TextStyle(
                                  color: AppColorTokens.of(context).ink2,
                                  fontSize: 13.sp,
                                ),
                              ),
                      ),
                      DataCell(
                        Text(
                          dateFormat.format(p.registeredAt),
                          style: TextStyle(
                            color: AppColorTokens.of(context).ink2,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                      DataCell(_buildActions(context, p)),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActions(BuildContext context, TournamentParticipantEntity p) {
    final receiptPath = p.receiptPath;
    final hasReceipt = receiptPath != null && receiptPath.isNotEmpty;
    final withdrawCallback = onWithdraw;
    final isPaymentActionable =
        !p.isPaymentApproved &&
        !p.isWithdrawn &&
        !p.isExpired &&
        p.participantStatus != ParticipantStatus.cancelled;

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        if (hasReceipt)
          AppButton(
            text: AppStrings.reviewReceipt,
            variant: AppButtonVariant.outlined,
            fontSize: 12.sp,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            onPressed: () => showDialog(
              context: context,
              builder: (ctx) => PaymentReceiptDialog(
                participant: p,
                onApprove: () => onApprovePayment(p),
                onReject: (reason) => onRejectPayment(p, reason),
              ),
            ),
          )
        else if (isPaymentActionable) ...[
          AppButton(
            text: p.canRecordCash
                ? AppStrings.cashPayment
                : AppStrings.approvePayment,
            variant: AppButtonVariant.success,
            fontSize: 12.sp,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            onPressed: () =>
                p.canRecordCash ? onRecordCash(p) : onApprovePayment(p),
          ),
          AppButton(
            text: AppStrings.rejectPayment,
            variant: AppButtonVariant.danger,
            fontSize: 12.sp,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            onPressed: () => _showRejectPaymentDialog(context, p),
          ),
        ],
        if (p.isPaymentApproved && p.isConfirmed && !p.isCheckedIn)
          AppButton(
            text: AppStrings.checkIn,
            variant: AppButtonVariant.success,
            fontSize: 12.sp,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            onPressed: () => onCheckIn(p),
          ),
        if (withdrawCallback != null &&
            p.canWithdraw &&
            tournamentStatus != null &&
            const {
              TournamentStatus.draft,
              TournamentStatus.published,
              TournamentStatus.registrationOpen,
              TournamentStatus.registrationClosed,
              TournamentStatus.checkInOpen,
              TournamentStatus.checkInClosed,
            }.contains(tournamentStatus))
          AppButton(
            text: AppStrings.withdraw,
            variant: AppButtonVariant.danger,
            fontSize: 12.sp,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            onPressed: () => withdrawCallback(p),
          ),
      ],
    );
  }

  void _showRejectPaymentDialog(
    BuildContext context,
    TournamentParticipantEntity participant,
  ) {
    var reason = '';
    showDialog(
      context: context,
      builder: (ctx) => AppDialog(
        title: '${AppStrings.rejectPayment} - ${participant.userName}',
        width: 440.w,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(ctx),
          ),
          SizedBox(width: 12.w),
          AppButton(
            text: AppStrings.rejectPayment,
            variant: AppButtonVariant.danger,
            onPressed: () {
              final trimmed = reason.trim();
              if (trimmed.isEmpty) return;
              Navigator.pop(ctx);
              onRejectPayment(participant, trimmed);
            },
          ),
        ],
        child: AppTextField(
          label: AppStrings.reasonOrNote,
          hintText: AppStrings.reasonHint,
          maxLines: 2,
          onChanged: (value) => reason = value,
        ),
      ),
    );
  }

  Widget _buildPaymentBadge(
    BuildContext context,
    ParticipantPaymentStatus status,
  ) {
    switch (status) {
      case ParticipantPaymentStatus.approved:
        return StatusBadge(text: AppStrings.approved, color: AppColorTokens.of(context).success);
      case ParticipantPaymentStatus.rejected:
        return StatusBadge(text: AppStrings.reject, color: AppColorTokens.of(context).danger);
      case ParticipantPaymentStatus.cashPending:
        return StatusBadge(text: AppStrings.pending, color: AppColorTokens.of(context).warning);
      case ParticipantPaymentStatus.pending:
        return StatusBadge(text: AppStrings.pending, color: AppColorTokens.of(context).warning);
      case ParticipantPaymentStatus.unpaid:
        return StatusBadge(text: AppStrings.unpaid, color: AppColorTokens.of(context).warning);
      case ParticipantPaymentStatus.refundPending:
        return StatusBadge(
          text: 'tournament_refund_pending'.tr(),
          color: AppColorTokens.of(context).warning,
        );
      case ParticipantPaymentStatus.cancelled:
        return StatusBadge(
          text: AppStrings.cancelled,
          color: AppColorTokens.of(context).ink2,
        );
      case ParticipantPaymentStatus.unknown:
        return StatusBadge(
          text: 'tournament_payment_unknown'.tr(),
          color: AppColorTokens.of(context).ink2,
        );
    }
  }
}
