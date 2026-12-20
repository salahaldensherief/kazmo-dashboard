import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:play_spot_dashboard/features/auth/presentation/login/login_cubit.dart';
import '../cubit/admin_management_cubit.dart';
import '../cubit/admin_management_state.dart';
import 'edit_admin_dialog.dart';

class UsersDataTable extends StatelessWidget {
  final List<UserEntity> admins;
  const UsersDataTable({super.key, required this.admins});

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return DataTableWidget(
      columns: [
        AppStrings.fullName,
        AppStrings.email,
        AppStrings.roleLabel,
        AppStrings.referrals,
        AppStrings.pointsBalance,
        AppStrings.status,
        AppStrings.actions,
      ],
      mobileCardBuilder: (context, index) =>
          _buildUserCard(context, admins[index]),
      rows: admins
          .map(
            (admin) => DataRow(
              cells: [
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: tokens.accentSoft,
                        child: Text(
                          admin.name.isNotEmpty
                              ? admin.name[0].toUpperCase()
                              : '?',
                          style: AppTypographyTokens.label(
                            color: tokens.accentInk,
                            isArabic: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacingTokens.s12),
                      Text(
                        admin.name,
                        style: AppTypographyTokens.bodyStrong(
                          color: tokens.ink,
                          isArabic: isArabic,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    admin.email,
                    style: AppTypographyTokens.caption(
                      color: tokens.ink2,
                      isArabic: false,
                    ),
                  ),
                ),
                DataCell(
                  KazmoTag(
                    label: admin.role == UserRole.superAdmin
                        ? AppStrings.superAdmin
                        : AppStrings.loungeManager,
                    tone: KazmoTone.accent,
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.share_outlined,
                        size: 16,
                        color: tokens.accentInk,
                      ),
                      const SizedBox(width: 6),
                      KazmoNumText(
                        '${admin.referralCount}',
                        size: 13,
                        weight: FontWeight.w700,
                      ),
                    ],
                  ),
                ),
                DataCell(
                  KazmoTag(
                    label: '${admin.pointsBalance} ${AppStrings.pointsUnit}',
                    tone: KazmoTone.warning,
                    icon: Icons.stars_rounded,
                  ),
                ),
                DataCell(
                  KazmoTag(
                    label: AppStrings.active,
                    tone: KazmoTone.success,
                    showDot: true,
                  ),
                ),
                DataCell(_buildActions(context, admin)),
              ],
            ),
          )
          .toList(),
    );
  }

  Widget _buildUserCard(BuildContext context, UserEntity admin) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: tokens.accentSoft,
                child: Text(
                  admin.name.isNotEmpty ? admin.name[0].toUpperCase() : '?',
                  style: AppTypographyTokens.title(
                    color: tokens.accentInk,
                    isArabic: false,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      admin.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.bodyStrong(
                        color: tokens.ink,
                        isArabic: isArabic,
                      ),
                    ),
                    Text(
                      admin.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.caption(
                        color: tokens.ink2,
                        isArabic: false,
                      ),
                    ),
                  ],
                ),
              ),
              _buildActions(context, admin),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s12),
          Wrap(
            spacing: AppSpacingTokens.s8,
            runSpacing: AppSpacingTokens.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.share_outlined,
                    size: 16,
                    color: tokens.accentInk,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${AppStrings.referrals}: ',
                    style: AppTypographyTokens.caption(
                      color: tokens.ink2,
                      isArabic: isArabic,
                    ),
                  ),
                  KazmoNumText('${admin.referralCount}', size: 12),
                ],
              ),
              KazmoTag(
                label: '${admin.pointsBalance} ${AppStrings.pointsUnit}',
                tone: KazmoTone.warning,
                icon: Icons.stars_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSpacingTokens.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              KazmoTag(
                label: admin.role == UserRole.superAdmin
                    ? AppStrings.superAdmin
                    : AppStrings.loungeManager,
                tone: KazmoTone.accent,
              ),
              KazmoTag(
                label: AppStrings.active,
                tone: KazmoTone.success,
                showDot: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, UserEntity admin) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return PopupMenuButton(
      icon: Icon(Icons.more_vert, color: tokens.ink2),
      color: tokens.surface,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18, color: tokens.ink),
              const SizedBox(width: AppSpacingTokens.s12),
              Text(
                AppStrings.edit,
                style: AppTypographyTokens.body(
                  color: tokens.ink,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, size: 18, color: tokens.danger),
              const SizedBox(width: AppSpacingTokens.s12),
              Text(
                AppStrings.delete,
                style: AppTypographyTokens.body(
                  color: tokens.danger,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        if (value == 'edit') {
          _showEditDialog(context, admin);
        } else if (value == 'delete') {
          _confirmDelete(context, admin.id, admin.name);
        }
      },
    );
  }

  void _confirmDelete(BuildContext context, String adminId, String name) {
    final cubit = context.read<AdminManagementCubit>();
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    showDialog(
      context: context,
      builder: (diagContext) => AlertDialog(
        backgroundColor: tokens.surface,
        title: Text(
          AppStrings.deleteConfirmation,
          style: AppTypographyTokens.title(
            color: tokens.ink,
            isArabic: isArabic,
          ),
        ),
        content: Text(
          '${AppStrings.deleteWarning} "$name"?',
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(diagContext),
          ),
          AppButton(
            text: AppStrings.delete,
            variant: AppButtonVariant.danger,
            onPressed: () async {
              Navigator.pop(diagContext);
              final currentUser = context.read<LoginCubit>().state.user;
              await cubit.deleteAdmin(
                adminId,
                isSuperAdmin: currentUser?.isSuperAdmin ?? false,
              );
            },
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, UserEntity admin) {
    final cubit = context.read<AdminManagementCubit>();
    final tokens = AppColorTokens.of(context);
    showDialog(
      context: context,
      builder: (diagContext) =>
          BlocConsumer<AdminManagementCubit, AdminManagementState>(
            bloc: cubit,
            listenWhen: (prev, curr) => prev.status != curr.status,
            buildWhen: (prev, curr) => prev.status != curr.status,
            listener: (context, state) {
              if (state.status == AdminManagementStatus.success) {
                Navigator.pop(diagContext);
              } else if (state.status == AdminManagementStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage ?? AppStrings.error),
                    backgroundColor: tokens.danger,
                  ),
                );
              }
            },
            builder: (context, state) {
              return EditAdminDialog(
                admin: admin,
                isLoading: state.status == AdminManagementStatus.loading,
                onSave: (name, email) {
                  cubit.updateAdmin(admin.id, name: name, email: email);
                },
              );
            },
          ),
    );
  }
}
