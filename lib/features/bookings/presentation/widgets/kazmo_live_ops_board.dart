import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/add_booking_dialog.dart';
import 'package:play_spot_dashboard/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:play_spot_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_state.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_cubit.dart';
import 'package:play_spot_dashboard/features/shifts/presentation/shift_management/shift_state.dart';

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
                final hasOpenShift = shiftState.activeShift != null;
                final rooms = roomState.rooms;
                final activeBookings = bookingState.activeBookings;

                final attention = <Booking>[];
                final running = <Booking>[];
                final upcoming = <Booking>[];

                for (final b in activeBookings) {
                  if (b.status == BookingStatus.inProgress) {
                    if (b.paymentStatus != PaymentStatus.paid) {
                      attention.add(b);
                    } else {
                      running.add(b);
                    }
                  } else if (b.status == BookingStatus.upcoming ||
                      b.status == BookingStatus.pending) {
                    upcoming.add(b);
                  }
                }

                // Sort attention: overdue/overtime first, then open time.
                attention.sort((a, b) {
                  final aOver = _isOvertime(a);
                  final bOver = _isOvertime(b);
                  if (aOver != bOver) return aOver ? -1 : 1;
                  return a.isOpenEnded ? 1 : -1;
                });

                final occupiedRoomIds = {
                  for (final b in activeBookings)
                    if (b.status == BookingStatus.inProgress) b.roomId,
                };
                final availableRooms = rooms
                    .where(
                      (r) =>
                          r.isAvailable &&
                          r.status != RoomStatusEnum.maintenance &&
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
                      isArabic: isArabic,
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
                        title: isArabic
                            ? 'يحتاج انتباهك الآن'
                            : 'Needs attention now',
                        count: attention.length,
                        caption: isArabic
                            ? 'الأقرب للخطر أولًا'
                            : 'Highest risk first',
                        toneColor: AppColorTokens.of(context).warning,
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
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
                        title: isArabic ? 'قيد اللعب' : 'Running',
                        count: running.length,
                        caption: isArabic
                            ? 'مدفوع أو وقت مفتوح'
                            : 'Paid or open time',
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
                        title: isArabic ? 'قادم' : 'Upcoming',
                        count: upcoming.length,
                        caption: isArabic
                            ? 'حجوزات بانتظار البدء'
                            : 'Waiting to start',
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
                        title: isArabic ? 'متاح الآن' : 'Available now',
                        count: availableRooms.length,
                        caption: isArabic
                            ? 'جاهز لحجز جديد'
                            : 'Ready for booking',
                        toneColor: AppColorTokens.of(context).inkMuted,
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
                      _AvailableGrid(
                        rooms: availableRooms,
                        loungeId: widget.loungeId,
                        isArabic: isArabic,
                      ),
                    ],
                    if (totalCount == 0)
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: AppSpacingTokens.s32,
                        ),
                        child: Center(
                          child: Text(
                            isArabic
                                ? 'مفيش شغل دلوقتي'
                                : 'No active sessions right now',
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
    return KazmoStationRow(
      title: _roomTitle(booking, room, isArabic),
      kind: _deviceKindFor(room),
      platformLabel: _platformLabel(room, isArabic),
      openAreaLabel: (room?.isOpenArea ?? false)
          ? (isArabic ? 'منطقة مفتوحة' : 'Open Area')
          : null,
      stateLabel: isRunning
          ? (isArabic ? 'قيد اللعب' : 'Running')
          : (isArabic ? 'قادم' : 'Upcoming'),
      stateTone: isRunning ? KazmoTone.success : KazmoTone.accent,
      customerName: booking.userName ?? AppStrings.anonymous,
      timeText: booking.startTime.isNotEmpty ? booking.startTime : '--:--',
      amount: booking.totalPrice.toStringAsFixed(2),
      currency: AppStrings.egp,
      manageLabel: isArabic ? 'إدارة الجلسة' : 'Manage',
      onManage: () => widget.onOpenBooking(booking),
    );
  }
}

