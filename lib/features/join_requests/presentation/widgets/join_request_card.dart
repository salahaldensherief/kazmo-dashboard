import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/theme/app_radius_tokens.dart';
import '../../../../art_core/theme/app_spacing_tokens.dart';
import '../../../../art_core/theme/app_typography_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/status_badge.dart';
import '../../domain/entities/join_request_status.dart';
import '../../domain/entities/lounge_join_request.dart';
import 'join_request_whatsapp_dialog.dart';

class JoinRequestCard extends StatelessWidget {
  final LoungeJoinRequest request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const JoinRequestCard({
    super.key,
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = context.locale.languageCode == 'ar';
    final isPending = request.status == JoinRequestStatus.pending;
    final address = request.address;
    final notes = request.notes;
    final rejectionReason = request.rejectionReason;
    final statusLabel = 'join_request_status_${request.status.name}'.tr();

    final badge = switch (request.status) {
      JoinRequestStatus.approved => StatusBadge.success(statusLabel),
      JoinRequestStatus.rejected => StatusBadge.danger(statusLabel),
      JoinRequestStatus.pending => StatusBadge.warning(statusLabel),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.loungeName,
                  style: AppTypographyTokens.title(
                    color: colors.ink,
                    isArabic: isArabic,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              badge,
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          Text(
            '${request.ownerName} • ${request.email} • ${request.phone}',
            style: AppTypographyTokens.body(
              color: colors.inkSecondary,
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: AppSpacingTokens.s4),
          Text(
            address != null && address.isNotEmpty
                ? '${request.city} — $address'
                : request.city,
            style: AppTypographyTokens.caption(
              color: colors.inkMuted,
              isArabic: isArabic,
            ),
          ),
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacingTokens.s8),
            Text(
              notes,
              style: AppTypographyTokens.body(
                color: colors.ink,
                isArabic: isArabic,
              ),
            ),
          ],
          if (rejectionReason != null && rejectionReason.isNotEmpty) ...[
            const SizedBox(height: AppSpacingTokens.s8),
            Text(
              '${'join_request_rejection_reason'.tr()}: $rejectionReason',
              style: AppTypographyTokens.caption(
                color: colors.danger,
                isArabic: isArabic,
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: AppSpacingTokens.s12),
            Wrap(
              spacing: AppSpacingTokens.s8,
              runSpacing: AppSpacingTokens.s8,
              children: [
                AppButton(
                  text: 'join_request_approve_btn'.tr(),
                  variant: AppButtonVariant.primary,
                  icon: Icons.check_circle_outline,
                  onPressed: onApprove,
                ),
                AppButton(
                  text: 'join_request_reject_btn'.tr(),
                  variant: AppButtonVariant.danger,
                  icon: Icons.cancel_outlined,
                  onPressed: onReject,
                ),
                AppButton(
                  text: 'join_request_whatsapp_btn'.tr(),
                  variant: AppButtonVariant.outlined,
                  icon: Icons.chat_outlined,
                  onPressed: () => JoinRequestWhatsappDialog.openDirectChat(
                    context,
                    phone: request.phone,
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: AppSpacingTokens.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                text: 'join_request_whatsapp_btn'.tr(),
                variant: AppButtonVariant.outlined,
                icon: Icons.chat_outlined,
                onPressed: () => JoinRequestWhatsappDialog.openDirectChat(
                  context,
                  phone: request.phone,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
