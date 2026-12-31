import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';

import '../cubit/moderation_cubit.dart';
import '../cubit/moderation_state.dart';
import 'moderation_reason_label.dart';

class SuperAdminBanQueueSection extends StatefulWidget {
  const SuperAdminBanQueueSection({super.key});

  @override
  State<SuperAdminBanQueueSection> createState() =>
      _SuperAdminBanQueueSectionState();
}

class _SuperAdminBanQueueSectionState extends State<SuperAdminBanQueueSection> {
  @override
  void initState() {
    super.initState();
    context.read<ModerationCubit>().loadPendingBanRequests();
  }

  void _showNotesDialog(
    BuildContext context,
    String title,
    Function(String notes) onSubmit,
  ) {
    var notes = '';
    showDialog(
      context: context,
      builder: (_) => AppDialog(
        title: title,
        width: 440.w,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(width: AppSpacingTokens.s12.w),
          AppButton(
            text: AppStrings.confirmDecision,
            variant: AppButtonVariant.danger,
            onPressed: () {
              Navigator.pop(context);
              onSubmit(notes.trim());
            },
          ),
        ],
        child: AppTextField(
          onChanged: (value) => notes = value,
          maxLines: 3,
          hintText: AppStrings.adminNotesHint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColorTokens.of(context).border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.security_rounded,
                    color: AppColorTokens.of(context).danger,
                  ),
                  SizedBox(width: 10.w),
                  AppText.subHeading(
                    AppStrings.pendingBanQueueTitle,
                    fontSize: 16.sp,
                  ),
                ],
              ),
              IconButton(
                icon: Icon(
                  Icons.refresh,
                  color: AppColorTokens.of(context).accentInk,
                ),
                onPressed: () =>
                    context.read<ModerationCubit>().loadPendingBanRequests(),
              ),
            ],
          ),
          SizedBox(height: AppSpacingTokens.s16.h),
          BlocConsumer<ModerationCubit, ModerationState>(
            listenWhen: (previous, current) =>
                previous.successMessage != current.successMessage ||
                previous.errorMessage != current.errorMessage,
            buildWhen: (previous, current) =>
                previous.status != current.status ||
                previous.pendingRequests != current.pendingRequests ||
                previous.isSubmitting != current.isSubmitting,
            listener: (context, state) {
              if (state.successMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text((state.successMessage ?? '').tr()),
                    backgroundColor: AppColorTokens.of(context).success,
                  ),
                );
              } else if (state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text((state.errorMessage ?? '').tr()),
                    backgroundColor: AppColorTokens.of(context).danger,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state.status == ModerationStatus.loading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (state.status == ModerationStatus.error) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        (state.errorMessage ?? 'moderation_request_failed')
                            .tr(),
                      ),
                      const SizedBox(height: AppSpacingTokens.s12),
                      AppButton(
                        text: 'retry'.tr(),
                        variant: AppButtonVariant.text,
                        icon: Icons.refresh,
                        onPressed: () => context
                            .read<ModerationCubit>()
                            .loadPendingBanRequests(),
                      ),
                    ],
                  ),
                );
              }
              final requests = state.pendingRequests;
              if (requests.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(30.r),
                    child: Text(
                      AppStrings.noPendingBanRequests,
                      style: TextStyle(
                        color: AppColorTokens.of(context).ink2,
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: requests.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: AppSpacingTokens.s12.h),
                itemBuilder: (context, index) {
                  final req = requests[index];
                  return Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: AppColorTokens.of(context).surfaceSubtle,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColorTokens.of(context).border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppStrings.customerLabel(
                                req.userName ?? req.userId,
                              ),
                              style: TextStyle(
                                color: AppColorTokens.of(context).ink,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColorTokens.of(
                                  context,
                                ).warning.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                'moderation_lounge_label'.tr(
                                  args: [
                                    (req.loungeName ?? req.loungeId).toString(),
                                  ],
                                ),
                                style: TextStyle(
                                  color: AppColorTokens.of(context).warning,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          '${AppStrings.reportReason}: ${moderationReasonLabel(req.reason)}',
                          style: TextStyle(
                            color: AppColorTokens.of(context).ink,
                            fontSize: 13.sp,
                          ),
                        ),
                        if (req.evidenceNotes != null &&
                            (req.evidenceNotes?.isNotEmpty ?? false)) ...[
                          SizedBox(height: AppSpacingTokens.s4.h),
                          Text(
                            '${AppStrings.reportEvidence}: ${req.evidenceNotes}',
                            style: TextStyle(
                              color: AppColorTokens.of(context).ink2,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                        SizedBox(height: AppSpacingTokens.s12.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AppButton(
                              text: AppStrings.banFromThisLoungeOnly,
                              variant: AppButtonVariant.outlined,
                              backgroundColor: AppColorTokens.of(
                                context,
                              ).warning.withValues(alpha: 0.1),
                              onPressed: () {
                                _showNotesDialog(
                                  context,
                                  AppStrings.banFromThisLoungeOnly,
                                  (notes) {
                                    context
                                        .read<ModerationCubit>()
                                        .approveLoungeBan(
                                          req.id,
                                          adminNotes: notes,
                                        );
                                  },
                                );
                              },
                            ),
                            SizedBox(width: AppSpacingTokens.s8.w),
                            AppButton(
                              text: AppStrings.globalBanApp,
                              backgroundColor: AppColorTokens.of(
                                context,
                              ).danger,
                              onPressed: () {
                                _showNotesDialog(
                                  context,
                                  AppStrings.globalBanApp,
                                  (notes) {
                                    context
                                        .read<ModerationCubit>()
                                        .approveGlobalBan(
                                          req.id,
                                          adminNotes: notes,
                                        );
                                  },
                                );
                              },
                            ),
                            SizedBox(width: AppSpacingTokens.s8.w),
                            AppButton(
                              text: AppStrings.rejectRequest,
                              variant: AppButtonVariant.danger,
                              onPressed: () {
                                _showNotesDialog(
                                  context,
                                  AppStrings.rejectRequest,
                                  (notes) {
                                    context.read<ModerationCubit>().rejectBan(
                                      req.id,
                                      adminNotes: notes,
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
