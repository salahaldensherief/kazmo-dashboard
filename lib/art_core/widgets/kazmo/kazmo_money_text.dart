import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

/// Displays a monetary amount + currency suffix in a single non-breaking LTR isolate.
/// Always defaults to [AppColorTokens.ink]; pass an explicit [color] only for real gains/losses.
class KazmoMoneyText extends StatelessWidget {
  const KazmoMoneyText({
    super.key,
    required this.amount,
    required this.currency,
    this.size = 20,
    this.currencySize,
    this.weight = FontWeight.w700,
    this.color,
    this.struck = false,
  });

  final String amount;
  final String currency;
  final double size;
  final double? currencySize;
  final FontWeight weight;
  final Color? color;
  final bool struck;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final effectiveColor = color ?? tokens.ink;
    final resolvedCurrencySize =
        currencySize ?? (size * 0.56).clamp(11.0, 14.0);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              amount,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style:
                  AppTypographyTokens.price(
                    color: effectiveColor,
                    isArabic: false,
                  ).copyWith(
                    fontSize: size,
                    fontWeight: weight,
                    height: 1.05,
                    letterSpacing: -0.3,
                    decoration: struck ? TextDecoration.lineThrough : null,
                    decorationColor: effectiveColor,
                  ),
            ),
          ),
          if (currency.isNotEmpty) ...[
            const SizedBox(width: AppSpacingTokens.s4),
            Text(
              currency,
              maxLines: 1,
              softWrap: false,
              style: AppTypographyTokens.label(
                color: struck ? tokens.inkMuted : tokens.ink2,
                isArabic: currency.contains('ج'),
              ).copyWith(fontSize: resolvedCurrencySize, height: 1.0),
            ),
          ],
        ],
      ),
    );
  }
}
