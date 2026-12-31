import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_info_chip.dart';

class BookingCardScheduleBox extends StatelessWidget {
  final Booking booking;
  final Color accent;
  final bool isOverdue;

  const BookingCardScheduleBox({
    super.key,
    required this.booking,
    required this.accent,
    required this.isOverdue,
  });

  String _formatTime(String timeStr, String localeCode) {
    if (timeStr.isEmpty) return '';
    try {
      final parts = timeStr.split(':');
      final time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
      final now = DateTime.now();
      final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
      return DateFormat('hh:mm a', localeCode).format(dt);
    } on Object catch (_) {
      return timeStr;
    }
  }

  String _localizedPlayMode(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'single':
        return AppStrings.playModeSingle;
      case 'multi':
        return AppStrings.playModeMulti;
      default:
        return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final localeCode = context.locale.languageCode;
    final String durationHrsStr = (booking.durationMinutes / 60.0)
        .toStringAsFixed(1)
        .replaceAll('.0', '');
    final String formattedDate = DateFormat(
      'MMM dd',
      localeCode,
    ).format(booking.date);
    final String? playMode = booking.playMode;
    final bool hasPlayMode = playMode != null && playMode.isNotEmpty;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surfaceSubtle.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Time column
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOverdue
                          ? Icons.warning_amber_rounded
                          : Icons.schedule_rounded,
                      size: 15.r,
                      color: isOverdue
                          ? AppColorTokens.of(context).danger
                          : accent,
                    ),
                    SizedBox(width: 4.w),
                    AppText.subHeading(
                      _formatTime(booking.startTime, localeCode),
                      fontSize: 17.sp,
                      fontWeight: FontWeight.bold,
                      color: isOverdue
                          ? AppColorTokens.of(context).danger
                          : AppColorTokens.of(context).ink,
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 11.r,
                      color: AppColorTokens.of(context).inkMuted,
                    ),
                    SizedBox(width: 4.w),
                    AppText.body(
                      formattedDate,
                      fontSize: 11.sp,
                      color: AppColorTokens.of(context).inkMuted,
                    ),
                    SizedBox(width: 6.w),
                    BookingInfoChip(
                      label: '$durationHrsStr ${AppStrings.hours}',
                      color: AppColorTokens.of(context).accentInk,
                    ),
                  ],
                ),
              ],
            ),

            Container(
              width: 1,
              margin: EdgeInsets.symmetric(horizontal: 10.w),
              color: AppColorTokens.of(context).border,
            ),

            // Room column
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.sports_esports_outlined,
                        color: AppColorTokens.of(context).accentInk,
                        size: 15.r,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: AppText.subHeading(
                          booking.roomName.isNotEmpty
                              ? booking.roomName
                              : AppStrings.roomLabel,
                          fontSize: 12.5.sp,
                          color: AppColorTokens.of(context).ink,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                  if (hasPlayMode ||
                      booking.controllersCount > 0 ||
                      booking.screenSize.isNotEmpty) ...[
                    SizedBox(height: 5.h),
                    Wrap(
                      spacing: 4.w,
                      runSpacing: 4.h,
                      children: [
                        if (hasPlayMode)
                          BookingInfoChip(
                            label: _localizedPlayMode(playMode),
                            color: AppColorTokens.of(context).accentInk,
                          ),
                        if (booking.controllersCount > 0)
                          BookingInfoChip(
                            label:
                                '${booking.controllersCount} ${AppStrings.controllersLabel}',
                            icon: Icons.gamepad_outlined,
                            color: AppColorTokens.of(context).ink2,
                          ),
                        if (booking.screenSize.isNotEmpty)
                          BookingInfoChip(
                            label: booking.screenSize,
                            icon: Icons.tv_outlined,
                            color: AppColorTokens.of(context).ink2,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
