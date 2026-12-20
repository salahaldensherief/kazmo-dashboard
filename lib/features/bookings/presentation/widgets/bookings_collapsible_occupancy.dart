import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/room_occupancy_grid.dart';

class BookingsCollapsibleOccupancy extends StatefulWidget {
  final String loungeId;
  final bool initialExpanded;

  const BookingsCollapsibleOccupancy({
    super.key,
    required this.loungeId,
    this.initialExpanded = true,
  });

  @override
  State<BookingsCollapsibleOccupancy> createState() =>
      _BookingsCollapsibleOccupancyState();
}

class _BookingsCollapsibleOccupancyState
    extends State<BookingsCollapsibleOccupancy> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: AppRadiusTokens.cardBorderRadius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacingTokens.s16,
                  vertical: AppSpacingTokens.s12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: tokens.accentSoft,
                              borderRadius: AppRadiusTokens.controlBorderRadius,
                              border: Border.all(color: tokens.accentBorder),
                            ),
                            child: Icon(
                              Icons.dashboard_customize_outlined,
                              color: tokens.accentInk,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: AppSpacingTokens.s12),
                          Flexible(
                            child: Text(
                              AppStrings.devicesAndRoomsMap,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypographyTokens.title(
                                color: tokens.ink,
                                isArabic: isArabic,
                              ).copyWith(fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacingTokens.s12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacingTokens.s12,
                            vertical: AppSpacingTokens.s4,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surfaceSubtle,
                            borderRadius: AppRadiusTokens.pillBorderRadius,
                            border: Border.all(color: tokens.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _isExpanded
                                    ? 'hide_occupancy_map'.tr()
                                    : 'show_occupancy_map'.tr(),
                                style: AppTypographyTokens.caption(
                                  color: tokens.ink2,
                                  isArabic: isArabic,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: AppSpacingTokens.s4),
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: tokens.ink2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(color: tokens.border, height: 1),
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
              child: RoomOccupancyGrid(loungeId: widget.loungeId),
            ),
          ],
        ],
      ),
    );
  }
}
