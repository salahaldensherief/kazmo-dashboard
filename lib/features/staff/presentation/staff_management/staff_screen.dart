import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_stat_tile.dart';
import 'package:kazmo_dashboard/core/responsive/app_breakpoints.dart';
import 'package:kazmo_dashboard/features/staff/domain/entities/staff_entity.dart';
import 'package:kazmo_dashboard/core/utils/debouncer.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_state.dart';
import 'package:kazmo_dashboard/features/staff/presentation/staff_management/staff_cubit.dart';
import 'package:kazmo_dashboard/features/staff/presentation/staff_management/staff_state.dart';
import 'package:kazmo_dashboard/features/staff/presentation/staff_management/widgets/add_staff_dialog.dart';
import 'package:kazmo_dashboard/features/staff/presentation/staff_management/widgets/staff_details_dialog.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  final _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 400));

  @override
  void initState() {
    super.initState();
    context.read<StaffCubit>().fetchStaff(
      context.read<LoginCubit>().state.user?.loungeId ?? '',
    );
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final user = context.select((LoginCubit cubit) => cubit.state.user);
    final loungeId = user?.loungeId ?? '';
    final isMobile = AppBreakpoints.isMobile(context);
    final colors = AppColorTokens.of(context);

    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (a, b) => a.user?.loungeId != b.user?.loungeId,
      listener: (context, state) =>
          context.read<StaffCubit>().fetchStaff(state.user?.loungeId ?? ''),
      child: BlocListener<StaffCubit, StaffState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status.isFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? AppStrings.actionFailed),
                backgroundColor: colors.danger,
              ),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 16.r : 24.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KazmoPageHeader(
                title: AppStrings.staffManagement,
                subtitle: AppStrings.staffManagementDesc,
                actions: [
                  if (user?.canManageStaff == true)
                    AppButton(
                      text: AppStrings.addStaff,
                      icon: Icons.person_add_outlined,
                      onPressed: () => _showStaffDialog(context, loungeId),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              BlocBuilder<StaffCubit, StaffState>(
                buildWhen: (prev, curr) => prev.staffList != curr.staffList,
                builder: (context, state) {
                  final total = state.staffList.length;
                  final active = state.staffList
                      .where((s) => s.isActive)
                      .length;
                  final managers = state.staffList.where((s) {
                    final r = s.role.toLowerCase().trim();
                    return r == 'owner' ||
                        r == 'lounge_owner' ||
                        r == 'lounge_admin' ||
                        r == 'manager';
                  }).length;
                  final inactive = total - active;

                  return KazmoStatStrip(
                    tiles: [
                      KazmoStatTile(
                        label: 'staff_kpi_total'.tr(),
                        value: '$total',
                        icon: Icons.groups_outlined,
                        accentColor: colors.accentInk,
                      ),
                      KazmoStatTile(
                        label: 'staff_kpi_active'.tr(),
                        value: '$active',
                        icon: Icons.verified_outlined,
                        accentColor: colors.success,
                      ),
                      KazmoStatTile(
                        label: 'staff_kpi_managers'.tr(),
                        value: '$managers',
                        icon: Icons.shield_outlined,
                        accentColor: colors.purple,
                      ),
                      KazmoStatTile(
                        label: 'staff_kpi_inactive'.tr(),
                        value: '$inactive',
                        icon: Icons.block_outlined,
                        accentColor: colors.danger,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: isMobile ? double.infinity : 400.w,
                child: AppTextField(
                  hintText: AppStrings.searchStaff,
                  prefixIcon: Icons.search,
                  onChanged: (val) => _searchDebouncer.run(
                    () => context.read<StaffCubit>().setSearchQuery(val),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<StaffCubit, StaffState>(
                  buildWhen: (previous, current) =>
                      previous.status != current.status ||
                      previous.staffList != current.staffList ||
                      previous.searchQuery != current.searchQuery,
                  builder: (context, state) {
                    if (state.status.isLoading) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: colors.accent),
                            const SizedBox(height: 16),
                            Text(
                              AppStrings.loadingTeam,
                              style: TextStyle(color: colors.inkSecondary),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state.status.isFailure && state.staffList.isEmpty) {
                      return Center(
                        child: AppButton(
                          text: AppStrings.retry,
                          onPressed: () =>
                              context.read<StaffCubit>().fetchStaff(loungeId),
                        ),
                      );
                    }
                    if (state.staffList.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64.r,
                              color: colors.inkMuted.withValues(alpha: 0.4),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              AppStrings.noStaffFound,
                              style: TextStyle(
                                color: colors.inkSecondary,
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final filteredList = state.filteredStaff;

                    if (filteredList.isEmpty && state.searchQuery.isNotEmpty) {
                      return Center(
                        child: Text(
                          AppStrings.noResultsMatching.replaceFirst(
                            "\"{}\"",
                            state.searchQuery,
                          ),
                          style: TextStyle(color: colors.inkSecondary),
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      child: DataTableWidget(
                        columns: [
                          AppStrings.fullName,
                          AppStrings.email,
                          AppStrings.staffPhone,
                          AppStrings.roleLabel,
                          AppStrings.accountStatus,
                          if (user?.canManageStaff == true) AppStrings.actions,
                        ],
                        rows: filteredList.map((staff) {
                          return DataRow(
                            onSelectChanged: (_) => _showDetailsDialog(staff),
                            cells: [
                              DataCell(
                                Text(
                                  staff.name,
                                  style: TextStyle(
                                    color: colors.ink,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  staff.email,
                                  style: TextStyle(color: colors.inkSecondary),
                                ),
                              ),
                              DataCell(
                                Text(
                                  staff.phone ?? AppStrings.notAssigned,
                                  style: TextStyle(color: colors.inkSecondary),
                                ),
                              ),
                              DataCell(_buildRoleBadge(staff.role)),
                              DataCell(_buildStatusBadge(staff.isActive)),
                              if (user?.canManageStaff == true)
                                DataCell(_buildActions(staff, loungeId)),
                            ],
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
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

  Widget _buildStatusBadge(bool isActive) {
    return isActive
        ? StatusBadge.success(AppStrings.active)
        : StatusBadge.danger(AppStrings.freezeAccount);
  }

  Widget _buildActions(StaffEntity staff, String loungeId) {
    final colors = AppColorTokens.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.edit_outlined, color: colors.accent, size: 20.r),
          onPressed: () => _showStaffDialog(context, loungeId, staff: staff),
          tooltip: AppStrings.editStaff,
        ),
        AppButton(
          text: staff.isActive ? AppStrings.freezeAccount : AppStrings.activate,
          variant: staff.isActive
              ? AppButtonVariant.danger
              : AppButtonVariant.success,
          onPressed: () => _changeStatus(staff, loungeId),
        ),
        const SizedBox(width: 8),
        AppButton(
          text: AppStrings.delete,
          variant: AppButtonVariant.danger,
          onPressed: () => _confirmDelete(staff, loungeId),
        ),
      ],
    );
  }

  void _showStaffDialog(
    BuildContext context,
    String loungeId, {
    StaffEntity? staff,
  }) {
    final staffCubit = context.read<StaffCubit>();
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (diagContext) =>
          AddStaffDialog(loungeId: loungeId, cubit: staffCubit, staff: staff),
    );
  }

  void _showDetailsDialog(StaffEntity staff) {
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (context) => StaffDetailsDialog(staff: staff),
    );
  }

  bool _canAct(StaffEntity staff, String loungeId) {
    if (!mounted || loungeId.isEmpty) return false;
    final user = context.read<LoginCubit>().state.user;
    return user?.loungeId == loungeId &&
        user?.canManageStaff == true &&
        context.read<StaffCubit>().state.staffList.any(
          (entry) => entry.id == staff.id && entry.isActive == staff.isActive,
        );
  }

  Future<void> _changeStatus(StaffEntity staff, String loungeId) async {
    if (!_canAct(staff, loungeId)) return;
    if (staff.isActive) {
      final confirmed = await AppDialog.confirm(
        context: context,
        title: AppStrings.freezeAccount,
        message: '${AppStrings.confirmFreezeStaff} (${staff.name})',
        confirmText: AppStrings.freezeAccount,
        confirmColor: AppColorTokens.of(context).danger,
      );
      if (!mounted || confirmed != true || !_canAct(staff, loungeId)) return;
    }
    await context.read<StaffCubit>().toggleStaffStatus(
      staff.id,
      staff.isActive,
      loungeId,
      currentUser: context.read<LoginCubit>().state.user,
    );
  }

  void _confirmDelete(StaffEntity staff, String loungeId) async {
    if (!_canAct(staff, loungeId)) return;
    final colors = AppColorTokens.of(context);
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.deleteConfirmation,
      message: '${AppStrings.deleteStaffWarning} (${staff.name})',
      confirmText: AppStrings.delete,
      confirmColor: colors.danger,
    );

    if (!mounted) return;

    if (confirmed == true && _canAct(staff, loungeId)) {
      context.read<StaffCubit>().deleteStaff(
        staff.id,
        loungeId,
        currentUser: context.read<LoginCubit>().state.user,
      );
    }
  }
}
