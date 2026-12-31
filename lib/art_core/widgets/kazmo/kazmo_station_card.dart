import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_device_chip.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_device_stage.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_money_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_reason_line.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_tag.dart';

/// Counter v3 Live Ops station card with semantic top accent bar and smooth hover border.
class KazmoStationCard extends StatefulWidget {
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
  State<KazmoStationCard> createState() => _KazmoStationCardState();
}

class _KazmoStationCardState extends State<KazmoStationCard> {
  bool _hovered = false;

  Color _toneStripeColor(AppColorTokens tokens) => switch (widget.stateTone) {
    KazmoTone.danger => tokens.danger,
    KazmoTone.warning => tokens.warning,
    KazmoTone.success => tokens.success,
    KazmoTone.accent => tokens.accent,
    KazmoTone.neutral => tokens.borderStrong,
    KazmoTone.muted => tokens.border,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final isOvertime = widget.stateTone == KazmoTone.danger;
    final reason = widget.collectDisabledReason;
    final canCollect = widget.onCollect != null && reason == null;
    final stripeColor = _toneStripeColor(tokens);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: AppRadiusTokens.cardBorderRadius,
          border: Border.all(
            color: isOvertime
                ? tokens.danger.withValues(alpha: _hovered ? 0.72 : 0.48)
                : _hovered
                ? tokens.borderStrong
                : tokens.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(height: 3, color: stripeColor),
            Padding(
              padding: const EdgeInsets.all(AppSpacingTokens.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypographyTokens.title(
                            color: tokens.ink,
                            isArabic: isArabic,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: AppSpacingTokens.s8),
                      KazmoTag(
                        label: widget.stateLabel,
                        tone: widget.stateTone,
                        showDot: isOvertime,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacingTokens.s4),
                  KazmoDeviceChip(
                    kind: widget.kind,
                    platformLabel: widget.platformLabel,
                    openAreaLabel: widget.openAreaLabel,
                  ),
                  const SizedBox(height: AppSpacingTokens.s12),
                  KazmoDeviceStage(
                    kind: widget.kind,
                    tone: widget.stateTone,
                    counterLabel: widget.counterLabel,
                    counterValue: widget.counterValue,
                    counterSub: widget.counterSub,
                  ),
                  const SizedBox(height: AppSpacingTokens.s12),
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
                              widget.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypographyTokens.bodyStrong(
                                color: tokens.ink,
                                isArabic: isArabic,
                              ),
                            ),
                            Text(
                              widget.customerMeta,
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
                              widget.dueLabel,
                              maxLines: 2,
                              textAlign: TextAlign.end,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypographyTokens.overline(
                                color: tokens.warning,
                                isArabic: isArabic,
                              ),
                            ),
                            KazmoMoneyText(
                              amount: widget.amount,
                              currency: widget.currency,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacingTokens.s12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          text: widget.manageLabel,
                          variant: AppButtonVariant.outlined,
                          height: 44,
                          onPressed: widget.onManage,
                        ),
                      ),
                      const SizedBox(width: AppSpacingTokens.s8),
                      Expanded(
                        flex: 3,
                        child: AppButton(
                          text: widget.collectLabel,
                          icon: canCollect
                              ? Icons.payments_outlined
                              : Icons.lock_outline_rounded,
                          variant: widget.isPrimaryCollect && canCollect
                              ? AppButtonVariant.primary
                              : AppButtonVariant.outlined,
                          height: 44,
                          onPressed: canCollect ? widget.onCollect : null,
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
            ),
          ],
        ),
      ),
    );
  }
}
