import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/features/auth/domain/entities/user_entity.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import '../cubit/admin_management_cubit.dart';
import '../cubit/admin_management_state.dart';
import 'edit_admin_dialog.dart';

class UsersDataTable extends StatefulWidget {
  final List<UserEntity> admins;
  const UsersDataTable({super.key, required this.admins});

  @override
  State<UsersDataTable> createState() => _UsersDataTableState();
}

class _UsersDataTableState extends State<UsersDataTable> {
  String _query = '';
  String _roleFilter = 'all';

  List<UserEntity> get _filtered {
    final q = _query.trim().toLowerCase();
    return widget.admins.where((admin) {
      if (_roleFilter == 'super_admin' && admin.role != UserRole.superAdmin) {
        return false;
      }
      if (_roleFilter == 'lounge_admin' && admin.role == UserRole.superAdmin) {
        return false;
      }
      if (q.isEmpty) return true;
      return admin.name.toLowerCase().contains(q) ||
          admin.email.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final items = _filtered;

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(AppRadiusTokens.card),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: AppTextField(
                    hintText: 'search'.tr(),
                    prefixIcon: Icons.search_rounded,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FilterPill(
                      label: '${AppStrings.all} (${widget.admins.length})',
                      selected: _roleFilter == 'all',
                      onTap: () => setState(() => _roleFilter = 'all'),
                    ),
                    _FilterPill(
                      label: AppStrings.superAdmin,
                      selected: _roleFilter == 'super_admin',
                      onTap: () => setState(() => _roleFilter = 'super_admin'),
                    ),
                    _FilterPill(
                      label: AppStrings.loungeManager,
                      selected: _roleFilter == 'lounge_admin',
                      onTap: () => setState(() => _roleFilter = 'lounge_admin'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(height: 1, color: tokens.border),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              child: Column(
                children: [
                  Icon(
                    Icons.people_outline_rounded,
                    size: 40,
                    color: tokens.inkMuted,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.noResultsMatching.replaceFirst('"{}"', _query),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: tokens.inkSecondary,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 760;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isCompact) _buildHeaderRow(tokens),
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0 || !isCompact)
                        Divider(height: 1, color: tokens.border),
                      isCompact
                          ? _buildCompactRow(
                              context,
                              items[i],
                              tokens,
                              isArabic,
                            )
                          : _buildDesktopRow(
                              context,
                              items[i],
                              tokens,
                              isArabic,
                            ),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(AppColorTokens tokens) {
    final style = TextStyle(
      color: tokens.inkMuted,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );
    return Container(
      color: tokens.surfaceSubtle,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text(AppStrings.fullName, style: style)),
          Expanded(flex: 2, child: Text(AppStrings.roleLabel, style: style)),
          Expanded(flex: 2, child: Text(AppStrings.referrals, style: style)),
          Expanded(flex: 2, child: Text(AppStrings.status, style: style)),
          SizedBox(
            width: 96,
            child: Text(
              AppStrings.actions,
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopRow(
    BuildContext context,
    UserEntity admin,
    AppColorTokens tokens,
    bool isArabic,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                _avatar(admin, tokens),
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
                      const SizedBox(height: 2),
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
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: KazmoTag(
                label: admin.role == UserRole.superAdmin
                    ? AppStrings.superAdmin
                    : AppStrings.loungeManager,
                tone: admin.role == UserRole.superAdmin
                    ? KazmoTone.accent
                    : KazmoTone.neutral,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.share_outlined,
                      size: 14,
                      color: tokens.accentInk,
                    ),
                    const SizedBox(width: AppSpacingTokens.s4),
                    KazmoNumText(
                      '${admin.referralCount}',
                      size: 12.5,
                      weight: FontWeight.w700,
                    ),
                  ],
                ),
                KazmoTag(
                  label: '${admin.pointsBalance} ${AppStrings.pointsUnit}',
                  tone: KazmoTone.warning,
                  icon: Icons.stars_rounded,
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: KazmoTag(
                label: admin.isActive ? AppStrings.active : AppStrings.inactive,
                tone: admin.isActive ? KazmoTone.success : KazmoTone.danger,
                showDot: true,
              ),
            ),
          ),
          SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: AppStrings.edit,
                  icon: Icon(Icons.edit_outlined, size: 18, color: tokens.ink2),
                  onPressed: () => _showEditDialog(context, admin),
                ),
                IconButton(
                  tooltip: AppStrings.delete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: tokens.danger,
                  ),
                  onPressed: () =>
                      _confirmDelete(context, admin.id, admin.name),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactRow(
    BuildContext context,
    UserEntity admin,
    AppColorTokens tokens,
    bool isArabic,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _avatar(admin, tokens),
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
              IconButton(
                tooltip: AppStrings.edit,
                icon: Icon(Icons.edit_outlined, size: 18, color: tokens.ink2),
                onPressed: () => _showEditDialog(context, admin),
              ),
              IconButton(
                tooltip: AppStrings.delete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: tokens.danger,
                ),
                onPressed: () => _confirmDelete(context, admin.id, admin.name),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              KazmoTag(
                label: admin.role == UserRole.superAdmin
                    ? AppStrings.superAdmin
                    : AppStrings.loungeManager,
                tone: KazmoTone.accent,
              ),
              KazmoTag(
                label: admin.isActive ? AppStrings.active : AppStrings.inactive,
                tone: admin.isActive ? KazmoTone.success : KazmoTone.danger,
                showDot: true,
              ),
              KazmoTag(
                label: '${admin.pointsBalance} ${AppStrings.pointsUnit}',
                tone: KazmoTone.warning,
                icon: Icons.stars_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _avatar(UserEntity admin, AppColorTokens tokens) {
    final initial = admin.name.trim().isNotEmpty
        ? admin.name.trim().characters.first.toUpperCase()
        : '?';
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tokens.accentSoft,
        shape: BoxShape.circle,
        border: Border.all(color: tokens.accentBorder),
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: tokens.accentInk,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String adminId, String name) {
    final cubit = context.read<AdminManagementCubit>();
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    showDialog(
      context: context,
      builder: (diagContext) => AppDialog(
        title: AppStrings.deleteConfirmation,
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
        child: Text(
          '${AppStrings.deleteWarning} "$name"?',
          style: AppTypographyTokens.body(
            color: tokens.ink2,
            isArabic: isArabic,
          ),
        ),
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacingTokens.s16,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? tokens.accentSoft : tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? tokens.accentBorder : tokens.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? tokens.accentInk : tokens.inkSecondary,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
