import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/features/analytics/presentation/dashboard_cubit.dart';
import 'package:kazmo_dashboard/features/requests/domain/entities/client_request_entity.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/canteen_items_details_box.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/extension_details_row.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/request_card_actions.dart';
import 'package:kazmo_dashboard/features/requests/presentation/widgets/request_customer_tile.dart';

class RequestCard extends StatelessWidget {
  final ClientRequestEntity request;

  const RequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final requestsCubit = context.read<ClientRequestsCubit>();
    final dashboardCubit = context.read<DashboardCubit>();

    final isCallStaff = request.type == ClientRequestType.callStaff;
    final isExtension = request.type == ClientRequestType.extendSession;
    final isCanteen = request.isCanteenOrder;
    final timeFormatted = DateFormat('hh:mm a').format(request.createdAt);

    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final KazmoTone tagTone;
    final Color themeColor;
    final String typeTag;

    if (isCallStaff) {
      tagTone = KazmoTone.warning;
      themeColor = tokens.warning;
      typeTag = AppStrings.callStaff;
    } else if (isExtension) {
      tagTone = KazmoTone.accent;
      themeColor = tokens.accentInk;
      typeTag = AppStrings.clientRequestedExtension;
    } else if (isCanteen) {
      tagTone = KazmoTone.success;
      themeColor = tokens.success;
      typeTag = AppStrings.canteenOrder;
    } else {
      tagTone = KazmoTone.accent;
      themeColor = tokens.accentInk;
      typeTag = AppStrings.serviceCall;
    }

    String descriptionText = isArabic ? request.bodyAr : request.bodyEn;
    if (descriptionText.trim().isEmpty || descriptionText == 'طلب من العميل') {
      if (isCallStaff) {
        descriptionText = AppStrings.callStaff;
      } else if (isCanteen) {
        descriptionText = AppStrings.clientRequestedExtras;
      } else if (isExtension) {
        descriptionText = AppStrings.clientRequestedExtension;
      }
    }

    final rawRoomName = request.roomName?.trim();
    final roomDisplayName = (rawRoomName != null && rawRoomName.isNotEmpty)
        ? rawRoomName
        : AppStrings.roomLabel;
    final rawUserName = request.userName?.trim();
    final userDisplayName = (rawUserName != null && rawUserName.isNotEmpty)
        ? rawUserName
        : AppStrings.anonymous;

    return Container(
      decoration: BoxDecoration(
        color: request.isAttended
            ? tokens.surfaceSubtle.withValues(alpha: 0.7)
            : tokens.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(
          color: request.isAttended
              ? tokens.border
              : themeColor.withValues(alpha: 0.35),
        ),
      ),
      child: ClipRRect(
        borderRadius: AppRadiusTokens.cardBorderRadius,
        child: Container(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: themeColor, width: 3.5),
            ),
          ),
          padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: KazmoTag(
                      label: typeTag,
                      tone: tagTone,
                      showDot: !request.isAttended,
                    ),
                  ),
                  SizedBox(width: AppSpacingTokens.s8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: tokens.inkMuted,
                      ),
                      SizedBox(width: AppSpacingTokens.s4),
                      KazmoNumText(
                        timeFormatted,
                        size: 11,
                        weight: FontWeight.w500,
                        color: tokens.inkMuted,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: AppSpacingTokens.s8),
              Text(
                roomDisplayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypographyTokens.bodyStrong(
                  color: tokens.ink,
                  isArabic: isArabic,
                ),
              ),
              SizedBox(height: AppSpacingTokens.s8),
              RequestCustomerTile(
                userName: userDisplayName,
                userPhone: request.userPhone,
                userAvatarUrl: request.userAvatarUrl,
              ),
              SizedBox(height: AppSpacingTokens.s8),
              Text(
                descriptionText,
                style: AppTypographyTokens.caption(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
              if (isExtension) ...[
                SizedBox(height: AppSpacingTokens.s8),
                ExtensionDetailsRow(metadata: request.metadata),
              ] else if (isCanteen && request.canteenItems.isNotEmpty) ...[
                SizedBox(height: AppSpacingTokens.s8),
                CanteenItemsDetailsBox(
                  items: request.canteenItems,
                  totalPrice: request.totalPrice,
                  note: request.metadata.notes,
                ),
              ],
              SizedBox(height: AppSpacingTokens.s12),
              SizedBox(
                width: double.infinity,
                child: RequestCardActions(
                  request: request,
                  dashboardCubit: dashboardCubit,
                  requestsCubit: requestsCubit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
