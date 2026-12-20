import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/core/responsive/responsive.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import '../cubit/permissions_cubit.dart';
import '../cubit/permissions_state.dart';
import '../../domain/entities/permission_item_entity.dart';

class LoungePermissionsSettingsTab extends StatefulWidget {
  const LoungePermissionsSettingsTab({super.key});

  @override
  State<LoungePermissionsSettingsTab> createState() =>
      _LoungePermissionsSettingsTabState();
}

class _LoungePermissionsSettingsTabState
    extends State<LoungePermissionsSettingsTab> {
  @override
  void initState() {
    super.initState();
    final loungeId =
        context.read<LoginCubit>().state.userLounge?.id ??
        context.read<LoginCubit>().state.user?.loungeId;
    context.read<PermissionsCubit>().fetchPermissions(
      'cashier',
      loungeId: loungeId,
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocBuilder<PermissionsCubit, PermissionsState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRoleSelector(state.selectedRole),
            SizedBox(height: 32.h),
            if (state.status == PermissionsStatus.loading &&
                state.permissions.isEmpty)
              Center(
                child: CircularProgressIndicator(color: AppColorTokens.of(context).accentInk),
              )
            else if (state.status == PermissionsStatus.failure &&
                state.permissions.isEmpty)
              Center(
                child: AppText.body(
                  state.errorMessage ?? AppStrings.errorLoadingPermissions,
                  color: AppColorTokens.of(context).danger,
                ),
              )
            else
              _buildPermissionsGrid(state.permissions, state.selectedRole),
          ],
        );
      },
    );
  }

  Widget _buildRoleSelector(String selectedRole) {
    return SegmentedButton<String>(
      segments: [
        ButtonSegment(value: 'manager', label: Text('role_manager'.tr())),
        ButtonSegment(value: 'cashier', label: Text('role_cashier'.tr())),
        ButtonSegment(value: 'staff', label: Text('role_staff'.tr())),
      ],
      selected: {selectedRole},
      onSelectionChanged: (Set<String> newSelection) {
        final loungeId =
            context.read<LoginCubit>().state.userLounge?.id ??
            context.read<LoginCubit>().state.user?.loungeId;
        context.read<PermissionsCubit>().fetchPermissions(
          newSelection.first,
          loungeId: loungeId,
        );
      },
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) return AppColorTokens.of(context).accentInk;
          return AppColorTokens.of(context).surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) return Colors.black;
          return AppColorTokens.of(context).ink;
        }),
      ),
    );
  }

  Widget _buildPermissionsGrid(
    List<PermissionItemEntity> permissions,
    String role,
  ) {
    final Map<String, List<PermissionItemEntity>> categories = {};
    for (var p in permissions) {
      categories.putIfAbsent(p.category, () => []).add(p);
    }

    final sortedCategoryKeys = categories.keys.toList()..sort();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.isMobile(context) ? 1 : 2,
        crossAxisSpacing: 24.w,
        mainAxisSpacing: 24.h,
        mainAxisExtent: Responsive.isMobile(context) ? 480.h : 420.h,
      ),
      itemCount: sortedCategoryKeys.length,
      itemBuilder: (context, index) {
        final category = sortedCategoryKeys[index];
        final categoryPermissions = categories[category] ?? [];
        return _buildCategoryCard(category, categoryPermissions, role);
      },
    );
  }

  Widget _buildCategoryCard(
    String category,
    List<PermissionItemEntity> permissions,
    String role,
  ) {
    final categoryTitle = category.tr();
    return Material(
      color: AppColorTokens.of(context).surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
        side: BorderSide(color: AppColorTokens.of(context).border),
      ),
      child: Container(
        padding: EdgeInsets.all(24.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _getCategoryIcon(category),
                SizedBox(width: 12.w),
                AppText.heading(
                  categoryTitle,
                  fontSize: 18.sp,
                  color: AppColorTokens.of(context).accentInk,
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Divider(color: AppColorTokens.of(context).border),
            Expanded(
              child: ListView.separated(
                itemCount: permissions.length,
                separatorBuilder: (context, index) =>
                    Divider(color: AppColorTokens.of(context).border, height: 1),
                itemBuilder: (context, index) =>
                    _buildPermissionTile(permissions[index], role),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getCategoryIcon(String category) {
    IconData icon;
    final lower = category.toLowerCase();
    if (lower.contains('pos') ||
        lower.contains('منيو') ||
        lower.contains('menu')) {
      icon = Icons.restaurant_menu;
    } else if (lower.contains('financial') || lower.contains('مالي')) {
      icon = Icons.account_balance_wallet_outlined;
    } else if (lower.contains('shift') || lower.contains('وردية')) {
      icon = Icons.history_toggle_off;
    } else {
      icon = Icons.settings_outlined;
    }
    return Icon(icon, color: AppColorTokens.of(context).accentInk, size: 24.r);
  }

  Widget _buildPermissionTile(PermissionItemEntity p, String role) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return SwitchListTile(
      value: p.isEnabled,
      onChanged: (val) {
        final loungeId =
            context.read<LoginCubit>().state.userLounge?.id ??
            context.read<LoginCubit>().state.user?.loungeId;
        context.read<PermissionsCubit>().togglePermission(
          role,
          p.key,
          val,
          loungeId: loungeId,
        );
      },
      title: AppText.body(
        p.nameAr.isNotEmpty && isArabic
            ? p.nameAr
            : (p.nameEn.isNotEmpty ? p.nameEn : p.key),
        fontWeight: FontWeight.bold,
      ),
      subtitle: AppText.body(
        isArabic ? p.descriptionAr : p.descriptionEn,
        color: AppColorTokens.of(context).ink2,
        fontSize: 12.sp,
      ),
      activeTrackColor: AppColorTokens.of(context).accentInk,
      activeThumbColor: AppColorTokens.of(context).ink,
      contentPadding: EdgeInsets.zero,
    );
  }
}
