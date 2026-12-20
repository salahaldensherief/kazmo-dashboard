import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_dialog.dart';
import 'package:play_spot_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:play_spot_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:play_spot_dashboard/art_core/widgets/status_badge.dart';
import '../../domain/entities/lounge.dart';
import '../cubit/lounge_cubit.dart';
import '../cubit/lounge_state.dart';
import 'edit_lounge_dialog.dart';

class LoungesDataTable extends StatelessWidget {
  const LoungesDataTable({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoungeCubit, LoungeState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == LoungeStatus.failure,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? ''),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
        }
      },
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.lounges != current.lounges,
      builder: (context, state) {
        context.locale;
        if (state.status == LoungeStatus.loading && state.lounges.isEmpty) {
          return const TableShimmer(columns: 6);
        }

        final lounges = state.lounges;

        if (lounges.isEmpty) {
          return Center(
            child: Column(
              children: [
                SizedBox(height: 100.h),
                Icon(
                  Icons.business_outlined,
                  size: 64.r,
                  color: AppColorTokens.of(context).inkMuted,
                ),
                SizedBox(height: 16.h),
                Text(
                  AppStrings.noLoungesFound,
                  style: TextStyle(color: AppColorTokens.of(context).ink2),
                ),
              ],
            ),
          );
        }

        return DataTableWidget(
          columns: [
            AppStrings.loungeName,
            AppStrings.loungeOwnerAdmin,
            AppStrings.location,
            AppStrings.roomPricePerHour,
            AppStrings.status,
            AppStrings.actions,
          ],
          mobileCardBuilder: (context, index) =>
              _buildLoungeCard(context, lounges[index]),
          rows: lounges
              .map(
                (lounge) => DataRow(
                  cells: [
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            lounge.name,
                            style: TextStyle(
                              color: AppColorTokens.of(context).ink,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${lounge.availableRooms ?? 0} ${AppStrings.rooms}',
                            style: TextStyle(
                              color: AppColorTokens.of(context).ink2,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            lounge.ownerName ?? AppStrings.notAssigned,
                            style: TextStyle(
                              color: AppColorTokens.of(context).ink,
                            ),
                          ),
                          Text(
                            lounge.ownerEmail ?? '-',
                            style: TextStyle(
                              color: AppColorTokens.of(context).ink2,
                              fontSize: 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        lounge.city ?? lounge.location ?? 'N/A',
                        style: TextStyle(color: AppColorTokens.of(context).ink2),
                      ),
                    ),
                    DataCell(
                      Text(
                        AppStrings.pricedPerRoom,
                        style: TextStyle(color: AppColorTokens.of(context).ink),
                      ),
                    ),
                    DataCell(
                      lounge.status == 'pending'
                          ? StatusBadge.warning(AppStrings.pending)
                          : lounge.isOpen
                          ? StatusBadge.success(AppStrings.active)
                          : StatusBadge.danger(AppStrings.inactive),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.edit_outlined,
                              color: AppColorTokens.of(context).ink2,
                              size: 20.r,
                            ),
                            onPressed: () => _showEditDialog(context, lounge),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: AppColorTokens.of(context).danger,
                              size: 20.r,
                            ),
                            onPressed: () =>
                                _confirmDelete(context, lounge.id, lounge.name),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildLoungeCard(BuildContext context, Lounge lounge) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColorTokens.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lounge.name,
                      style: TextStyle(
                        color: AppColorTokens.of(context).ink,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${lounge.availableRooms ?? 0} ${AppStrings.rooms}',
                      style: TextStyle(
                        color: AppColorTokens.of(context).ink2,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              lounge.status == 'pending'
                  ? StatusBadge.warning(AppStrings.pending)
                  : lounge.isOpen
                  ? StatusBadge.success(AppStrings.active)
                  : StatusBadge.danger(AppStrings.inactive),
            ],
          ),
          Divider(height: 24, color: AppColorTokens.of(context).border),
          _buildInfoRow(context, 
            Icons.person_outline,
            AppStrings.loungeOwnerAdmin,
            lounge.ownerName ?? AppStrings.notAssigned,
          ),
          SizedBox(height: 8.h),
          _buildInfoRow(context, 
            Icons.location_on_outlined,
            AppStrings.location,
            lounge.city ?? lounge.location ?? 'N/A',
          ),
          SizedBox(height: 8.h),
          _buildInfoRow(context, Icons.payments_outlined, AppStrings.pricedPerRoom, '—'),
          Divider(height: 24, color: AppColorTokens.of(context).border),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  Icons.edit_outlined,
                  color: AppColorTokens.of(context).accentInk,
                  size: 22.r,
                ),
                onPressed: () => _showEditDialog(context, lounge),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: AppColorTokens.of(context).danger,
                  size: 22.r,
                ),
                onPressed: () =>
                    _confirmDelete(context, lounge.id, lounge.name),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16.r, color: AppColorTokens.of(context).ink2),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(
            '$label:',
            style: TextStyle(color: AppColorTokens.of(context).ink2, fontSize: 12.sp),
          ),
        ),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              color: AppColorTokens.of(context).ink,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  void _showEditDialog(BuildContext context, Lounge lounge) {
    final cubit = context.read<LoungeCubit>();
    showDialog(
      context: context,
      builder: (diagContext) => BlocConsumer<LoungeCubit, LoungeState>(
        bloc: cubit,
        listener: (context, state) {
          if (state.status == LoungeStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Error'),
                backgroundColor: AppColorTokens.of(context).danger,
              ),
            );
          }
        },
        builder: (context, state) {
          context.locale;
          return EditLoungeDialog(
            lounge: lounge,
            isLoading: state.status == LoungeStatus.loading,
            onSave: (updatedLounge) async {
              await cubit.updateLounge(updatedLounge);
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    String loungeId,
    String name,
  ) async {
    final cubit = context.read<LoungeCubit>();
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.deleteLounge,
      message: '${AppStrings.deleteLoungeWarning} ($name)',
      confirmText: AppStrings.delete,
      confirmColor: AppColorTokens.of(context).danger,
    );

    if (confirmed == true) {
      cubit.deleteLounge(loungeId);
    }
  }
}
