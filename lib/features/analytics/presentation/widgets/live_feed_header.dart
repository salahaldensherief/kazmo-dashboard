import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/theme/app_radius_tokens.dart';
import '../../../../art_core/theme/app_typography_tokens.dart';

class LiveFeedHeader extends StatelessWidget {
  final int activeCount;
  final bool isLoading;

  const LiveFeedHeader({
    super.key,
    required this.activeCount,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final hasActive = activeCount > 0;
    final tone = hasActive ? colors.success : colors.accentInk;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hasActive ? colors.successSoft : colors.accentSoft,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: tone.withValues(alpha: 0.34)),
                ),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: tone,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: tone.withValues(alpha: 0.55),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  AppStrings.activeSessions,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypographyTokens.title(
                    color: colors.ink,
                    isArabic: isArabic,
                  ).copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: hasActive ? colors.successSoft : colors.surfaceSubtle,
                  borderRadius: AppRadiusTokens.pillBorderRadius,
                  border: Border.all(
                    color: hasActive
                        ? colors.success.withValues(alpha: 0.34)
                        : colors.border,
                  ),
                ),
                child: Text(
                  '$activeCount',
                  style: TextStyle(
                    color: hasActive ? colors.success : colors.ink2,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isLoading)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }
}