class _BoardHead extends StatelessWidget {
  const _BoardHead({
    required this.isArabic,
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

  final bool isArabic;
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
              label: isArabic ? 'الكل' : 'All',
              count: allCount,
              selected: selected == _BoardFilter.all,
              onTap: () => onSelect(_BoardFilter.all),
            ),
            KazmoPill(
              label: isArabic ? 'يحتاج انتباه' : 'Attention',
              count: attentionCount,
              dotColor: tokens.warning,
              selected: selected == _BoardFilter.attention,
              onTap: () => onSelect(_BoardFilter.attention),
            ),
            KazmoPill(
              label: isArabic ? 'قيد اللعب' : 'Running',
              count: runningCount,
              dotColor: tokens.success,
              selected: selected == _BoardFilter.running,
              onTap: () => onSelect(_BoardFilter.running),
            ),
            KazmoPill(
              label: isArabic ? 'قادم' : 'Upcoming',
              count: upcomingCount,
              dotColor: tokens.accentInk,
              selected: selected == _BoardFilter.upcoming,
              onTap: () => onSelect(_BoardFilter.upcoming),
            ),
            KazmoPill(
              label: isArabic ? 'متاح' : 'Available',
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
            AppButton(
              text: isTableView
                  ? (isArabic ? 'شبكة' : 'Grid')
                  : (isArabic ? 'جدول' : 'Table'),
              icon: isTableView
                  ? Icons.grid_view_rounded
                  : Icons.view_list_rounded,
              variant: AppButtonVariant.outlined,
              height: 40,
              onPressed: onToggleTableView,
            ),
            AppButton(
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
            ? (constraints.maxWidth - AppSpacingTokens.s16) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: AppSpacingTokens.s16,
          runSpacing: AppSpacingTokens.s16,
          children: [
            for (var i = 0; i < bookings.length; i++)
              SizedBox(
                width: cardWidth,
                child: _buildCard(context, bookings[i], i == 0),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, Booking booking, bool isPrimary) {
    final room = _findRoom(rooms, booking.roomId);
    final isOver = _isOvertime(booking);
    final isOpen = booking.isOpenEnded;
    final stateTone = isOver
        ? KazmoTone.danger
        : (isOpen ? KazmoTone.success : KazmoTone.accent);
    final stateLabel = isOver
        ? (isArabic ? 'في وقت إضافي' : 'Overtime')
        : (isOpen
              ? (isArabic ? 'وقت مفتوح' : 'Open time')
              : (isArabic ? 'جلسة محددة' : 'Timed session'));
    final counterLabel = isOver
        ? (isArabic ? 'متأخر' : 'Overtime')
        : (isOpen
              ? (isArabic ? 'الوقت المنقضي' : 'Elapsed')
              : (isArabic ? 'المتبقي للجلسة' : 'Time left'));

    final amountText = booking.totalPrice.toStringAsFixed(2);
    return KazmoStationCard(
      title: _roomTitle(booking, room, isArabic),
      stateLabel: stateLabel,
      stateTone: stateTone,
      kind: _deviceKindFor(room),
      platformLabel: _platformLabel(room, isArabic),
      openAreaLabel: (room?.isOpenArea ?? false)
          ? (isArabic ? 'منطقة مفتوحة' : 'Open Area')
          : null,
      counterLabel: counterLabel,
      counterValue: _counterValue(booking),
      counterSub: booking.endTime.isNotEmpty
          ? (isArabic
                ? 'ينتهي ${booking.endTime}'
                : 'Ends ${booking.endTime}')
          : null,
      customerName: booking.userName ?? AppStrings.anonymous,
      customerMeta: booking.userPhone ?? AppStrings.unspecified,
      dueLabel: isOpen
          ? (isArabic ? 'تقديري' : 'Estimated')
          : (isArabic ? 'المتبقي للدفع' : 'Due'),
      amount: amountText,
      currency: AppStrings.egp,
      manageLabel: isArabic ? 'إدارة الجلسة' : 'Manage session',
      collectLabel: isArabic ? 'تحصيل $amountText' : 'Collect $amountText',
      isPrimaryCollect: isPrimary,
      collectDisabledReason: hasOpenShift
          ? null
          : (isArabic
                ? 'التحصيل محتاج وردية مفتوحة'
                : 'Collecting needs an open shift'),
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
        final cols = constraints.maxWidth >= 900
            ? 4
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
                      ? (isArabic ? 'منطقة مفتوحة · متاح' : 'Open Area · Free')
                      : (isArabic ? 'متاح الآن' : 'Available now'),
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
  if (room == null) return KazmoDeviceKind.console;
  final name = '${room.nameEn} ${room.nameAr}'.toLowerCase();
  if (name.contains('pc') || name.contains('كمبيوتر') || name.contains('مكتبي')) {
    return KazmoDeviceKind.pc;
  }
  if (name.contains('billiard') || name.contains('بلياردو')) {
    return KazmoDeviceKind.billiard;
  }
  if (name.contains('vr')) return KazmoDeviceKind.vr;
  if (name.contains('room') || name.contains('غرفة')) {
    return KazmoDeviceKind.room;
  }
  return KazmoDeviceKind.console;
}

String _platformLabel(RoomEntity? room, bool isArabic) {
  if (room == null) return isArabic ? 'جهاز لعب' : 'Gaming station';
  return switch (_deviceKindFor(room)) {
    KazmoDeviceKind.pc => isArabic ? 'جهاز مكتبي' : 'Gaming PC',
    KazmoDeviceKind.billiard => isArabic ? 'بلياردو' : 'Billiards',
    KazmoDeviceKind.vr => 'VR',
    KazmoDeviceKind.room => isArabic ? 'غرفة خاصة' : 'Private room',
    KazmoDeviceKind.console => isArabic ? 'بلايستيشن' : 'Console',
  };
}

bool _isOvertime(Booking booking) {
  if (booking.isOpenEnded || booking.endTime.trim().isEmpty) return false;
  final parts = booking.endTime.trim().split(':');
  if (parts.length < 2) return false;
  final h = int.tryParse(parts[0]) ?? 0;
  final m = int.tryParse(parts[1]) ?? 0;
  final endDt = DateTime(
    booking.date.year,
    booking.date.month,
    booking.date.day,
    h,
    m,
  );
  return DateTime.now().isAfter(endDt);
}

String _counterValue(Booking booking) {
  if (booking.startTime.isNotEmpty) {
    final parts = booking.startTime.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}:00';
    }
  }
  return '00:00:00';
}
