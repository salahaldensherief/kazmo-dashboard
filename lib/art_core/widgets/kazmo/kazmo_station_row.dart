import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_device_chip.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_money_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_tag.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_timer_text.dart';

/// Dense Live Ops station row (`srow`) for running and upcoming sessions.
class KazmoStationRow extends StatelessWidget {
  const KazmoStationRow({
    super.key,
    required this.title,
    required this.kind,
    required this.platformLabel,
    required this.stateLabel,
    required this.stateTone,
    required this.customerName,
    required this.timeText,
    required this.amount,
    required this.currency,
    required this.manageLabel,
    this.openAreaLabel,
    this.onManage,
    this.collectLabel,
    this.onCollect,
  });

  final String title;
  final KazmoDeviceKind kind;
  final String platformLabel;
  final String? openAreaLabel;
  final String stateLabel;
  final KazmoTone stateTone;
  final String customerName;
  final String timeText;
  final String amount;
  final String currency;
  final String manageLabel;
  final VoidCallback? onManage;
  final String? collectLabel;
  final VoidCallback? onCollect;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    final stripeColor = switch (stateTone) {
      KazmoTone.danger => tokens.danger,
      KazmoTone.warning => tokens.warning,
      KazmoTone.success => tokens.success,
      KazmoTone.accent => tokens.accent,
      KazmoTone.neutral => tokens.borderStrong,
      KazmoTone.muted => tokens.border,
    };

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: stripeColor,
              borderRadius: AppRadiusTokens.pillBorderRadius,
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 540;
                if (isCompact) {
                  return _CompactRowContent(row: this, isArabic: isArabic);
                }
                return _WideRowContent(row: this, isArabic: isArabic);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WideRowContent extends StatelessWidget {
  const _WideRowContent({required this.row, required this.isArabic});

  final KazmoStationRow row;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      row.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.bodyStrong(
                        color: tokens.ink,
                        isArabic: isArabic,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                  KazmoTag(label: row.stateLabel, tone: row.stateTone),
                ],
              ),
              const SizedBox(height: 2),
              KazmoDeviceChip(
                kind: row.kind,
                platformLabel: row.platformLabel,
                openAreaLabel: row.openAreaLabel,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s12),
        Expanded(
          flex: 2,
          child: Text(
            row.customerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypographyTokens.body(
              color: tokens.ink2,
              isArabic: isArabic,
            ),
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s12),
        KazmoTimerText(row.timeText, size: 16, color: tokens.ink),
        const SizedBox(width: AppSpacingTokens.s16),
        KazmoMoneyText(amount: row.amount, currency: row.currency, size: 16),
        const SizedBox(width: AppSpacingTokens.s12),
        AppButton(
          text: row.manageLabel,
          variant: AppButtonVariant.outlined,
          height: 36,
          onPressed: row.onManage,
        ),
      ],
    );
  }
}

class _CompactRowContent extends StatelessWidget {
  const _CompactRowContent({required this.row, required this.isArabic});

  final KazmoStationRow row;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                row.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypographyTokens.bodyStrong(
                  color: tokens.ink,
                  isArabic: isArabic,
                ),
              ),
            ),
            const SizedBox(width: AppSpacingTokens.s8),
            KazmoTag(label: row.stateLabel, tone: row.stateTone),
          ],
        ),
        const SizedBox(height: AppSpacingTokens.s4),
        KazmoDeviceChip(
          kind: row.kind,
          platformLabel: row.platformLabel,
          openAreaLabel: row.openAreaLabel,
        ),
        const SizedBox(height: AppSpacingTokens.s8),
        Row(
          children: [
            Expanded(
              child: Text(
                row.customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypographyTokens.caption(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
            ),
            KazmoTimerText(row.timeText, size: 15, color: tokens.ink),
          ],
        ),
        const SizedBox(height: AppSpacingTokens.s8),
        Row(
          children: [
            KazmoMoneyText(
              amount: row.amount,
              currency: row.currency,
              size: 16,
            ),
            const Spacer(),
            AppButton(
              text: row.manageLabel,
              variant: AppButtonVariant.outlined,
              height: 40,
              onPressed: row.onManage,
            ),
          ],
        ),
      ],
    );
  }
}
