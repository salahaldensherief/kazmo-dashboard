import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import '../shift_cubit.dart';
import '../shift_state.dart';

class ShiftBookingsTab extends StatelessWidget {
  const ShiftBookingsTab({super.key});

  String _localizedBookingStatus(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'pending':
        return AppStrings.pending;
      case 'confirmed':
        return AppStrings.approved;
      case 'in_progress':
      case 'active':
        return AppStrings.active;
      case 'completed':
        return AppStrings.completed;
      case 'cancelled':
      case 'canceled':
        return AppStrings.cancelled;
      default:
        return (raw == null || raw.trim().isEmpty)
            ? AppStrings.notAvailable
            : raw.replaceAll('_', ' ');
    }
  }

  String _localizedPaymentStatus(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'paid':
        return AppStrings.paid;
      case 'unpaid':
        return AppStrings.unpaid;
      case 'partial':
      case 'partially_paid':
        return AppStrings.partial;
      case 'pending':
      case 'pending_verification':
        return AppStrings.pending;
      default:
        return (raw == null || raw.trim().isEmpty)
            ? AppStrings.notAvailable
            : raw.replaceAll('_', ' ');
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<ShiftCubit, ShiftState>(
      buildWhen: (prev, curr) => prev.shiftBookings != curr.shiftBookings,
      builder: (context, state) {
        if (state.shiftBookings.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bookmark_border_rounded,
                  size: 48.r,
                  color: AppColorTokens.of(context).ink2,
                ),
                SizedBox(height: 12.h),
                AppText.body(
                  AppStrings.noLinkedBookings,
                  color: AppColorTokens.of(context).ink2,
                  fontWeight: FontWeight.bold,
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: state.shiftBookings.length,
          separatorBuilder: (context, index) =>
              Divider(color: AppColorTokens.of(context).border, height: 1.h),
          itemBuilder: (context, index) {
            final b = state.shiftBookings[index];
            final isArabic = context.locale.languageCode == 'ar';
            final customerName =
                b['profiles']?['full_name']?.toString() ??
                b['customer_name']?.toString() ??
                AppStrings.walkInCustomer;
            final roomMap = b['rooms'] is Map
                ? Map<String, dynamic>.from(b['rooms'] as Map)
                : null;
            final localizedRoom = isArabic
                ? (roomMap?['name_ar'] ?? roomMap?['name_en'] ?? roomMap?['name'])
                : (roomMap?['name_en'] ?? roomMap?['name_ar'] ?? roomMap?['name']);
            final roomName = (localizedRoom?.toString().trim().isNotEmpty == true)
                ? localizedRoom.toString().trim()
                : AppStrings.rooms;
            final price = double.tryParse(
              (b['total_price'] ?? b['price'])?.toString() ?? '',
            );

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColorTokens.of(
                  context,
                ).accentInk.withValues(alpha: 0.15),
                child: Icon(
                  Icons.videogame_asset,
                  color: AppColorTokens.of(context).accentInk,
                  size: 20.r,
                ),
              ),
              title: Text(
                '$customerName ($roomName)',
                style: TextStyle(
                  color: AppColorTokens.of(context).ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${AppStrings.statusLabel(_localizedBookingStatus(b['status']?.toString()))} | ${AppStrings.paymentStatusLabel(_localizedPaymentStatus(b['payment_status']?.toString()))}',
                style: TextStyle(
                  color: AppColorTokens.of(context).ink2,
                  fontSize: 13,
                ),
              ),
              trailing: Text(
                price != null && price.isFinite
                    ? '${price.toStringAsFixed(2)} ${AppStrings.egp}'
                    : AppStrings.notAvailable,
                style: TextStyle(
                  color: AppColorTokens.of(context).accentInk,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
