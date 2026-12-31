import 'package:kazmo_dashboard/art_core/widgets/app_adaptive_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_empty_state_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_field_pair.dart';
import 'package:kazmo_dashboard/art_core/widgets/stat_card.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/core/utils/operational_branch.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import '../../domain/entities/booking.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';

class BookingHistoryPage extends StatefulWidget {
  const BookingHistoryPage({super.key});

  @override
  State<BookingHistoryPage> createState() => _BookingHistoryPageState();
}

class _BookingHistoryPageState extends State<BookingHistoryPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BookingCubit>().startWatchingBookings(
        loungeId: context.operationalLoungeId(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return DashboardLayout(
      title: AppStrings.monthlyReports,
      activeRoute: 'Reports',
      child: BlocBuilder<BookingCubit, BookingState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.bookings != current.bookings,
        builder: (context, state) {
          final monthlyBookings = state.bookings
              .where(
                (b) =>
                    b.date.month == _selectedDate.month &&
                    b.date.year == _selectedDate.year &&
                    b.status == BookingStatus.completed,
              )
              .toList();

          double totalRevenue = 0;
          for (var b in monthlyBookings) {
            totalRevenue += b.totalPrice;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: AppSpacingTokens.s24),
              if (state.status == BookingStatusState.loading ||
                  state.status == BookingStatusState.initial)
                const TableShimmer(rows: 4, columns: 2)
              else if (state.status == BookingStatusState.failure)
                AppEmptyStateWidget(
                  title: AppStrings.actionFailed,
                  icon: Icons.error_outline,
                  actionText: AppStrings.retry,
                  onActionTextPressed: () =>
                      context.read<BookingCubit>().startWatchingBookings(
                        loungeId: context.operationalLoungeId(),
                        forceRefresh: true,
                      ),
                )
              else ...[
                _buildStatsGrid(monthlyBookings.length, totalRevenue),
                const SizedBox(height: AppSpacingTokens.s24),
                if (monthlyBookings.isEmpty)
                  AppEmptyStateWidget(
                    title: AppStrings.noFinishedBookings,
                    icon: Icons.event_busy_outlined,
                  )
                else
                  _buildHistoryTable(monthlyBookings),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) => AppAdaptivePageHeader(
    title: DateFormat(
      'MMMM yyyy',
      context.locale.languageCode,
    ).format(_selectedDate),
    primaryAction: AppButton(
      text: AppStrings.selectMonth,
      icon: Icons.calendar_month,
      onPressed: () => _selectDate(context),
    ),
  );
  Widget _buildStatsGrid(int count, double revenue) {
    final colors = AppColorTokens.of(context);
    return AppFieldPair(
      first: StatCard(
        title: AppStrings.totalBookings,
        value: count.toString(),
        icon: Icons.confirmation_number_outlined,
        iconColor: colors.accent,
        valueTextDirection: TextDirection.ltr,
      ),
      second: StatCard(
        title: AppStrings.totalRevenue,
        value: "${revenue.toStringAsFixed(0)} ${AppStrings.egp}",
        icon: Icons.payments_outlined,
        iconColor: colors.accent,
        valueTextDirection: TextDirection.ltr,
      ),
    );
  }

  Widget _buildHistoryTable(List<Booking> bookings) {
    final colors = AppColorTokens.of(context);
    return DataTableWidget(
      columns: [
        AppStrings.date,
        AppStrings.customerName,
        AppStrings.roomLabel,
        AppStrings.totalPrice,
        AppStrings.status,
      ],
      rows: bookings
          .map(
            (b) => DataRow(
              cells: [
                DataCell(
                  AppText.body(
                    DateFormat(
                      'MMM dd, hh:mm a',
                      context.locale.languageCode,
                    ).format(b.date),
                  ),
                ),
                DataCell(AppText.body(b.userName ?? AppStrings.anonymous)),
                DataCell(AppText.body(b.roomName)),
                DataCell(
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: AppText.body(
                      "${b.totalPrice} ${AppStrings.egp}",
                      color: colors.ink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                DataCell(StatusBadge.success(AppStrings.completed)),
              ],
            ),
          )
          .toList(),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );
    if (mounted && picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
}
