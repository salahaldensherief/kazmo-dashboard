import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import '../../domain/entities/promo_entity.dart';

class PromoCard extends StatelessWidget {
  final PromoEntity promo;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onReshare;

  const PromoCard({
    super.key,
    required this.promo,
    this.onEdit,
    this.onDelete,
    this.onReshare,
  });

  bool get isArchived => !promo.isActive;

  bool get isExpired {
    return !(promo.expiresAt?.isAfter(DateTime.now()) ?? true);
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = promo.imageUrl?.trim() ?? '';
    final arabic = context.locale.languageCode == 'ar';
    final title = arabic
        ? (promo.titleAr.isNotEmpty ? promo.titleAr : promo.titleEn)
        : (promo.titleEn.isNotEmpty ? promo.titleEn : promo.titleAr);
    final tag = arabic
        ? (promo.tagAr.isNotEmpty ? promo.tagAr : promo.tagEn)
        : (promo.tagEn.isNotEmpty ? promo.tagEn : promo.tagAr);

    return Container(
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isArchived
              ? AppColorTokens.of(context).inkMuted.withAlpha(128)
              : isExpired
              ? AppColorTokens.of(context).danger.withAlpha(128)
              : AppColorTokens.of(context).accentInk.withAlpha(77),
        ),
        image: imageUrl.isNotEmpty
            ? DecorationImage(
                image: CachedNetworkImageProvider(imageUrl),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withAlpha(128),
                  BlendMode.darken,
                ),
              )
            : null,
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isArchived
                            ? AppColorTokens.of(context).inkMuted.withAlpha(51)
                            : isExpired
                            ? AppColorTokens.of(context).danger.withAlpha(51)
                            : AppColorTokens.of(context).success.withAlpha(51),
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(
                          color: isArchived
                              ? AppColorTokens.of(context).inkMuted
                              : isExpired
                              ? AppColorTokens.of(context).danger
                              : AppColorTokens.of(context).success,
                        ),
                      ),
                      child: Text(
                        isArchived
                            ? AppStrings.promoArchived
                            : isExpired
                            ? AppStrings.timeExpired
                            : AppStrings.active,
                        style: TextStyle(
                          color: isArchived
                              ? AppColorTokens.of(context).inkMuted
                              : isExpired
                              ? AppColorTokens.of(context).danger
                              : AppColorTokens.of(context).success,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (tag.isNotEmpty) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorTokens.of(
                            context,
                          ).accentInk.withAlpha(51),
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(
                            color: AppColorTokens.of(
                              context,
                            ).accentInk.withAlpha(128),
                          ),
                        ),
                        child: Text(
                          tag.toUpperCase(),
                          style: TextStyle(
                            color: AppColorTokens.of(context).accentInk,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  title.isNotEmpty ? title : AppStrings.promotionsMarketing,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                if (promo.expiresAt case final expiresAt?)
                  Text(
                    '${AppStrings.expirationDate}: ${DateFormat.yMMMd(context.locale.languageCode).format(expiresAt.toLocal())}',
                    style: TextStyle(
                      color: isExpired
                          ? AppColorTokens.of(context).danger
                          : (imageUrl.isNotEmpty
                                ? Colors.white.withValues(alpha: 0.75)
                                : AppColorTokens.of(context).ink2),
                      fontSize: 12.sp,
                    ),
                  )
                else
                  Text(
                    promo.deepLink ?? AppStrings.promotionsTab,
                    style: TextStyle(
                      color: imageUrl.isNotEmpty
                          ? Colors.white.withValues(alpha: 0.75)
                          : AppColorTokens.of(context).ink2,
                      fontSize: 12.sp,
                    ),
                  ),
              ],
            ),
          ),
          PositionedDirectional(
            top: 12.r,
            end: 12.r,
            child: Row(
              children: [
                if (!isArchived && onEdit != null)
                  _CircleActionButton(
                    icon: Icons.edit_outlined,
                    onPressed: onEdit,
                    color: AppColorTokens.of(context).ink,
                    tooltip: AppStrings.edit,
                  ),
                if (!isArchived && onEdit != null && onDelete != null)
                  SizedBox(width: 8.w),
                if (!isArchived && onDelete != null)
                  _CircleActionButton(
                    icon: Icons.archive_outlined,
                    onPressed: onDelete,
                    color: AppColorTokens.of(context).danger,
                    tooltip: AppStrings.archivePromotion,
                  ),
                if (onReshare != null) ...[
                  if ((!isArchived && onDelete != null) ||
                      (!isArchived && onEdit != null))
                    SizedBox(width: 8.w),
                  _CircleActionButton(
                    icon: Icons.repeat_rounded,
                    onPressed: onReshare,
                    color: AppColorTokens.of(context).accentInk,
                    tooltip: AppStrings.resharePromotion,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;
  final String? tooltip;

  const _CircleActionButton({
    required this.icon,
    this.onPressed,
    required this.color,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(153),
            shape: BoxShape.circle,
            border: Border.all(color: color.withAlpha(102)),
          ),
          child: Icon(icon, color: color, size: 18.r),
        ),
      ),
    );
  }
}
