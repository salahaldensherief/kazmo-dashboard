import 'room_equipment_artwork.dart';
import '../../domain/services/session_timer_reading.dart';
import 'session_time_builder.dart';
import 'session_ticker.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:kazmo_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_state.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:kazmo_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

enum _BoardFilter { all, attention, running, upcoming, available }

/// Exact Figma Counter v3 Live Ops board (`Live-Ops-1440-AR-dark.png`):
/// board-head pills with dynamic counts + grid/table toggle + New Booking CTA,
/// 2-up Attention cards (`KazmoStationCard` with `KazmoDeviceStage`),
/// dense Running/Upcoming rows (`KazmoStationRow`), and dashed Available tiles (`KazmoFreeTile`).
class KazmoLiveOpsBoard extends StatefulWidget {
  const KazmoLiveOpsBoard({
    super.key,
    required this.loungeId,
    required this.isTableView,
    required this.onToggleTableView,
    required this.onNewBooking,
    required this.onOpenBooking,
  });

  final String loungeId;
  final bool isTableView;
  final VoidCallback onToggleTableView;
  final VoidCallback onNewBooking;
  final ValueChanged<Booking> onOpenBooking;

  @override
  State<KazmoLiveOpsBoard> createState() => _KazmoLiveOpsBoardState();
}

