import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/core/audio/audio_service.dart';
import 'package:kazmo_dashboard/core/di/di.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/bookings/domain/services/session_timer_reading.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_cubit.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/cubit/booking_state.dart';
import 'package:kazmo_dashboard/features/bookings/presentation/widgets/booking_details_dialog.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';

/// Watches active fixed-duration sessions and raises a deduplicated audio + visual
/// time-up alarm for staff/owners when a session reaches 00:00.
///
/// Re-arms automatically if an approved extension moves [Booking.endDateTime] forward.
class SessionTimeUpBanner extends StatefulWidget {
  final DateTime Function()? clock;
  final Future<void> Function()? onAlarm;
  final bool isLiveOperationsRoute;

  const SessionTimeUpBanner({
    super.key,
    this.clock,
    this.onAlarm,
    this.isLiveOperationsRoute = true,
  });

  @override
  State<SessionTimeUpBanner> createState() => _SessionTimeUpBannerState();
}

class _SessionTimeUpBannerState extends State<SessionTimeUpBanner> {
  final Set<String> _alertedKeys = <String>{};
  final Set<String> _dismissedKeys = <String>{};
  Timer? _ticker;
  DateTime _now = DateTime.now();

  DateTime _currentNow() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _now = _currentNow();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final nextNow = _currentNow();
      setState(() => _now = nextNow);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _alertKey(Booking booking) {
    final endMs = booking.endDateTime?.toUtc().millisecondsSinceEpoch ?? 0;
    return '${booking.id}|$endMs';
  }

  String _localizedRoomName(
    BuildContext context,
    Booking booking,
    bool isArabic,
  ) {
    final roomCubit = context.read<RoomCubit?>();
    if (roomCubit != null) {
      for (final room in roomCubit.state.rooms) {
        if (room.id == booking.roomId) {
          final preferred = isArabic
              ? (room.nameAr.isNotEmpty ? room.nameAr : room.nameEn)
              : (room.nameEn.isNotEmpty ? room.nameEn : room.nameAr);
          if (preferred.isNotEmpty) return preferred;
        }
      }
    }
    return booking.roomName.isNotEmpty ? booking.roomName : AppStrings.roomLabel;
  }

  String _isolate(String value) => '\u2068$value\u2069';

