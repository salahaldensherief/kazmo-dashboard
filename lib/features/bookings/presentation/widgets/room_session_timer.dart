import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import '../../domain/services/session_timer_reading.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import '../../domain/entities/booking.dart';
import 'session_time_builder.dart';

/// A native, accessible timer. The server schedule remains authoritative.
class RoomSessionTimer extends StatelessWidget {
  final Booking booking;
  const RoomSessionTimer({super.key, required this.booking});

  @override
  Widget build(BuildContext context) => SessionTimeBuilder(
    builder: (context, now) {
      final reading = SessionTimerReading.at(booking, now);
      final value = reading.text;
      final expired = reading.kind == SessionTimerKind.timeUp;
      final label = switch (reading.kind) {
        SessionTimerKind.elapsed => [
          AppStrings.openTime,
          AppStrings.elapsedTime,
        ].join(' · '),
        SessionTimerKind.remaining => AppStrings.remainingTime,
        SessionTimerKind.timeUp => AppStrings.timeUp,
        SessionTimerKind.unavailable => 'cashier.unavailable'.tr(),
      };
      return Semantics(
        label: '$label $value',
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 30,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: expired
                      ? AppColorTokens.of(context).warning
                      : Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.3,
                  color: AppColorTokens.of(
                    context,
                  ).onAccent.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
