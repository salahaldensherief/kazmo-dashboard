import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/features/rooms/domain/entities/room_entity.dart';

class AddBookingPlayModeSelector extends StatelessWidget {
  final RoomEntity? room;
  final String selectedMode;
  final ValueChanged<String> onModeChanged;

  const AddBookingPlayModeSelector({
    super.key,
    required this.room,
    required this.selectedMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final currentRoom = room;
    if (currentRoom == null) return const SizedBox.shrink();
    final singleRate = currentRoom.hourlyRateSingle;
    final multiRate = currentRoom.hourlyRateMulti > 0
        ? currentRoom.hourlyRateMulti
        : singleRate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(AppStrings.playMode, fontWeight: FontWeight.bold),
        SizedBox(height: 8.h),
        LayoutBuilder(
          builder: (context, constraints) => SegmentedButton<String>(
            direction:
                constraints.maxWidth <
                    460 * MediaQuery.textScalerOf(context).scale(1)
                ? Axis.vertical
                : Axis.horizontal,
            segments: [
              ButtonSegment<String>(
                value: 'single',
                label: Text(
                  '${AppStrings.single} (${singleRate.toStringAsFixed(0)} ${AppStrings.egpPerHour})',
                ),
                icon: Icon(Icons.person_outline_rounded),
              ),
              ButtonSegment<String>(
                value: 'multi',
                label: Text(
                  '${AppStrings.multi} (${multiRate.toStringAsFixed(0)} ${AppStrings.egpPerHour})',
                ),
                icon: Icon(Icons.people_outline_rounded),
              ),
            ],
            selected: {selectedMode},
            onSelectionChanged: (Set<String> newSelection) {
              if (newSelection.isNotEmpty) {
                onModeChanged(newSelection.first);
              }
            },
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColorTokens.of(context).accentInk.withValues(alpha: 0.2);
                }
                return AppColorTokens.of(context).surface;
              }),
              foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColorTokens.of(context).accentInk;
                }
                return AppColorTokens.of(context).ink;
              }),
              side: WidgetStateProperty.all(
                BorderSide(color: AppColorTokens.of(context).border),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
