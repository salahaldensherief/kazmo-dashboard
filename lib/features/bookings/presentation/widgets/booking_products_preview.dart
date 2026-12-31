import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/lounges/domain/entities/extra_entity.dart';
import 'package:kazmo_dashboard/features/lounges/presentation/cubit/extras_cubit.dart';

import 'package:kazmo_dashboard/core/utils/item_name_resolver.dart';

/// Redesigned Products & Canteen Items Section on Booking Card
/// Itemizes canteen orders and extras directly on the card so cashiers
/// can see exact product names (e.g. بيبسي) and quantities without opening dialogs.
class BookingProductsPreview extends StatelessWidget {
  final Booking booking;
  final int maxVisibleItems;

  const BookingProductsPreview({
    super.key,
    required this.booking,
    this.maxVisibleItems = 3,
  });

  String _resolveItemName(Map itemMap, List<ExtraEntity> availableExtras) {
    return resolveItemName(Map<String, dynamic>.from(itemMap), availableExtras);
  }

  List<Map<String, dynamic>> _extractAllOrderedItems(
    List<ExtraEntity> availableExtras,
  ) {
    final List<Map<String, dynamic>> items = [];
    final isCancelledBooking =
        booking.status == BookingStatus.cancelled ||
        booking.status == BookingStatus.rejected ||
        booking.status == BookingStatus.noShow;

    // BookingJsonParser.parseExtras already reconciles booking_items and
    // canteen_orders without double-counting mirrors OR collapsing repeated
    // identical orders. Prefer booking.extras when populated.
    if (booking.extras.isNotEmpty) {
      for (final extra in booking.extras) {
        final status = extra['status']?.toString().toLowerCase();
        if (!isCancelledBooking && status == 'cancelled') continue;
        final name = _resolveItemName(extra, availableExtras);
        final qty =
            (extra['quantity'] ?? extra['qty'] ?? extra['count'] as num?)
                ?.toInt() ??
            1;
        final unitPrice =
            (extra['unit_price'] ?? extra['price'] as num?)?.toDouble() ?? 0.0;
        final totalPrice =
            (extra['total_price'] as num?)?.toDouble() ?? (unitPrice * qty);
        items.add({
          'name': name,
          'qty': qty,
          'unit_price': unitPrice,
          'price': unitPrice,
          'total_price': totalPrice,
          'type': 'extra',
        });
      }
      return items;
    }

    for (final order in booking.canteenOrders) {
      final orderStatus = order['status']?.toString().toLowerCase();
      if (!isCancelledBooking && orderStatus == 'cancelled') continue;
      final List<dynamic> sourceLists = [
        order['items'],
        order['canteen_order_items'],
        order['canteen_items'],
      ];

      for (var rawItems in sourceLists) {
        if (rawItems is String && rawItems.trim().isNotEmpty) {
          try {
            rawItems = jsonDecode(rawItems);
          } on FormatException {
            /* Ignore malformed legacy JSON. */
          }
        }
        if (rawItems is List && rawItems.whereType<Map>().isNotEmpty) {
          for (final item in rawItems) {
            if (item is Map) {
              if (item['line_kind']?.toString() == 'combo_component') continue;
              final name = _resolveItemName(item, availableExtras);
              final qty =
                  (item['quantity'] ?? item['qty'] ?? item['count'] as num?)
                      ?.toInt() ??
                  1;
              final unitPrice =
                  (item['unit_price'] ?? item['price'] as num?)?.toDouble() ??
                  0.0;
              final totalPrice =
                  (item['total_price'] as num?)?.toDouble() ??
                  (unitPrice * qty);
              items.add({
                'name': name,
                'qty': qty,
                'unit_price': unitPrice,
                'price': unitPrice,
                'total_price': totalPrice,
                'type': 'canteen',
              });
            }
          }
          break;
        }
      }
    }

    return items;
  }

  IconData _getItemIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('بيبسي') ||
        lower.contains('بيسي') ||
        lower.contains('كوكا') ||
        lower.contains('مشروب') ||
        lower.contains('ماء') ||
        lower.contains('cola') ||
        lower.contains('water') ||
        lower.contains('drink') ||
        lower.contains('عصير') ||
        lower.contains('pepsi')) {
      return Icons.local_drink_rounded;
    }
    if (lower.contains('قهوة') ||
        lower.contains('شاي') ||
        lower.contains('coffee') ||
        lower.contains('tea') ||
        lower.contains('نسكافيه')) {
      return Icons.coffee_rounded;
    }
    if (lower.contains('دراع') ||
        lower.contains('controller') ||
        lower.contains('ألعاب')) {
      return Icons.sports_esports_rounded;
    }
    return Icons.fastfood_rounded;
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final extrasCubit = context.watch<ExtrasCubit?>();
    if (extrasCubit != null &&
        extrasCubit.state.extras.isEmpty &&
        booking.loungeId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          extrasCubit.loadExtras(booking.loungeId);
        }
      });
    }
    final List<ExtraEntity> availableExtras = extrasCubit?.state.extras ?? [];

    final allItems = _extractAllOrderedItems(availableExtras);

    if (allItems.isEmpty) {
      return const SizedBox.shrink();
    }

    final int overflowCount = allItems.length - maxVisibleItems;
    final visibleItems = allItems.take(maxVisibleItems).toList();

    return Container(
      margin: EdgeInsets.only(top: 4.h, bottom: 2.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surfaceSubtle.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppColorTokens.of(context).accentInk.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.restaurant_menu_rounded,
                    size: 12.r,
                    color: AppColorTokens.of(context).accentInk,
                  ),
                  SizedBox(width: 4.w),
                  AppText.body(
                    'booking_products_count'.tr(
                      args: [(allItems.length).toString()],
                    ),
                    fontSize: 9.5.sp,
                    color: AppColorTokens.of(context).accentInk,
                    fontWeight: FontWeight.bold,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: 65.h),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: visibleItems.map((item) {
                  final String name = item['name'];
                  final int qty = item['qty'];
                  final double itemTotal = item['total_price'];
                  final IconData itemIcon = _getItemIcon(name);

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                itemIcon,
                                size: 13,
                                color: AppColorTokens.of(context).accentInk,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${qty}x $name',
                                  style: TextStyle(
                                    color: AppColorTokens.of(context).ink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (itemTotal > 0) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${itemTotal.toStringAsFixed(itemTotal % 1 == 0 ? 0 : 2)} ${AppStrings.egp}',
                            style: TextStyle(
                              color: AppColorTokens.of(context).success,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (overflowCount > 0) ...[
            SizedBox(height: 2.h),
            Text(
              '+ $overflowCount ${AppStrings.moreItemsTapToView}',
              style: TextStyle(
                color: AppColorTokens.of(context).ink2,
                fontSize: 8.5.sp,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
