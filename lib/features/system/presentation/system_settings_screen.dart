import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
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
        if (state.errorMessage != null &&
            (state.errorMessage?.isNotEmpty ?? false)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text((state.errorMessage ?? '')),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
          context.read<SystemSettingsCubit>().clearMessages();
        } else if (state.successMessage != null &&
            (state.successMessage?.isNotEmpty ?? false)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text((state.successMessage ?? '')),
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
                SizedBox(height: AppSpacingTokens.s24.h),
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
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final maintenance = MaintenanceModeCard(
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
                                                expectedEndTime:
                                                    expectedEndTime,
                                              );
                                        },
                                  );
                                  final versions = AppVersionsCard(
                                    appStatus: state.appStatus,
                                    isLoading: isActionLoading,
                                    onSave: (updated) {
                                      context
                                          .read<SystemSettingsCubit>()
                                          .updateAppVersions(updated);
                                    },
                                  );
                                  if (constraints.maxWidth < 1040) {
                                    return Column(
                                      children: [
                                        maintenance,
                                        const SizedBox(height: 18),
                                        versions,
                                      ],
                                    );
                                  }
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(child: maintenance),
                                      const SizedBox(width: 18),
                                      Expanded(child: versions),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 18),
                              CreateAnnouncementCard(
                                lounges: state.lounges,
                                isLoading: isActionLoading,
                                onSubmit: (announcement) {
                                  context
                                      .read<SystemSettingsCubit>()
                                      .createAnnouncement(announcement);
                                },
                              ),
                              SizedBox(height: AppSpacingTokens.s24.h),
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
    return KazmoPageHeader(
      title: AppStrings.systemSettingsAndAnnouncements,
      subtitle: AppStrings.systemSettingsDesc,
      actions: [
        AppButton(
          text: AppStrings.refreshData,
          icon: Icons.refresh_rounded,
          variant: AppButtonVariant.outlined,
          onPressed: () => context.read<SystemSettingsCubit>().loadData(),
        ),
      ],
    );
  }

  Widget _buildShimmerLoading() {
    return ListView.separated(
      itemCount: 4,
      separatorBuilder: (_, index) => SizedBox(height: AppSpacingTokens.s24.h),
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
          Icon(
            Icons.error_outline,
            color: AppColorTokens.of(context).danger,
            size: 48.r,
          ),
          SizedBox(height: AppSpacingTokens.s16.h),
          Text(
            message ?? AppStrings.error,
            style: TextStyle(
              color: AppColorTokens.of(context).ink,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: AppSpacingTokens.s16.h),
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