class _KazmoLiveOpsBoardState extends State<KazmoLiveOpsBoard> {
  _BoardFilter _filter = _BoardFilter.all;

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return BlocBuilder<BookingCubit, BookingState>(
      buildWhen: (prev, curr) =>
          prev.bookings != curr.bookings || prev.status != curr.status,
      builder: (context, bookingState) {
        return BlocBuilder<RoomCubit, RoomState>(
          buildWhen: (prev, curr) =>
              prev.rooms != curr.rooms || prev.status != curr.status,
          builder: (context, roomState) {
            return BlocBuilder<ShiftCubit, ShiftState>(
              buildWhen: (prev, curr) => prev.activeShift != curr.activeShift,
              builder: (context, shiftState) {
                final shift = shiftState.activeShift;
                final hasOpenShift =
                    shift != null &&
                    shift.status == "open" &&
                    shift.loungeId == widget.loungeId &&
                    widget.loungeId.isNotEmpty;
                final rooms = roomState.rooms
                    .where((room) => room.loungeId == widget.loungeId)
                    .toList();
                final activeBookings = bookingState.activeBookings.where(
                  (booking) => booking.loungeId == widget.loungeId,
                );

                final attention = <Booking>[];
                final running = <Booking>[];
                final upcoming = <Booking>[];

                final now = SessionTickerScope.clockOf(context)();
                for (final b in activeBookings) {
                  if (b.status == BookingStatus.inProgress) {
                    final isTimeUp =
                        !b.isOpenEnded &&
                        SessionTimerReading.at(b, now).kind ==
                            SessionTimerKind.timeUp;
                    if (isTimeUp ||
                        b.paymentStatus == PaymentStatus.unpaid ||
                        b.paymentStatus == PaymentStatus.partial) {
                      attention.add(b);
                    } else {
                      running.add(b);
                    }
                  } else if (b.status == BookingStatus.upcoming ||
                      b.status == BookingStatus.pending) {
                    upcoming.add(b);
                  }
                }

                attention.sort((a, b) => compareStationPriority(a, b, now));
                final occupiedRoomIds = {
                  for (final b in activeBookings)
                    if (b.status == BookingStatus.inProgress) b.roomId,
                };
                final availableRooms = rooms
                    .where(
                      (r) =>
                          r.isAvailable &&
                          r.status == RoomStatusEnum.available &&
                          !occupiedRoomIds.contains(r.id),
                    )
                    .toList();

                final totalCount =
                    attention.length +
                    running.length +
                    upcoming.length +
                    availableRooms.length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _BoardHead(
                      selected: _filter,
                      onSelect: (f) => setState(() => _filter = f),
                      allCount: totalCount,
                      attentionCount: attention.length,
                      runningCount: running.length,
                      upcomingCount: upcoming.length,
                      availableCount: availableRooms.length,
                      isTableView: widget.isTableView,
                      onToggleTableView: widget.onToggleTableView,
                      onNewBooking: widget.onNewBooking,
                    ),
                    const SizedBox(height: AppSpacingTokens.s16),
                    if ((_filter == _BoardFilter.all ||
                            _filter == _BoardFilter.attention) &&
                        attention.isNotEmpty) ...[
                      _SectionBar(
                        title: AppStrings.liveOpsNeedsAttentionNow,
                        count: attention.length,
                        caption: AppStrings.liveOpsHighestRiskFirst,
                        toneColor: AppColorTokens.of(context).warning,
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
                      if (widget.isTableView)
                        for (final item in attention)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: AppSpacingTokens.s8,
                            ),
                            child: _bookingToRow(
                              context,
                              item,
                              _findRoom(rooms, item.roomId),
                              isArabic,
                            ),
                          )
                      else
                        _AttentionGrid(
                          bookings: attention,
                          rooms: rooms,
                          hasOpenShift: hasOpenShift,
                          isArabic: isArabic,
                          onOpenBooking: widget.onOpenBooking,
                        ),
                      const SizedBox(height: AppSpacingTokens.s24),
                    ],
                    if ((_filter == _BoardFilter.all ||
                            _filter == _BoardFilter.running) &&
                        running.isNotEmpty) ...[
                      _SectionBar(
                        title: AppStrings.liveOpsRunning,
                        count: running.length,
                        caption: AppStrings.liveOpsPaidOrOpenTime,
                        toneColor: AppColorTokens.of(context).success,
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
                      for (final b in running) ...[
                        _bookingToRow(
                          context,
                          b,
                          _findRoom(rooms, b.roomId),
                          isArabic,
                        ),
                        const SizedBox(height: AppSpacingTokens.s8),
                      ],
                      const SizedBox(height: AppSpacingTokens.s16),
                    ],
                    if ((_filter == _BoardFilter.all ||
                            _filter == _BoardFilter.upcoming) &&
                        upcoming.isNotEmpty) ...[
                      _SectionBar(
                        title: AppStrings.upcoming,
                        count: upcoming.length,
                        caption: AppStrings.liveOpsWaitingToStart,
                        toneColor: AppColorTokens.of(context).accentInk,
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
                      for (final b in upcoming) ...[
                        _bookingToRow(
                          context,
                          b,
                          _findRoom(rooms, b.roomId),
                          isArabic,
                        ),
                        const SizedBox(height: AppSpacingTokens.s8),
                      ],
                      const SizedBox(height: AppSpacingTokens.s16),
                    ],
                    if ((_filter == _BoardFilter.all ||
                            _filter == _BoardFilter.available) &&
                        availableRooms.isNotEmpty) ...[
                      _SectionBar(
                        title: AppStrings.liveOpsAvailableNow,
                        count: availableRooms.length,
                        caption: AppStrings.liveOpsReadyForBooking,
                        toneColor: AppColorTokens.of(context).inkMuted,
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
                      _AvailableGrid(
                        rooms: availableRooms,
                        loungeId: widget.loungeId,
                        isArabic: isArabic,
                      ),
                    ],
                    if (switch (_filter) {
                      _BoardFilter.all => totalCount == 0,
                      _BoardFilter.attention => attention.isEmpty,
                      _BoardFilter.running => running.isEmpty,
                      _BoardFilter.available => availableRooms.isEmpty,
                      _BoardFilter.upcoming => upcoming.isEmpty,
                    })
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: AppSpacingTokens.s32,
                        ),
                        child: Center(
                          child: Text(
                            switch (_filter) {
                              _BoardFilter.upcoming =>
                                AppStrings.liveOpsEmptyUpcoming,
                              _BoardFilter.attention =>
                                AppStrings.liveOpsEmptyAttention,
                              _BoardFilter.available =>
                                AppStrings.liveOpsEmptyAvailable,
                              _BoardFilter.all || _BoardFilter.running =>
                                AppStrings.liveOpsEmptySessions,
                            },
                            style: AppTypographyTokens.title(
                              color: AppColorTokens.of(context).ink2,
                              isArabic: isArabic,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _bookingToRow(
    BuildContext context,
    Booking booking,
    RoomEntity? room,
    bool isArabic,
  ) {
    final isRunning = booking.status == BookingStatus.inProgress;
    Widget row(String time, {bool isTimeUp = false}) => KazmoStationRow(
      title: _roomTitle(booking, room, isArabic),
      kind: _deviceKindFor(room),
      platformLabel: _platformLabel(room),
      openAreaLabel: (room?.isOpenArea ?? false) ? AppStrings.openArea : null,
      stateLabel: isTimeUp
          ? AppStrings.timeUp
          : (isRunning ? AppStrings.liveOpsRunning : AppStrings.upcoming),
      stateTone: isTimeUp
          ? KazmoTone.danger
          : (isRunning ? KazmoTone.success : KazmoTone.accent),
      customerName: booking.userName ?? AppStrings.anonymous,
      timeText: time,
      amount: isRunning && booking.isOpenEnded
          ? "—"
          : booking.confirmedBalanceDueAmount?.toStringAsFixed(2) ?? "—",
      currency:
          (isRunning && booking.isOpenEnded) ||
              booking.confirmedBalanceDueAmount == null
          ? ""
          : AppStrings.egp,
      manageLabel: AppStrings.liveOpsManageShort,
      onManage: () => widget.onOpenBooking(booking),
    );
    return isRunning
        ? SessionTimeBuilder(
            builder: (_, now) {
              final reading = SessionTimerReading.at(booking, now);
              return row(
                stationTime(reading),
                isTimeUp: reading.kind == SessionTimerKind.timeUp,
              );
            },
          )
        : row(_formatClockHm(booking.startTime));
  }
}

class _BoardHead extends StatelessWidget {
  const _BoardHead({
    required this.selected,
    required this.onSelect,
    required this.allCount,
    required this.attentionCount,
    required this.runningCount,
    required this.upcomingCount,
    required this.availableCount,
    required this.isTableView,
    required this.onToggleTableView,
    required this.onNewBooking,
  });

  final _BoardFilter selected;
  final ValueChanged<_BoardFilter> onSelect;
  final int allCount;
  final int attentionCount;
  final int runningCount;
  final int upcomingCount;
  final int availableCount;
  final bool isTableView;
  final VoidCallback onToggleTableView;
  final VoidCallback onNewBooking;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final phone = MediaQuery.sizeOf(context).width <= 600;
    return Wrap(
      spacing: AppSpacingTokens.s8,
      runSpacing: AppSpacingTokens.s8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          spacing: AppSpacingTokens.s8,
          runSpacing: AppSpacingTokens.s8,
          children: [
            KazmoPill(
              label: AppStrings.all,
              count: allCount,
              selected: selected == _BoardFilter.all,
              onTap: () => onSelect(_BoardFilter.all),
            ),
            KazmoPill(
              label: AppStrings.liveOpsAttention,
              count: attentionCount,
              dotColor: tokens.warning,
              selected: selected == _BoardFilter.attention,
              onTap: () => onSelect(_BoardFilter.attention),
            ),
            KazmoPill(
              label: AppStrings.liveOpsRunning,
              count: runningCount,
              dotColor: tokens.success,
              selected: selected == _BoardFilter.running,
              onTap: () => onSelect(_BoardFilter.running),
            ),
            KazmoPill(
              label: AppStrings.upcoming,
              count: upcomingCount,
              dotColor: tokens.accentInk,
              selected: selected == _BoardFilter.upcoming,
              onTap: () => onSelect(_BoardFilter.upcoming),
            ),
            KazmoPill(
              label: AppStrings.liveOpsAvailable,
              count: availableCount,
              dotColor: tokens.inkMuted,
              selected: selected == _BoardFilter.available,
              onTap: () => onSelect(_BoardFilter.available),
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacingTokens.s8,
          runSpacing: AppSpacingTokens.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!phone)
              AppButton(
                text: isTableView
                    ? AppStrings.liveOpsViewGrid
                    : AppStrings.liveOpsViewTable,
                icon: isTableView
                    ? Icons.grid_view_rounded
                    : Icons.view_list_rounded,
                variant: AppButtonVariant.outlined,
                height: 40,
                onPressed: onToggleTableView,
              ),
            AppButton(
              width: phone ? double.infinity : null,
              text: AppStrings.newBooking,
              icon: Icons.add_rounded,
              variant: AppButtonVariant.primary,
              height: 40,
              onPressed: onNewBooking,
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionBar extends StatelessWidget {
  const _SectionBar({
    required this.title,
    required this.count,
    required this.caption,
    required this.toneColor,
  });

  final String title;
  final int count;
  final String caption;
  final Color toneColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: toneColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppSpacingTokens.s8),
        Expanded(
          child: KazmoSectionHeader(
            title: title,
            count: count,
            caption: caption,
          ),
        ),
      ],
    );
  }
}

class _AttentionGrid extends StatelessWidget {
  const _AttentionGrid({
    required this.bookings,
    required this.rooms,
    required this.hasOpenShift,
    required this.isArabic,
    required this.onOpenBooking,
  });

  final List<Booking> bookings;
  final List<RoomEntity> rooms;
  final bool hasOpenShift;
  final bool isArabic;
  final ValueChanged<Booking> onOpenBooking;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 680;
        final cardWidth = twoCols
            ? (constraints.maxWidth - AppSpacingTokens.s12) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: AppSpacingTokens.s12,
          runSpacing: AppSpacingTokens.s12,
          children: [
            for (var i = 0; i < bookings.length; i++)
              SizedBox(
                width: cardWidth,
                child: SessionTimeBuilder(
                  builder: (context, now) =>
                      _buildCard(context, bookings[i], now),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, Booking booking, DateTime now) {
    final room = _findRoom(rooms, booking.roomId);
    final reading = SessionTimerReading.at(booking, now);
    final isOver = reading.kind == SessionTimerKind.timeUp;
    final isOpen = booking.isOpenEnded;
    final stateTone = isOver
        ? KazmoTone.danger
        : (isOpen ? KazmoTone.success : KazmoTone.accent);
    final stateLabel = isOver
        ? AppStrings.liveOpsOvertime
        : (isOpen ? AppStrings.openTime : AppStrings.liveOpsTimedSession);
    final counterLabel = isOver
        ? AppStrings.liveOpsOvertimeLabel
        : (isOpen ? AppStrings.liveOpsElapsed : AppStrings.liveOpsTimeLeft);

    final amountText = isOpen
        ? null
        : booking.confirmedBalanceDueAmount?.toStringAsFixed(2);
    return KazmoStationCard(
      title: _roomTitle(booking, room, isArabic),
      stateLabel: stateLabel,
      stateTone: stateTone,
      kind: _deviceKindFor(room),
      platformLabel: _platformLabel(room),
      openAreaLabel: (room?.isOpenArea ?? false) ? AppStrings.openArea : null,
      counterLabel: counterLabel,
      counterValue: stationTime(reading),
      counterSub: !isOpen && !isOver && booking.endTime.isNotEmpty
          ? AppStrings.liveOpsEndsAt(_formatClockHm(booking.endTime))
          : null,
      customerName: booking.userName ?? AppStrings.anonymous,
      customerMeta: booking.userPhone ?? AppStrings.unspecified,
      dueLabel: isOpen ? "cashier.awaitingFinal".tr() : AppStrings.liveOpsDue,
      amount: amountText ?? "—",
      currency: amountText == null ? "" : AppStrings.egp,
      manageLabel: AppStrings.liveOpsManageSession,
      collectLabel: amountText == null
          ? AppStrings.payment
          : AppStrings.liveOpsCollectAmount(amountText),
      isPrimaryCollect: true,
      collectDisabledReason: hasOpenShift
          ? null
          : AppStrings.liveOpsCollectNeedsOpenShift,
      onManage: () => onOpenBooking(booking),
      onCollect: hasOpenShift
          ? () => BookingDetailsDialog.show(context, booking: booking)
          : null,
    );
  }
}

class _AvailableGrid extends StatelessWidget {
  const _AvailableGrid({
    required this.rooms,
    required this.loungeId,
    required this.isArabic,
  });

  final List<RoomEntity> rooms;
  final String loungeId;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = rooms.length == 4 && constraints.maxWidth >= 560
            ? 2
            : constraints.maxWidth >= 780
            ? 3
            : (constraints.maxWidth >= 560 ? 2 : 1);
        final tileWidth =
            (constraints.maxWidth - (cols - 1) * AppSpacingTokens.s12) / cols;

        return Wrap(
          spacing: AppSpacingTokens.s12,
          runSpacing: AppSpacingTokens.s12,
          children: [
            for (final room in rooms)
              SizedBox(
                width: tileWidth,
                child: KazmoFreeTile(
                  name: isArabic
                      ? (room.nameAr.isNotEmpty ? room.nameAr : room.nameEn)
                      : (room.nameEn.isNotEmpty ? room.nameEn : room.nameAr),
                  kind: _deviceKindFor(room),
                  subtitle: room.isOpenArea
                      ? AppStrings.liveOpsOpenAreaFree
                      : AppStrings.liveOpsAvailableNow,
                  onTap: () => showDialog<void>(
                    context: context,
                    useRootNavigator: false,
                    builder: (_) => AddBookingDialog(
                      loungeId: loungeId,
                      initialRoom: room,
                      quickMode: true,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

RoomEntity? _findRoom(List<RoomEntity> rooms, String roomId) {
  for (final r in rooms) {
    if (r.id == roomId) return r;
  }
  return null;
}

String _roomTitle(Booking booking, RoomEntity? room, bool isArabic) {
  if (room != null) {
    final name = isArabic
        ? (room.nameAr.isNotEmpty ? room.nameAr : room.nameEn)
        : (room.nameEn.isNotEmpty ? room.nameEn : room.nameAr);
    if (name.isNotEmpty) return name;
  }
  return booking.roomName.isNotEmpty ? booking.roomName : AppStrings.roomLabel;
}

KazmoDeviceKind _deviceKindFor(RoomEntity? room) {
  if (room == null) return KazmoDeviceKind.room;
  return switch (equipmentArtworkKey(room)) {
    'pc' => KazmoDeviceKind.pc,
    'console' => KazmoDeviceKind.console,
    'billiards' => KazmoDeviceKind.billiard,
    'vr' => KazmoDeviceKind.vr,
    _ => KazmoDeviceKind.room,
  };
}

String _platformLabel(RoomEntity? room) {
  if (room == null) return AppStrings.liveOpsDeviceGeneric;
  return switch (_deviceKindFor(room)) {
    KazmoDeviceKind.pc => AppStrings.liveOpsDevicePc,
    KazmoDeviceKind.billiard => AppStrings.liveOpsDeviceBilliards,
    KazmoDeviceKind.vr => 'VR',
    KazmoDeviceKind.room => AppStrings.liveOpsDeviceRoom,
    KazmoDeviceKind.console => AppStrings.liveOpsDeviceConsole,
  };
}

String _formatClockHm(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '—';
  final parts = trimmed.split(':');
  if (parts.length >= 2) {
    final hh = parts[0].padLeft(2, '0');
    final mm = parts[1].replaceAll(RegExp(r'[^0-9]'), '').padLeft(2, '0');
    if (hh.length == 2 && mm.length >= 2) {
      return '$hh:${mm.substring(0, 2)}';
    }
  }
  return trimmed;
}

String stationTime(SessionTimerReading reading) {
  if (reading.kind == SessionTimerKind.unavailable) return '—';
  return reading.duration.inHours == 0 ? '00:${reading.text}' : reading.text;
}

int compareStationPriority(Booking a, Booking b, DateTime now) {
  int rank(Booking item) => switch (SessionTimerReading.at(item, now).kind) {
    SessionTimerKind.timeUp => 0,
    SessionTimerKind.remaining => 1,
    SessionTimerKind.elapsed => 2,
    SessionTimerKind.unavailable => 3,
  };
  final byKind = rank(a).compareTo(rank(b));
  if (byKind != 0) return byKind;
  final first = a.endDateTime, second = b.endDateTime;
  final byEnd = first == null
      ? (second == null ? 0 : 1)
      : (second == null ? -1 : first.compareTo(second));
  return byEnd != 0 ? byEnd : a.id.compareTo(b.id);
}
