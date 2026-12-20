import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/shimmer_loading.dart';
import 'system_settings_cubit.dart';
import 'system_settings_state.dart';
import 'widgets/maintenance_mode_card.dart';
import 'widgets/app_versions_card.dart';
import 'widgets/create_announcement_card.dart';
import 'widgets/announcements_table.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SystemSettingsCubit>().loadData();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return BlocConsumer<SystemSettingsCubit, SystemSettingsState>(
      listenWhen: (prev, curr) =>
          curr.actionStatus != prev.actionStatus ||
          curr.errorMessage != null ||
          curr.successMessage != null,
      listener: (context, state) {
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
          context.read<SystemSettingsCubit>().clearMessages();
        } else if (state.successMessage != null &&
            state.successMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColorTokens.of(context).success,
            ),
          );
          context.read<SystemSettingsCubit>().clearMessages();
        }
      },
      builder: (context, state) {
        final isLoading = state.status == SystemSettingsStatus.loading;
        final isActionLoading =
            state.actionStatus == SystemSettingsStatus.loading;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                SizedBox(height: 24.h),
                Expanded(
                  child: isLoading && state.appStatus.id == null
                      ? _buildShimmerLoading()
                      : state.status == SystemSettingsStatus.failure &&
                            state.appStatus.id == null
                      ? _buildErrorState(context, state.errorMessage)
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              MaintenanceModeCard(
                                appStatus: state.appStatus,
                                isLoading: isActionLoading,
                                onSave:
                                    ({
                                      required isMaintenanceMode,
                                      required maintenanceMessageAr,
                                      required maintenanceMessageEn,
                                      expectedEndTime,
                                    }) {
                                      context
                                          .read<SystemSettingsCubit>()
                                          .updateMaintenanceMode(
                                            isMaintenanceMode:
                                                isMaintenanceMode,
                                            maintenanceMessageAr:
                                                maintenanceMessageAr,
                                            maintenanceMessageEn:
                                                maintenanceMessageEn,
                                            expectedEndTime: expectedEndTime,
                                          );
                                    },
                              ),
                              SizedBox(height: 24.h),
                              AppVersionsCard(
                                appStatus: state.appStatus,
                                isLoading: isActionLoading,
                                onSave: (updated) {
                                  context
                                      .read<SystemSettingsCubit>()
                                      .updateAppVersions(updated);
                                },
                              ),
                              SizedBox(height: 24.h),
                              CreateAnnouncementCard(
                                lounges: state.lounges,
                                isLoading: isActionLoading,
                                onSubmit: (announcement) {
                                  context
                                      .read<SystemSettingsCubit>()
                                      .createAnnouncement(announcement);
                                },
                              ),
                              SizedBox(height: 24.h),
                              AnnouncementsTable(
                                announcements: state.announcements,
                                onDeactivate: (id) {
                                  context
                                      .read<SystemSettingsCubit>()
                                      .deactivateAnnouncement(id);
                                },
                              ),
                              SizedBox(height: 40.h),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacingTokens.s16,
      runSpacing: AppSpacingTokens.s12,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.systemSettingsAndAnnouncements,
                style: AppTypographyTokens.heading(
                  color: tokens.ink,
                  isArabic: isArabic,
                ).copyWith(fontSize: 22),
              ),
              const SizedBox(height: AppSpacingTokens.s4),
              Text(
                AppStrings.systemSettingsDesc,
                style: AppTypographyTokens.body(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
        AppButton(
          text: AppStrings.refreshData,
          icon: Icons.refresh,
          variant: AppButtonVariant.outlined,
          onPressed: () => context.read<SystemSettingsCubit>().loadData(),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.separated(
      itemCount: 4,
      separatorBuilder: (_, index) => SizedBox(height: 24.h),
      itemBuilder: (_, index) => ShimmerLoading.rounded(
        width: double.infinity,
        height: 180.h,
        borderRadius: 16,
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String? message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: AppColorTokens.of(context).danger, size: 48.r),
          SizedBox(height: 16.h),
          Text(
            message ?? AppStrings.error,
            style: TextStyle(color: AppColorTokens.of(context).ink, fontSize: 16.sp),
          ),
          SizedBox(height: 16.h),
          AppButton(
            text: AppStrings.retry,
            icon: Icons.refresh,
            onPressed: () => context.read<SystemSettingsCubit>().loadData(),
          ),
        ],
      ),
    );
  }
}
