import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_empty_state_widget.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_card.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/bookings_finished_data_table.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/live_session_card.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/live_sessions_operations_board.dart';

class BookingsActiveGrid extends StatelessWidget {
  final List<Booking> bookings;
  final bool isTableView;
  final ValueChanged<Booking> onShowDetails;
  final ValueChanged<String> onApprove;
  final ValueChanged<String> onReject;
  final bool prioritizeOperations;

  const BookingsActiveGrid({
    super.key,
    required this.bookings,
    required this.isTableView,
    required this.onShowDetails,
    required this.onApprove,
    required this.onReject,
    this.prioritizeOperations = false,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (bookings.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: AppColorTokens.of(context).surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColorTokens.of(context).border),
        ),
        child: AppEmptyStateWidget(
          icon: Icons.inbox_rounded,
          title: AppStrings.noMatchingBookings,
        ),
      );
    }

    if (isTableView) {
      return BookingsFinishedDataTable(
        bookings: bookings,
        onShowDetails: onShowDetails,
      );
    }

    if (prioritizeOperations) {
      return LiveSessionsOperationsBoard(
        bookings: bookings,
        onShowDetails: onShowDetails,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final cols = maxW >= 1100 ? 3 : (maxW >= 680 ? 2 : 1);
        const spacing = 14.0;
        final itemWidth = (maxW - (cols - 1) * spacing) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final b in bookings)
              SizedBox(
                width: itemWidth,
                child: b.status == BookingStatus.inProgress
                    ? LiveSessionCard(
                        key: ValueKey('live_${b.id}'),
                        booking: b,
                        width: itemWidth,
                      )
                    : BookingCard(
                        key: ValueKey('booking_${b.id}'),
                        booking: b,
                        width: itemWidth,
                        onApprove: b.status == BookingStatus.pending
                            ? () => onApprove(b.id)
                            : null,
                        onReject: b.status == BookingStatus.pending
                            ? () => onReject(b.id)
                            : null,
                        onConfirmPayment: () => onShowDetails(b),
                      ),
              ),
          ],
        );
      },
    );
  }
}
