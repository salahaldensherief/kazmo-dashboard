import 'cash_contact_actions.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/customer_visit_badge.dart';

class BookingCardCustomerRow extends StatelessWidget {
  final Booking booking;

  const BookingCardCustomerRow({super.key, required this.booking});

  static final _wordPattern = RegExp(r'\S+');
  static final _letterOrNumber = RegExp(r'[\p{L}\p{N}]', unicode: true);

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return 'U';
    final initials = _wordPattern
        .allMatches(name)
        .map((match) => _letterOrNumber.stringMatch(match[0] ?? ''))
        .whereType<String>()
        .take(2)
        .join();
    return initials.isEmpty ? 'U' : initials.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 40.r,
          height: 40.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                AppColorTokens.of(context).accentInk.withValues(alpha: 0.75),
                AppColorTokens.of(context).accentInk.withValues(alpha: 0.75),
              ],
            ),
          ),
          alignment: Alignment.center,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              _getInitials(booking.userName),
              style: TextStyle(
                color: AppColorTokens.of(context).ink,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: AppText.subHeading(
                      booking.userName ?? AppStrings.anonymous,
                      fontSize: 14.sp,
                      color: AppColorTokens.of(context).ink,
                      maxLines: 1,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  CustomerVisitBadge(visitNumber: booking.visitNumber),
                ],
              ),
              SizedBox(height: 2.h),
              AppText.body(
                booking.userPhone ?? booking.userEmail ?? AppStrings.anonymous,
                fontSize: 11.sp,
                color: AppColorTokens.of(context).accentInk,
                maxLines: 1,
              ),
              if (booking.paymentMethod == 'cash')
                CashContactActions(
                  phone: booking.userPhone,
                  warning: booking.cashWarning,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
