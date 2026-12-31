import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_state.dart';
import 'activity_item.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';

class RecentActivityCard extends StatelessWidget {
  const RecentActivityCard({super.key, this.isSuperAdmin = false});
  final bool isSuperAdmin;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientRequestsCubit, ClientRequestsState>(
      buildWhen: (prev, curr) => prev.requests != curr.requests,
      builder: (context, requestsState) {
        return BlocBuilder<BookingCubit, BookingState>(
          buildWhen: (prev, curr) => prev.bookings != curr.bookings,
          builder: (context, bookingState) {
            final colors = AppColorTokens.of(context);
            final isArabic = Directionality.of(context) == TextDirection.rtl;
            final requests = isSuperAdmin
                ? requestsState.requests.take(0)
                : requestsState.requests;
            final bookings = bookingState.bookings;

            final activityWidgets = <Widget>[];

            for (final req in requests.take(3)) {
              final reqUserName = req.userName;
              final reqRoomName = req.roomName;
              final actionTitle =
                  context.locale.languageCode == 'ar' && req.titleAr.isNotEmpty
                  ? req.titleAr
                  : req.titleEn.isNotEmpty
                  ? req.titleEn
                  : AppStrings.userLabel;
              final resolvedTarget =
                  (reqRoomName != null &&
                      reqRoomName.isNotEmpty &&
                      !actionTitle.contains(reqRoomName))
                  ? reqRoomName
                  : '';
              activityWidgets.add(
                ActivityItem(
                  user: (reqUserName != null && reqUserName.isNotEmpty)
                      ? reqUserName
                      : AppStrings.userLabel,
                  action: actionTitle,
                  target: resolvedTarget,
                  time: AppStrings.active,
                  icon: req.isCanteenOrder
                      ? Icons.fastfood_outlined
                      : Icons.notifications_active_outlined,
                  iconColor: colors.warning,
                ),
              );
            }

            for (final b in bookings.take(3)) {
              final bUserName = b.userName;
              activityWidgets.add(
                ActivityItem(
                  user: (bUserName != null && bUserName.isNotEmpty)
                      ? bUserName
                      : AppStrings.userLabel,
                  action: AppStrings.bookingActivityAction,
                  target: b.roomName.isNotEmpty ? b.roomName : AppStrings.rooms,
                  time: b.status == BookingStatus.rejected
                      ? AppStrings.requestRejected
                      : b.status.toDbString().tr(),
                  icon: Icons.event_available_outlined,
                  iconColor: colors.accentInk,
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.all(AppSpacingTokens.s16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadiusTokens.cardBorderRadius,
                border: Border.all(color: colors.border),
                boxShadow: colors.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.accentSoft,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: colors.accentBorder),
                        ),
                        child: Icon(
                          Icons.history_rounded,
                          color: colors.accentInk,
                          size: 17,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          AppStrings.recentActivity,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypographyTokens.title(
                            color: colors.ink,
                            isArabic: isArabic,
                          ).copyWith(fontSize: 16),
                        ),
                      ),
                      if (!isSuperAdmin)
                        AppButton(
                          text: AppStrings.viewAll,
                          variant: AppButtonVariant.text,
                          height: 40,
                          fontSize: 13,
                          onPressed: () =>
                              context.push(RouterKeys.loungeAdminLiveOps),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacingTokens.s12),
                  if (activityWidgets.isNotEmpty)
                    ...activityWidgets
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceSubtle,
                        borderRadius: AppRadiusTokens.controlBorderRadius,
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_toggle_off_outlined,
                            size: 20,
                            color: colors.inkMuted,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              AppStrings.noRecentActivity,
                              style: AppTypographyTokens.body(
                                color: colors.inkSecondary,
                                isArabic: isArabic,
                              ).copyWith(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
