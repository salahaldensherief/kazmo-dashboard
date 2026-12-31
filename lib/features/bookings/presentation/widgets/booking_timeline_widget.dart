import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_section_header.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';

/// Compact and clear visual timeline representing the lifecycle of a booking.
class BookingTimelineWidget extends StatelessWidget {
  final Booking booking;

  const BookingTimelineWidget({super.key, required this.booking});

  String _formatDateTime(DateTime dt) {
    return DateFormat('dd/MM HH:mm').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final isCancelled =
        booking.status == BookingStatus.cancelled ||
        booking.status == BookingStatus.rejected ||
        booking.status == BookingStatus.noShow;
    final isCompleted = booking.status == BookingStatus.completed;
    final isInProgress = booking.status == BookingStatus.inProgress;
    final hasCheckedIn =
        booking.checkedInAt != null || isInProgress || isCompleted;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorTokens.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: AppStrings.bookingTimeline,
            icon: Icons.timeline_rounded,
            iconColor: AppColorTokens.of(context).accentInk,
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step 1: Booking Placed
              Expanded(
                child: _buildTimelineStep(
                  context,
                  title: AppStrings.bookingCreated,
                  subtitle: booking.createdAt != null
                      ? _formatDateTime(booking.createdAt!)
                      : '--:--',
                  isDone: true,
                  isActive: false,
                  stepColor: AppColorTokens.of(context).success,
                  icon: Icons.check_circle_rounded,
                ),
              ),

              _buildConnector(context, isDone: hasCheckedIn || isCancelled),

              // Step 2: Check-in / In-progress or Cancelled
              if (isCancelled) ...[
                Expanded(
                  child: _buildTimelineStep(
                    context,
                    title: AppStrings.bookingCancelledTimeline,
                    subtitle: booking.cancelledAt != null
                        ? _formatDateTime(booking.cancelledAt!)
                        : (booking.cancellationReason ?? AppStrings.cancelled),
                    isDone: true,
                    isActive: false,
                    stepColor: AppColorTokens.of(context).danger,
                    icon: Icons.cancel_rounded,
                  ),
                ),
              ] else ...[
                Expanded(
                  child: _buildTimelineStep(
                    context,
                    title: AppStrings.sessionStarted,
                    subtitle: booking.checkedInAt != null
                        ? _formatDateTime(booking.checkedInAt!)
                        : (isInProgress ? AppStrings.inProgress : '--:--'),
                    isDone: hasCheckedIn,
                    isActive: isInProgress,
                    stepColor: isInProgress
                        ? AppColorTokens.of(context).accentInk
                        : (hasCheckedIn
                              ? AppColorTokens.of(context).success
                              : AppColorTokens.of(context).ink2),
                    icon: isInProgress
                        ? Icons.play_circle_filled_rounded
                        : Icons.check_circle_rounded,
                  ),
                ),

                _buildConnector(context, isDone: isCompleted),

                // Step 3: Completed
                Expanded(
                  child: _buildTimelineStep(
                    context,
                    title: AppStrings.bookingCompletedTimeline,
                    subtitle: '--:--',
                    isDone: isCompleted,
                    isActive: false,
                    stepColor: isCompleted
                        ? AppColorTokens.of(context).success
                        : AppColorTokens.of(context).ink2,
                    icon: isCompleted
                        ? Icons.task_alt_rounded
                        : Icons.radio_button_unchecked_rounded,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConnector(BuildContext context, {required bool isDone}) {
    return Container(
      width: 24.w,
      height: 2.h,
      margin: EdgeInsets.only(top: 14.h),
      color: isDone
          ? AppColorTokens.of(context).success.withValues(alpha: 0.6)
          : AppColorTokens.of(context).border,
    );
  }

  Widget _buildTimelineStep(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool isDone,
    required bool isActive,
    required Color stepColor,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 20.r,
          color: isActive
              ? AppColorTokens.of(context).accentInk
              : (isDone ? stepColor : AppColorTokens.of(context).ink2),
        ),
        SizedBox(height: 6.h),
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isDone || isActive
                ? AppColorTokens.of(context).ink
                : AppColorTokens.of(context).ink2,
            fontSize: 11.sp,
            fontWeight: isDone || isActive
                ? FontWeight.bold
                : FontWeight.normal,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isDone ? stepColor : AppColorTokens.of(context).ink2,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }
}
