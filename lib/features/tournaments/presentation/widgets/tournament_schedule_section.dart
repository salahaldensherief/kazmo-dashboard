import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_text_field.dart';

class TournamentScheduleSection extends StatelessWidget {
  final DateTime registrationOpensAt;
  final DateTime registrationClosesAt;
  final DateTime checkInOpensAt;
  final DateTime startDate;
  final DateTime endDate;
  final ValueChanged<DateTime> onRegistrationOpensChanged;
  final ValueChanged<DateTime> onRegistrationClosesChanged;
  final ValueChanged<DateTime> onCheckInOpensChanged;
  final ValueChanged<DateTime> onStartDateChanged;
  final ValueChanged<DateTime> onEndDateChanged;

  const TournamentScheduleSection({
    super.key,
    required this.registrationOpensAt,
    required this.registrationClosesAt,
    required this.checkInOpensAt,
    required this.startDate,
    required this.endDate,
    required this.onRegistrationOpensChanged,
    required this.onRegistrationClosesChanged,
    required this.onCheckInOpensChanged,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
  });

  Future<void> _selectDateTime(
    BuildContext context,
    DateTime initial,
    ValueChanged<DateTime> onPicked,
  ) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColorTokens.of(context).accentInk,
              onPrimary: Colors.black,
              surface: AppColorTokens.of(context).surface,
              onSurface: AppColorTokens.of(context).ink,
            ),
          ),
          child: child ?? const SizedBox(),
        );
      },
    );

    if (pickedDate != null && context.mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initial),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.dark(
                primary: AppColorTokens.of(context).accentInk,
                onPrimary: Colors.black,
                surface: AppColorTokens.of(context).surface,
                onSurface: AppColorTokens.of(context).ink,
              ),
            ),
            child: child ?? const SizedBox(),
          );
        },
      );

      final finalDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? initial.hour,
        pickedTime?.minute ?? initial.minute,
      );
      onPicked(finalDateTime);
    }
  }

  Widget _buildField(
    BuildContext context,
    String label,
    DateTime value,
    ValueChanged<DateTime> onPicked,
  ) {
    final formatted = DateFormat('yyyy/MM/dd hh:mm a').format(value);
    return InkWell(
      onTap: () => _selectDateTime(context, value, onPicked),
      child: AbsorbPointer(
        child: AppTextField(
          initialValue: formatted,
          key: ValueKey('$label-$formatted'),
          label: label,
          enabled: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.schedule,
          style: TextStyle(
            color: AppColorTokens.of(context).ink,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final useTwoCols = constraints.maxWidth >= 460;
            final spacing = 16.0;
            final itemWidth = useTwoCols
                ? (constraints.maxWidth - spacing) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: spacing,
              runSpacing: 14.h,
              children: [
                SizedBox(
                  width: itemWidth,
                  child: _buildField(
                    context,
                    AppStrings.regOpensAt,
                    registrationOpensAt,
                    onRegistrationOpensChanged,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildField(
                    context,
                    AppStrings.regClosesAt,
                    registrationClosesAt,
                    onRegistrationClosesChanged,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildField(
                    context,
                    AppStrings.checkInOpensAt,
                    checkInOpensAt,
                    onCheckInOpensChanged,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildField(
                    context,
                    AppStrings.startDate,
                    startDate,
                    onStartDateChanged,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: _buildField(
                    context,
                    AppStrings.endDate,
                    endDate,
                    onEndDateChanged,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
