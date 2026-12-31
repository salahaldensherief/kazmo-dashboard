import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_state.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/live_requests_feed.dart';

class BookingsRequestsSidebar extends StatelessWidget {
  final bool isDrawer;
  final VoidCallback? onCloseDrawer;

  const BookingsRequestsSidebar({
    super.key,
    this.isDrawer = false,
    this.onCloseDrawer,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    if (isDrawer) {
      return Drawer(
        backgroundColor: tokens.surface,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.clientRequestsAndAlerts,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypographyTokens.title(
                          color: tokens.ink,
                          isArabic: isArabic,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: tokens.ink2),
                      onPressed: onCloseDrawer,
                    ),
                  ],
                ),
              ),
              Divider(color: tokens.border, height: 1),
              const Expanded(child: RepaintBoundary(child: LiveRequestsFeed())),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: tokens.border),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacingTokens.s16,
              vertical: AppSpacingTokens.s12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsetsDirectional.all(6),
                        decoration: BoxDecoration(
                          color: tokens.warningSoft,
                          borderRadius: AppRadiusTokens.controlBorderRadius,
                        ),
                        child: Icon(
                          Icons.bolt_rounded,
                          color: tokens.warning,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: AppSpacingTokens.s8),
                      Expanded(
                        child: Text(
                          AppStrings.clientRequestsAndAlerts,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypographyTokens.label(
                            color: tokens.ink,
                            isArabic: isArabic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                BlocSelector<ClientRequestsCubit, ClientRequestsState, int>(
                  selector: (state) => state.unreadCount,
                  builder: (context, unreadCount) {
                    if (unreadCount == 0) return const SizedBox.shrink();
                    return KazmoTag(
                      label: '$unreadCount',
                      tone: KazmoTone.warning,
                    );
                  },
                ),
              ],
            ),
          ),
          Divider(color: tokens.border, height: 1),
          const Expanded(child: RepaintBoundary(child: LiveRequestsFeed())),
        ],
      ),
    );
  }
}
