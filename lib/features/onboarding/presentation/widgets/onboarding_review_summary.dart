import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';

import '../cubit/onboarding_state.dart';

class OnboardingReviewSummary extends StatelessWidget {
  final OnboardingState state;
  final String ownerName;
  final String ownerEmail;
  final bool hasMainImage;
  final bool hasIdentity;
  final bool hasBusinessDocument;
  final bool confirmed;
  final ValueChanged<bool> onConfirmed;

  const OnboardingReviewSummary({
    super.key,
    required this.state,
    required this.ownerName,
    required this.ownerEmail,
    required this.hasMainImage,
    required this.hasIdentity,
    required this.hasBusinessDocument,
    required this.confirmed,
    required this.onConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final draft = state.draft;
    final arabic = context.locale.languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'onboarding_review.title'.tr(),
          style: AppTypographyTokens.heading(
            color: tokens.ink,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s8),
        Text(
          'onboarding_review.notice'.tr(),
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        _SummaryCard(
          children: [
            _line(
              context,
              'onboarding_review.owner'.tr(args: [ownerName, ownerEmail]),
            ),
            _line(
              context,
              'onboarding_review.lounge'.tr(
                args: [arabic ? draft.name : draft.nameEn],
              ),
            ),
            if ((arabic ? draft.description : draft.descriptionEn).isNotEmpty)
              _line(context, arabic ? draft.description : draft.descriptionEn),
            _line(
              context,
              'onboarding_review.contact'.tr(args: [draft.contactPhone]),
            ),
            _line(
              context,
              'onboarding_review.address'.tr(args: [draft.city, draft.address]),
            ),
            _line(
              context,
              'onboarding_review.hours'.tr(
                args: [draft.opensAt, draft.closesAt],
              ),
            ),
            if (draft.walletPhone.isNotEmpty)
              _line(
                context,
                '${'onboarding_payment.wallet'.tr()}: ${draft.walletPhone}',
              ),
            if (draft.instapayAccount.isNotEmpty)
              _line(
                context,
                '${'onboarding_payment.instapay'.tr()}: ${draft.instapayAccount}',
              ),
          ],
        ),
        const SizedBox(height: AppSpacingTokens.s12),
        _SummaryCard(
          children: [
            KazmoSectionHeader(
              title: 'onboarding_review.rooms'.tr(),
              count: state.rooms.length,
            ),
            const SizedBox(height: AppSpacingTokens.s8),
            for (final room in state.rooms)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacingTokens.s4,
                ),
                child: Text(
                  'onboarding_review.room'.tr(
                    args: [
                      arabic ? room.nameAr : room.nameEn,
                      room.maxCapacity.toString(),
                      room.hourlyRateSingle.toStringAsFixed(2),
                      room.hourlyRateMulti.toStringAsFixed(2),
                    ],
                  ),
                  style: AppTypographyTokens.caption(
                    color: tokens.ink2,
                    isArabic: isArabic,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacingTokens.s8),
            Text(
              'onboarding_review.products'.tr(
                args: [state.extras.length.toString()],
              ),
              style: AppTypographyTokens.label(
                color: tokens.ink,
                isArabic: isArabic,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacingTokens.s12),
        _SummaryCard(
          children: [
            Text(
              'onboarding_review.attachments'.tr(
                args: [
                  (hasMainImage
                          ? 'onboarding_review.selected'
                          : 'onboarding_review.missing')
                      .tr(),
                  (hasIdentity
                          ? 'onboarding_review.selected'
                          : 'onboarding_review.missing')
                      .tr(),
                  (hasBusinessDocument
                          ? 'onboarding_review.selected'
                          : 'onboarding_review.optional')
                      .tr(),
                ],
              ),
              style: AppTypographyTokens.caption(
                color: tokens.ink2,
                isArabic: isArabic,
              ),
            ),
            const SizedBox(height: AppSpacingTokens.s8),
            Wrap(
              spacing: AppSpacingTokens.s8,
              runSpacing: AppSpacingTokens.s8,
              children: [
                KazmoTag(
                  label:
                      (hasMainImage
                              ? 'onboarding_review.selected'
                              : 'onboarding_review.missing')
                          .tr(),
                  tone: hasMainImage ? KazmoTone.success : KazmoTone.warning,
                  icon: Icons.image_outlined,
                ),
                KazmoTag(
                  label:
                      (hasIdentity
                              ? 'onboarding_review.selected'
                              : 'onboarding_review.missing')
                          .tr(),
                  tone: hasIdentity ? KazmoTone.success : KazmoTone.warning,
                  icon: Icons.badge_outlined,
                ),
                KazmoTag(
                  label:
                      (hasBusinessDocument
                              ? 'onboarding_review.selected'
                              : 'onboarding_review.optional')
                          .tr(),
                  tone: hasBusinessDocument
                      ? KazmoTone.success
                      : KazmoTone.muted,
                  icon: Icons.description_outlined,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        Container(
          decoration: BoxDecoration(
            color: confirmed ? tokens.accentSoft : tokens.surfaceSubtle,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            border: Border.all(
              color: confirmed ? tokens.accentBorder : tokens.border,
            ),
          ),
          child: Material(
            color: AppColorTokens.of(context).surface.withAlpha(0),
            child: CheckboxListTile(
              key: const ValueKey('onboarding-review-consent'),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadiusTokens.controlBorderRadius,
              ),
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacingTokens.s12,
                vertical: AppSpacingTokens.s4,
              ),
              value: confirmed,
              title: Text(
                'onboarding_review.consent'.tr(),
                style: AppTypographyTokens.label(
                  color: tokens.ink,
                  isArabic: isArabic,
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (value) => onConfirmed(value == true),
            ),
          ),
        ),
      ],
    );
  }

  Widget _line(BuildContext context, String text) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacingTokens.s4),
      child: Text(
        text,
        style: AppTypographyTokens.caption(
          color: tokens.ink,
          isArabic: isArabic,
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
