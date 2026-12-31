import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';

class VenueTypeStep extends StatelessWidget {
  final bool isChain;
  final ValueChanged<bool> onTypeChanged;
  final TextEditingController brandNameController;
  final TextEditingController branchesCountController;
  final TextEditingController branchNameController;

  const VenueTypeStep({
    super.key,
    required this.isChain,
    required this.onTypeChanged,
    required this.brandNameController,
    required this.branchesCountController,
    required this.branchNameController,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.venueTypeStepTitle,
          style: AppTypographyTokens.heading(
            color: tokens.ink,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.venueTypeStepSubtitle,
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 550;
            final singleCard = _buildTypeCard(
              context: context,
              title: AppStrings.singleVenue,
              description: AppStrings.singleVenueDesc,
              icon: Icons.storefront_rounded,
              isSelected: !isChain,
              onTap: () => onTypeChanged(false),
            );
            final chainCard = _buildTypeCard(
              context: context,
              title: AppStrings.multiBranchChain,
              description: AppStrings.multiBranchChainDesc,
              icon: Icons.account_tree_rounded,
              isSelected: isChain,
              onTap: () => onTypeChanged(true),
            );

            if (isNarrow) {
              return Column(
                children: [
                  singleCard,
                  const SizedBox(height: AppSpacingTokens.s16),
                  chainCard,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: singleCard),
                const SizedBox(width: AppSpacingTokens.s16),
                Expanded(child: chainCard),
              ],
            );
          },
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeInOut,
          child: isChain
              ? Container(
                  margin: const EdgeInsetsDirectional.only(
                    top: AppSpacingTokens.s24,
                  ),
                  padding: const EdgeInsetsDirectional.all(20),
                  decoration: BoxDecoration(
                    color: tokens.surfaceSubtle,
                    borderRadius: AppRadiusTokens.cardBorderRadius,
                    border: Border.all(color: tokens.accentBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: tokens.accentInk,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacingTokens.s8),
                          Text(
                            AppStrings.multiBranchChain,
                            style: AppTypographyTokens.title(
                              color: tokens.accentInk,
                              isArabic: isArabic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacingTokens.s16),
                      AppTextField(
                        fontSize: 15,
                        label: AppStrings.brandName,
                        hintText: AppStrings.brandNameHint,
                        controller: brandNameController,
                      ),
                      const SizedBox(height: AppSpacingTokens.s16),
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: AppTextField(
                              fontSize: 15,
                              label: AppStrings.branchesCount,
                              hintText: AppStrings.branchesCountHint,
                              controller: branchesCountController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacingTokens.s16),
                          Expanded(
                            flex: 2,
                            child: AppTextField(
                              fontSize: 15,
                              label: AppStrings.branchName,
                              hintText: AppStrings.branchNameHint,
                              controller: branchNameController,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildTypeCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Material(
      color: isSelected ? tokens.accentSoft : tokens.surface,
      borderRadius: AppRadiusTokens.cardBorderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 140),
          padding: const EdgeInsetsDirectional.all(20),
          decoration: BoxDecoration(
            borderRadius: AppRadiusTokens.cardBorderRadius,
            border: Border.all(
              color: isSelected ? tokens.accent : tokens.border,
              width: isSelected ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? tokens.accent.withValues(alpha: 0.14)
                          : tokens.surfaceSubtle,
                      borderRadius: AppRadiusTokens.controlBorderRadius,
                    ),
                    child: Icon(
                      icon,
                      color: isSelected ? tokens.accentInk : tokens.ink2,
                      size: 22,
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? tokens.accent
                          : AppColorTokens.of(context).surface.withAlpha(0),
                      border: Border.all(
                        color: isSelected
                            ? tokens.accent
                            : tokens.borderControl,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? Icon(Icons.check, size: 15, color: tokens.onAccent)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s16),
              Text(
                title,
                style: AppTypographyTokens.title(
                  color: isSelected ? tokens.accentInk : tokens.ink,
                  isArabic: isArabic,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: AppTypographyTokens.caption(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
