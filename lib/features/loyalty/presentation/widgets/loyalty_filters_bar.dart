import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_text_field.dart';
import '../../../../art_core/widgets/custom_dropdown.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../auth/presentation/login/login_cubit.dart';
import '../cubit/loyalty_cubit.dart';
import '../cubit/loyalty_state.dart';
import 'adjust_user_points_dialog.dart';

class LoyaltyFiltersBar extends StatefulWidget {
  const LoyaltyFiltersBar({super.key});

  @override
  State<LoyaltyFiltersBar> createState() => _LoyaltyFiltersBarState();
}

class _LoyaltyFiltersBarState extends State<LoyaltyFiltersBar> {
  final TextEditingController _userSearchController = TextEditingController();
  final _userSearchDebouncer = Debouncer(
    delay: const Duration(milliseconds: 400),
  );

  @override
  void dispose() {
    _userSearchDebouncer.dispose();
    _userSearchController.dispose();
    super.dispose();
  }

  void _pickDateRange(BuildContext context, LoyaltyCubit cubit) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColorTokens.of(context).accentInk,
              onPrimary: AppColorTokens.of(context).onAccent,
              surface: AppColorTokens.of(context).surface,
              onSurface: AppColorTokens.of(context).ink,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null) {
      cubit.updateFilters(startDate: picked.start, endDate: picked.end);
    }
  }

  void _showAdjustPointsDialog(BuildContext context, LoyaltyCubit cubit) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AdjustUserPointsDialog(
        loadUsers: cubit.adjustmentUsers,
        loadBalance: cubit.verifiedPoints,
        onAdjust: (userId, pointsDelta, reason) {
          return cubit.adjustUserPoints(
            userId: userId,
            pointsDelta: pointsDelta,
            reason: reason,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loyaltyCubit = context.read<LoyaltyCubit>();
    final isSuperAdmin =
        context.watch<LoginCubit>().state.user?.isSuperAdmin ?? false;

    return BlocBuilder<LoyaltyCubit, LoyaltyState>(
      buildWhen: (a, b) =>
          a.startDate != b.startDate ||
          a.endDate != b.endDate ||
          a.levels != b.levels ||
          a.selectedLevelId != b.selectedLevelId ||
          a.selectedReferralStatus != b.selectedReferralStatus,
      builder: (context, state) {
        final start = state.startDate;
        final end = state.endDate;
        final dateLabel = start != null && end != null
            ? '${DateFormat('yyyy-MM-dd').format(start)} - ${DateFormat('yyyy-MM-dd').format(end)}'
            : AppStrings.filterByDate;

        final isArabic = context.locale.languageCode == 'ar';

        final levelItems = ['all', ...state.levels.map((l) => l.id)];
        final statusItems = ['all', 'completed', 'pending'];

        final selectedLevel = levelItems.contains(state.selectedLevelId)
            ? (state.selectedLevelId ?? "all")
            : 'all';

        final selectedStatus =
            statusItems.contains(state.selectedReferralStatus)
            ? (state.selectedReferralStatus ?? "all")
            : 'all';

        return Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: AppColorTokens.of(context).surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColorTokens.of(context).border),
          ),
          child: Wrap(
            spacing: 16.w,
            runSpacing: 16.h,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              // Date Range Picker Button
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppStrings.filterByDate,
                    style: TextStyle(
                      color: AppColorTokens.of(context).ink,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  AppButton(
                    onPressed: () => _pickDateRange(context, loyaltyCubit),
                    icon: Icons.date_range_outlined,
                    text: dateLabel,
                    variant: AppButtonVariant.outlined,
                  ),
                ],
              ),

              // Level Filter Dropdown
              SizedBox(
                width: 170.w,
                child: CustomDropdown<String>(
                  label: AppStrings.filterByLevel,
                  value: selectedLevel,
                  items: levelItems,
                  itemLabel: (item) {
                    if (item == 'all') return AppStrings.all;
                    for (final l in state.levels) {
                      if (l.id == item) {
                        return isArabic ? l.nameAr : l.nameEn;
                      }
                    }
                    return AppStrings.all;
                  },
                  onChanged: (val) {
                    loyaltyCubit.updateFilters(
                      levelId: val == 'all' ? '' : val,
                    );
                  },
                ),
              ),

              // Referral Status Filter Dropdown
              SizedBox(
                width: 170.w,
                child: CustomDropdown<String>(
                  label: AppStrings.filterByStatus,
                  value: selectedStatus,
                  items: statusItems,
                  itemLabel: (item) {
                    if (item == 'completed') return AppStrings.completed;
                    if (item == 'pending') return AppStrings.pending;
                    return AppStrings.all;
                  },
                  onChanged: (val) {
                    loyaltyCubit.updateFilters(referralStatus: val ?? 'all');
                  },
                ),
              ),

              // User Search Field
              SizedBox(
                width: 220.w,
                child: AppTextField(
                  label: AppStrings.filterByUser,
                  controller: _userSearchController,
                  hintText: AppStrings.userSearchHint,
                  prefixIcon: Icons.search,
                  onChanged: (val) {
                    _userSearchDebouncer.run(() {
                      loyaltyCubit.updateFilters(userId: val);
                    });
                  },
                ),
              ),

              // Clear Filters Button
              IconButton(
                onPressed: () {
                  _userSearchDebouncer.cancel();
                  _userSearchController.clear();
                  loyaltyCubit.clearFilters();
                },
                icon: Icon(
                  Icons.filter_alt_off_outlined,
                  color: AppColorTokens.of(context).danger,
                ),
                tooltip: AppStrings.resetFilters,
              ),

              // Adjust User Points Button (Super Admin Only)
              if (isSuperAdmin)
                AppButton(
                  text: AppStrings.adjustUserPoints,
                  icon: Icons.edit_attributes_outlined,
                  variant: AppButtonVariant.gradient,
                  onPressed: () =>
                      _showAdjustPointsDialog(context, loyaltyCubit),
                ),
            ],
          ),
        );
      },
    );
  }
}
