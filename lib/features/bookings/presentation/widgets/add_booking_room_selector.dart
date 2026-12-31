import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/features/rooms/domain/entities/room_entity.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_state.dart';

class AddBookingRoomSelector extends StatelessWidget {
  final RoomEntity? initialRoom;
  final RoomEntity? selectedRoom;
  final ValueChanged<RoomEntity?> onRoomSelected;

  const AddBookingRoomSelector({
    super.key,
    this.initialRoom,
    required this.selectedRoom,
    required this.onRoomSelected,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final isArabic = context.locale.languageCode == 'ar';
    final fixedRoom = initialRoom;
    String roomDisplayName(RoomEntity room) => isArabic
        ? (room.nameAr.isNotEmpty ? room.nameAr : room.nameEn)
        : (room.nameEn.isNotEmpty ? room.nameEn : room.nameAr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(AppStrings.roomLabel, fontWeight: FontWeight.bold),
        SizedBox(height: 8.h),
        if (fixedRoom != null)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColorTokens.of(context).surface,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: AppColorTokens.of(
                  context,
                ).accentInk.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.sports_esports_rounded,
                  color: AppColorTokens.of(context).accentInk,
                  size: 20.r,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    roomDisplayName(fixedRoom),
                    style: TextStyle(
                      color: AppColorTokens.of(context).ink,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
                if (fixedRoom.activityNames.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorTokens.of(
                        context,
                      ).accentInk.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      fixedRoom.activityNames.first,
                      style: TextStyle(
                        color: AppColorTokens.of(context).accentInk,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          )
        else
          BlocBuilder<RoomCubit, RoomState>(
            buildWhen: (prev, curr) => prev.rooms != curr.rooms,
            builder: (context, state) {
              final rooms = state.rooms
                  .where(
                    (r) =>
                        r.status == RoomStatusEnum.available ||
                        r.id == selectedRoom?.id,
                  )
                  .toList();

              final selectedRoomInList = rooms.cast<RoomEntity?>().firstWhere(
                (r) => r?.id == selectedRoom?.id,
                orElse: () => null,
              );

              return Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: AppColorTokens.of(context).surface,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppColorTokens.of(context).border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<RoomEntity>(
                    value: selectedRoomInList,
                    hint: AppText.body(
                      AppStrings.roomLabel,
                      color: AppColorTokens.of(context).ink2,
                    ),
                    isExpanded: true,
                    dropdownColor: AppColorTokens.of(context).surface,
                    items: rooms
                        .map(
                          (room) => DropdownMenuItem<RoomEntity>(
                            value: room,
                            child: AppText.body(roomDisplayName(room)),
                          ),
                        )
                        .toList(),
                    onChanged: onRoomSelected,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
