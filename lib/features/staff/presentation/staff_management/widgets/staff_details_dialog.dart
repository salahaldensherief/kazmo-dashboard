import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import 'package:kazmo_dashboard/features/staff/domain/entities/staff_entity.dart';

import '../../../../../art_core/widgets/app_avatar.dart';
import '../../../../../art_core/widgets/app_cached_image.dart';
import '../../../../../art_core/widgets/app_dialog.dart';
import '../../../../../core/di/di.dart';
import '../../../../auth/presentation/login/login_cubit.dart';
import '../../../../permissions/domain/repositories/permissions_repository.dart';
import 'staff_permissions_dialog.dart';

class StaffDetailsDialog extends StatelessWidget {
  final StaffEntity staff;

  const StaffDetailsDialog({super.key, required this.staff});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return AppDialog(
      title: staff.name,
      icon: Icons.badge_outlined,
      width: 600.w,
      actions: [
        if ((context.read<LoginCubit>().state.user?.isOwner == true ||
                context.read<LoginCubit>().state.user?.isSuperAdmin == true) &&
            context.read<LoginCubit>().state.user?.id != staff.id &&
            ![
              'owner',
              'lounge_owner',
              'super_admin',
              'superadmin',
            ].contains(staff.role.toLowerCase().trim()))
          AppButton(
            text: 'staff_custom_permissions'.tr(),
            icon: Icons.admin_panel_settings_outlined,
            onPressed: () => showDialog<void>(
              context: context,
              useRootNavigator: false,
              builder: (_) => StaffPermissionsDialog(
                staff: staff,
                repository: sl<PermissionsRepository>(),
              ),
            ),
          ),
        AppButton(
          text: AppStrings.close,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(
                radius: 24.r,
                imageUrl: staff.avatarUrl,
                backgroundColor: AppColorTokens.of(
                  context,
                ).accentInk.withValues(alpha: 0.1),
                fallback: Icon(
                  Icons.person,
                  color: AppColorTokens.of(context).accentInk,
                  size: 24.r,
                ),
              ),
              SizedBox(width: AppSpacingTokens.s12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.subHeading(
                      staff.name,
                      fontSize: 16.sp,
                      maxLines: 1,
                    ),
                    SizedBox(height: AppSpacingTokens.s4.h),
                    _buildRoleBadge(context, staff.role),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacingTokens.s16.h),
          Divider(color: AppColorTokens.of(context).border),
          SizedBox(height: AppSpacingTokens.s12.h),

          _buildSectionTitle(
            context,
            Icons.contact_mail_outlined,
            AppStrings.contactLabel,
          ),
          SizedBox(height: AppSpacingTokens.s12.h),
          _buildInfoRow(
            context,
            Icons.email_outlined,
            AppStrings.email,
            staff.email,
          ),
          _buildInfoRow(
            context,
            Icons.phone_android_outlined,
            AppStrings.staffPhone,
            staff.phone ?? 'N/A',
          ),

          Divider(color: AppColorTokens.of(context).border),
          SizedBox(height: AppSpacingTokens.s8.h),

          _buildSectionTitle(
            context,
            Icons.badge_outlined,
            AppStrings.nationalIdentityDetails,
          ),
          SizedBox(height: AppSpacingTokens.s12.h),
          _buildInfoRow(
            context,
            Icons.numbers_outlined,
            AppStrings.nationalIdNumber,
            staff.nationalIdNumber ?? 'N/A',
          ),

          SizedBox(height: AppSpacingTokens.s16.h),
          Row(
            children: [
              Expanded(
                child: _buildIdCardPreview(
                  context,
                  AppStrings.idFront,
                  staff.idFrontUrl,
                ),
              ),
              SizedBox(width: AppSpacingTokens.s16.w),
              Expanded(
                child: _buildIdCardPreview(
                  context,
                  AppStrings.idBack,
                  staff.idBackUrl,
                ),
              ),
            ],
          ),

          SizedBox(height: AppSpacingTokens.s24.h),
          Divider(color: AppColorTokens.of(context).border),
          SizedBox(height: AppSpacingTokens.s8.h),

          _buildSectionTitle(
            context,
            Icons.history_outlined,
            AppStrings.shiftHistory,
          ),
          SizedBox(height: AppSpacingTokens.s8.h),
          AppText.body(
            '${AppStrings.memberSince} ${DateFormat('MMM yyyy').format(staff.createdAt)}',
            color: AppColorTokens.of(context).ink2,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18.r, color: AppColorTokens.of(context).accentInk),
        SizedBox(width: AppSpacingTokens.s8.w),
        AppText.subHeading(
          title,
          fontSize: 14.sp,
          color: AppColorTokens.of(context).ink,
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Icon(icon, size: 14.r, color: AppColorTokens.of(context).ink2),
          SizedBox(width: AppSpacingTokens.s8.w),
          AppText.body("$label: ", color: AppColorTokens.of(context).ink2),
          AppText.body(
            value,
            fontWeight: FontWeight.bold,
            color: AppColorTokens.of(context).ink,
          ),
        ],
      ),
    );
  }

  Widget _buildIdCardPreview(BuildContext context, String label, String? url) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.body(
          label,
          fontSize: 12.sp,
          color: AppColorTokens.of(context).ink2,
        ),
        SizedBox(height: AppSpacingTokens.s8.h),
        GestureDetector(
          onTap: url != null ? () => _showFullscreenImage(context, url) : null,
          child: Container(
            height: 120.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColorTokens.of(context).ink.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColorTokens.of(context).border),
            ),
            clipBehavior: Clip.antiAlias,
            child: url != null
                ? AppCachedImage(imageUrl: url, fit: BoxFit.cover)
                : Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColorTokens.of(context).ink2,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  void _showFullscreenImage(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColorTokens.of(context).surface.withAlpha(0),
        insetPadding: EdgeInsets.all(40.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(child: AppCachedImage(imageUrl: url)),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: IconButton(
                icon: Icon(
                  Icons.close,
                  color: AppColorTokens.of(context).ink,
                  size: 30,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge(BuildContext context, String role) {
    final cleanRole = role.toLowerCase().trim();
    if (cleanRole == 'owner' ||
        cleanRole == 'lounge_owner' ||
        cleanRole == 'lounge_admin') {
      return StatusBadge.secondary(AppStrings.loungeOwnerLabel);
    }
    if (cleanRole == 'manager') {
      return StatusBadge.secondary(AppStrings.manager);
    }
    if (cleanRole == 'super_admin' || cleanRole == 'superadmin') {
      return StatusBadge.secondary(AppStrings.superAdmin);
    }
    return StatusBadge.info(AppStrings.cashierLabel);
  }
}