  void _triggerAlarmOnce(List<Booking> expiredBookings) {
    bool shouldSound = false;
    final activeKeys = <String>{};
    for (final booking in expiredBookings) {
      final key = _alertKey(booking);
      activeKeys.add(key);
      if (!_alertedKeys.contains(key)) {
        _alertedKeys.add(key);
        shouldSound = true;
      }
    }
    _alertedKeys.removeWhere((k) => !activeKeys.contains(k));
    _dismissedKeys.removeWhere((k) => !activeKeys.contains(k));

    if (!shouldSound) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final customAlarm = widget.onAlarm;
      if (customAlarm != null) {
        unawaited(customAlarm());
      } else if (sl.isRegistered<AudioService>()) {
        unawaited(sl<AudioService>().playSessionTimeUpAlarm());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<BookingCubit, BookingState>(
      buildWhen: (prev, curr) => prev.bookings != curr.bookings,
      builder: (context, state) {
        final expired = state.activeBookings.where((booking) {
          if (booking.status != BookingStatus.inProgress) return false;
          if (booking.isOpenEnded || !booking.hasSessionTiming) return false;
          final reading = SessionTimerReading.at(booking, _now);
          return reading.kind == SessionTimerKind.timeUp;
        }).toList(growable: false);

        _triggerAlarmOnce(expired);

        final visible = expired
            .where((b) => !_dismissedKeys.contains(_alertKey(b)))
            .toList(growable: false);

        if (visible.isEmpty) return const SizedBox.shrink();

        final tokens = AppColorTokens.of(context);
        final isArabic = Directionality.of(context) == TextDirection.rtl;
        final primary = visible.first;
        final remainingCount = visible.length - 1;
        final roomLabel = _isolate(
          _localizedRoomName(context, primary, isArabic),
        );
        final customerLabel = _isolate(
          primary.userName ?? AppStrings.anonymous,
        );

        // On non-Live-Ops routes, keep a slim 1-row ticker so screens like
        // Tournaments and Operational Cockpit keep full vertical space.
        if (!widget.isLiveOperationsRoute) {
          return Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacingTokens.s16,
              AppSpacingTokens.s8,
              AppSpacingTokens.s16,
              0,
            ),
            child: Container(
              key: ValueKey('session-time-up-compact-${visible.length}'),
              width: double.infinity,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacingTokens.s12,
                vertical: AppSpacingTokens.s8,
              ),
              decoration: BoxDecoration(
                color: tokens.danger.withValues(alpha: 0.12),
                borderRadius: AppRadiusTokens.controlBorderRadius,
                border: Border.all(color: tokens.danger.withValues(alpha: 0.7)),
              ),
              child: Row(
                children: [
                  Icon(Icons.alarm_on_rounded, color: tokens.danger, size: 18),
                  const SizedBox(width: AppSpacingTokens.s8),
                  Expanded(
                    child: Text(
                      '${AppStrings.sessionTimeUpBannerTitle} · ${AppStrings.sessionTimeUpCompactSummary(visible.length)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.caption(
                        color: tokens.danger,
                        isArabic: isArabic,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                  AppButton(
                    text: AppStrings.viewLiveOpsAction,
                    variant: AppButtonVariant.danger,
                    height: 32,
                    fontSize: 12,
                    onPressed: () => context.go(RouterKeys.loungeAdminLiveOps),
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                  IconButton(
                    tooltip: AppStrings.sessionTimeUpDismiss,
                    icon: Icon(Icons.close_rounded, color: tokens.ink2, size: 18),
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      setState(() {
                        for (final b in visible) {
                          _dismissedKeys.add(_alertKey(b));
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        }

        // On Live Operations, show a compact single-row alert for the most
        // urgent expired session with an inline +N counter.
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacingTokens.s16,
            AppSpacingTokens.s8,
            AppSpacingTokens.s16,
            0,
          ),
          child: Container(
            key: ValueKey('session-time-up-${primary.id}'),
            width: double.infinity,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacingTokens.s12,
              vertical: AppSpacingTokens.s8,
            ),
            decoration: BoxDecoration(
              color: tokens.danger.withValues(alpha: 0.12),
              borderRadius: AppRadiusTokens.cardBorderRadius,
              border: Border.all(color: tokens.danger, width: 1.5),
            ),
            child: Wrap(
              spacing: AppSpacingTokens.s12,
              runSpacing: AppSpacingTokens.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.alarm_on_rounded,
                      color: tokens.danger,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacingTokens.s8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  AppStrings.sessionTimeUpBannerTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypographyTokens.bodyStrong(
                                    color: tokens.danger,
                                    isArabic: isArabic,
                                  ),
                                ),
                              ),
                              if (remainingCount > 0) ...[
                                const SizedBox(width: AppSpacingTokens.s8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.danger,
                                    borderRadius:
                                        AppRadiusTokens.pillBorderRadius,
                                  ),
                                  child: Text(
                                    '+$remainingCount',
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      color: tokens.onAccent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            AppStrings.sessionTimeUpBannerBody(
                              roomLabel,
                              customerLabel,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypographyTokens.caption(
                              color: tokens.ink,
                              isArabic: isArabic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppButton(
                      text: AppStrings.sessionTimeUpOpenBooking,
                      variant: AppButtonVariant.danger,
                      icon: Icons.stop_circle_outlined,
                      height: 36,
                      onPressed: () => BookingDetailsDialog.show(
                        context,
                        booking: primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacingTokens.s8),
                    AppButton(
                      text: AppStrings.sessionTimeUpDismiss,
                      variant: AppButtonVariant.outlined,
                      height: 36,
                      onPressed: () {
                        setState(() {
                          for (final b in visible) {
                            _dismissedKeys.add(_alertKey(b));
                          }
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
