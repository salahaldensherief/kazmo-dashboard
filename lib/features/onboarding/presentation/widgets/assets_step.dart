import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/features/categories/presentation/categories/category_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:play_spot_dashboard/features/rooms/presentation/widgets/room_dialog.dart';

import '../cubit/onboarding_cubit.dart';
import '../cubit/onboarding_state.dart';

class AssetsStep extends StatelessWidget {
  final String loungeId;

  const AssetsStep({super.key, required this.loungeId});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.assets,
          style: AppTypographyTokens.heading(
            color: tokens.ink,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s8),
        Text(
          AppStrings.assetsSubtitle,
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        BlocBuilder<OnboardingCubit, OnboardingState>(
          buildWhen: (previous, current) => previous.rooms != current.rooms,
          builder: (context, state) {
            if (state.rooms.isEmpty) {
              return _buildEmptyState(context);
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.rooms.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacingTokens.s12),
              itemBuilder: (context, index) =>
                  _buildRoomItem(context, state.rooms[index]),
            );
          },
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        AppButton(
          text: AppStrings.addRoomStation,
          variant: AppButtonVariant.outlined,
          icon: Icons.add_rounded,
          onPressed: () => _showAddRoomDialog(context),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s32),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.meeting_room_outlined, color: tokens.ink2, size: 40),
            const SizedBox(height: AppSpacingTokens.s12),
            Text(
              AppStrings.noRoomsAdded,
              textAlign: TextAlign.center,
              style: AppTypographyTokens.body(
                color: tokens.ink2,
                isArabic: isArabic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomItem(BuildContext context, dynamic room) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tokens.accentSoft,
              borderRadius: AppRadiusTokens.controlBorderRadius,
              border: Border.all(color: tokens.accentBorder),
            ),
            child: Icon(
              Icons.videogame_asset_outlined,
              color: tokens.accentInk,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room.nameEn,
                  style: AppTypographyTokens.title(
                    color: tokens.ink,
                    isArabic: isArabic,
                  ),
                ),
                const SizedBox(height: AppSpacingTokens.s4),
                Text(
                  '${room.capacity} ${AppStrings.persons} • ${room.pricePerHour} ${AppStrings.priceEgp}/hr',
                  style: AppTypographyTokens.caption(
                    color: tokens.ink2,
                    isArabic: isArabic,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: AppStrings.delete,
            icon: Icon(
              Icons.delete_outline_rounded,
              color: tokens.danger,
              size: 20,
            ),
            onPressed: () {
              context.read<OnboardingCubit>().removeRoom(room.id);
            },
          ),
        ],
      ),
    );
  }

  void _showAddRoomDialog(BuildContext context) {
    final onboardingCubit = context.read<OnboardingCubit>();
    final categoryCubit = context.read<CategoryCubit>();
    final roomCubit = context.read<RoomCubit>();

    showDialog(
      context: context,
      builder: (_) => BlocProvider<RoomCubit>.value(
        value: roomCubit,
        child: RoomDialog(
          loungeId: loungeId,
          categoryCubit: categoryCubit,
          onSave: (newRoom) => onboardingCubit.addNewRoom(newRoom),
        ),
      ),
    );
  }
}
