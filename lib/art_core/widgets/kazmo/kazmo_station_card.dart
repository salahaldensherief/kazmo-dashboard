import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_device_chip.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_device_stage.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_money_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_reason_line.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo_tag.dart';

/// Counter v3 Live Ops station card matching `docs/design/kazmo/figma-spec/src/30-live-ops.js`:
/// title + state tag -> platform + Open Area badge -> DeviceStage -> who/money -> actions.
class KazmoStationCard extends StatelessWidget {
  const KazmoStationCard({
    super.key,
    required this.title,
    required this.stateLabel,
    required this.stateTone,
    required this.kind,
    required this.platformLabel,
    required this.counterLabel,
    required this.counterValue,
    required this.customerName,
    required this.customerMeta,
    required this.dueLabel,
    required this.amount,
    required this.currency,
    required this.manageLabel,
    required this.collectLabel,
    this.openAreaLabel,
    this.counterSub,
    this.onManage,
    this.onCollect,
    this.collectDisabledReason,
    this.isPrimaryCollect = true,
  });

  final String title;
  final String stateLabel;
  final KazmoTone stateTone;
  final KazmoDeviceKind kind;
  final String platformLabel;
  final String? openAreaLabel;
  final String counterLabel;
  final String counterValue;
  final String? counterSub;
  final String customerName;
  final String customerMeta;
  final String dueLabel;
  final String amount;
  final String currency;
  final String manageLabel;
  final String collectLabel;
  final VoidCallback? onManage;
  final VoidCallback? onCollect;
  final String? collectDisabledReason;
  final bool isPrimaryCollect;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final isOvertime = stateTone == KazmoTone.danger;
    final reason = collectDisabledReason;
    final canCollect = onCollect != null && reason == null;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s16,
        vertical: AppSpacingTokens.s8,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(
          color: isOvertime
              ? tokens.danger.withValues(alpha: 0.45)
              : tokens.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypographyTokens.title(
                    color: tokens.ink,
                    isArabic: isArabic,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              KazmoTag(label: stateLabel, tone: stateTone, showDot: isOvertime),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s4),
          KazmoDeviceChip(
            kind: kind,
            platformLabel: platformLabel,
            openAreaLabel: openAreaLabel,
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          KazmoDeviceStage(
            kind: kind,
            tone: stateTone,
            counterLabel: counterLabel,
            counterValue: counterValue,
            counterSub: counterSub,
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: tokens.surfaceSubtle,
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 18,
                  color: tokens.ink2,
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.bodyStrong(
                        color: tokens.ink,
                        isArabic: isArabic,
                      ),
                    ),
                    Text(
                      customerMeta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.caption(
                        color: tokens.ink2,
                        isArabic: isArabic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      dueLabel,
                      maxLines: 2,
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.overline(
                        color: tokens.warning,
                        isArabic: isArabic,
                      ),
                    ),
                    KazmoMoneyText(
                      amount: amount,
                      currency: currency,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s8),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: AppButton(
                  text: manageLabel,
                  variant: AppButtonVariant.outlined,
                  height: 44,
                  onPressed: onManage,
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s8),
              Expanded(
                flex: 3,
                child: AppButton(
                  text: collectLabel,
                  icon: canCollect
                      ? Icons.payments_outlined
                      : Icons.lock_outline_rounded,
                  variant: isPrimaryCollect && canCollect
                      ? AppButtonVariant.primary
                      : AppButtonVariant.outlined,
                  height: 44,
                  onPressed: canCollect ? onCollect : null,
                ),
              ),
            ],
          ),
          if (reason != null && reason.isNotEmpty) ...[
            const SizedBox(height: AppSpacingTokens.s8),
            KazmoReasonLine(message: reason),
          ],
        ],
      ),
    );
  }
}
