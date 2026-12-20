import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/payment_method_badge.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';

class BookingsFinishedDataTable extends StatelessWidget {
  final List<Booking> bookings;
  final ValueChanged<Booking> onShowDetails;

  const BookingsFinishedDataTable({
    super.key,
    required this.bookings,
    required this.onShowDetails,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorTokens.of(context).border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DataTableWidget(
        columns: [
          AppStrings.customer,
          AppStrings.roomLabel,
          AppStrings.time,
          AppStrings.amount,
          AppStrings.paymentMethod,
          AppStrings.actions,
        ],
        rows: bookings.map((b) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  b.userName ?? AppStrings.anonymous,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              DataCell(
                Text(
                  b.roomName,
                  style: TextStyle(
                    color: AppColorTokens.of(context).accentInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DataCell(
                Text(
                  b.startTime,
                  style: TextStyle(color: AppColorTokens.of(context).ink2),
                ),
              ),
              DataCell(
                Text(
                  '${b.totalPrice.toStringAsFixed(0)} ${AppStrings.egp}',
                  style: TextStyle(
                    color: AppColorTokens.of(context).success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              DataCell(
                PaymentMethodBadge.fromBookingPaymentMethod(
                  b.paymentMethod,
                  compact: true,
                ),
              ),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (b.status == BookingStatus.pending) ...[
                      IconButton(
                        icon: Icon(
                          Icons.check_circle_rounded,
                          color: AppColorTokens.of(context).success,
                        ),
                        tooltip: AppStrings.approve,
                        onPressed: () =>
                            context.read<BookingCubit>().approveBooking(b.id),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.cancel_rounded,
                          color: AppColorTokens.of(context).danger,
                        ),
                        tooltip: AppStrings.reject,
                        onPressed: () =>
                            context.read<BookingCubit>().rejectBooking(b.id),
                      ),
                    ],
                    IconButton(
                      icon: Icon(
                        Icons.open_in_new_rounded,
                        color: AppColorTokens.of(context).accentInk,
                      ),
                      tooltip: AppStrings.details,
                      onPressed: () => onShowDetails(b),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
