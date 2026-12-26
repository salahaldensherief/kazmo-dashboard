import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../art_core/app_strings.dart';
import '../../../art_core/theme/app_color_tokens.dart';
import '../../../art_core/theme/app_spacing_tokens.dart';
import '../../../art_core/widgets/app_button.dart';
import '../../../art_core/widgets/app_empty_state_widget.dart';
import '../../../art_core/widgets/kazmo/kazmo_page_header.dart';
import '../domain/entities/join_request_status.dart';
import '../domain/entities/lounge_join_request.dart';
import 'join_request_cubit.dart';
import 'join_request_op_status.dart';
import 'join_request_state.dart';
import 'widgets/join_request_card.dart';
import 'widgets/join_request_review_dialogs.dart';
import 'widgets/join_request_whatsapp_dialog.dart';
import 'widgets/join_requests_shimmer.dart';

class JoinRequestsReviewScreen extends StatefulWidget {
  const JoinRequestsReviewScreen({super.key});

  @override
  State<JoinRequestsReviewScreen> createState() =>
      _JoinRequestsReviewScreenState();
}

class _JoinRequestsReviewScreenState extends State<JoinRequestsReviewScreen> {
  JoinRequestStatus? _filter = JoinRequestStatus.pending;

  @override
  void initState() {
    super.initState();
    context.read<JoinRequestCubit>().loadRequests(status: _filter);
  }

  Future<void> _onApprove(LoungeJoinRequest request) async {
    final cubit = context.read<JoinRequestCubit>();
    final data = await JoinRequestReviewDialogs.showApprove(
      context: context,
      request: request,
    );
    if (data == null || !mounted) return;
    await cubit.approve(
      requestId: request.id,
      defaultPassword: data.password,
      dashboardUrl: data.dashboardUrl,
    );
    if (!mounted || cubit.state.reviewStatus != JoinRequestOpStatus.success) {
      return;
    }
    final msg = JoinRequestWhatsappDialog.buildApproveMessage(
      request: request,
      dashboardUrl: data.dashboardUrl,
      tempPassword: data.password,
    );
    await JoinRequestWhatsappDialog.show(
      context: context,
      request: request,
      message: msg,
    );
  }

  Future<void> _onReject(LoungeJoinRequest request) async {
    final cubit = context.read<JoinRequestCubit>();
    final reason = await JoinRequestReviewDialogs.showReject(
      context: context,
      request: request,
    );
    if (reason == null || !mounted) return;
    await cubit.reject(requestId: request.id, rejectionReason: reason);
    if (!mounted || cubit.state.reviewStatus != JoinRequestOpStatus.success) {
      return;
    }
    final msg = JoinRequestWhatsappDialog.buildRejectMessage(
      request: request,
      reason: reason,
    );
    await JoinRequestWhatsappDialog.show(
      context: context,
      request: request,
      message: msg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isPhone = MediaQuery.sizeOf(context).width < 600;

    return SafeArea(
      child: BlocListener<JoinRequestCubit, JoinRequestState>(
        listenWhen: (prev, curr) => prev.reviewStatus != curr.reviewStatus,
        listener: (context, state) {
          if (state.reviewStatus == JoinRequestOpStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('join_request_saved_ready_whatsapp'.tr())),
            );
          } else if (state.reviewStatus == JoinRequestOpStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  (state.errorKey ?? 'join_request_review_error').tr(),
                ),
              ),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.all(
            isPhone ? AppSpacingTokens.s16 : AppSpacingTokens.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KazmoPageHeader(
                title: 'join_requests_admin_title'.tr(),
                accentColor: colors.accentInk,
                actions: [
                  AppButton(
                    text: AppStrings.refresh,
                    variant: AppButtonVariant.outlined,
                    icon: Icons.refresh_rounded,
                    onPressed: () => context
                        .read<JoinRequestCubit>()
                        .loadRequests(status: _filter, forceRefresh: true),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s16),
              Wrap(
                spacing: AppSpacingTokens.s8,
                runSpacing: AppSpacingTokens.s8,
                children: [
                  _buildFilterChip(null, 'join_request_filter_all'.tr()),
                  _buildFilterChip(
                    JoinRequestStatus.pending,
                    'join_request_status_pending'.tr(),
                  ),
                  _buildFilterChip(
                    JoinRequestStatus.approved,
                    'join_request_status_approved'.tr(),
                  ),
                  _buildFilterChip(
                    JoinRequestStatus.rejected,
                    'join_request_status_rejected'.tr(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s16),
              Expanded(
                child: BlocBuilder<JoinRequestCubit, JoinRequestState>(
                  buildWhen: (prev, curr) =>
                      prev.listStatus != curr.listStatus ||
                      prev.requests != curr.requests,
                  builder: (context, state) {
                    if (state.listStatus == JoinRequestOpStatus.loading) {
                      return const JoinRequestsShimmer();
                    }
                    if (state.listStatus == JoinRequestOpStatus.failure) {
                      return AppEmptyStateWidget(
                        icon: Icons.error_outline,
                        title: (state.errorKey ?? 'join_request_load_error')
                            .tr(),
                        actionText: 'retry'.tr(),
                        onActionTextPressed: () => context
                            .read<JoinRequestCubit>()
                            .loadRequests(status: _filter, forceRefresh: true),
                      );
                    }
                    if (state.requests.isEmpty) {
                      return AppEmptyStateWidget(
                        icon: Icons.inbox_outlined,
                        title: 'join_requests_empty'.tr(),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () => context
                          .read<JoinRequestCubit>()
                          .loadRequests(status: _filter, forceRefresh: true),
                      child: ListView.separated(
                        itemCount: state.requests.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacingTokens.s12),
                        itemBuilder: (context, index) {
                          final req = state.requests[index];
                          return JoinRequestCard(
                            request: req,
                            onApprove: () => _onApprove(req),
                            onReject: () => _onReject(req),
                          );
                        },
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

  Widget _buildFilterChip(JoinRequestStatus? status, String label) {
    final selected = _filter == status;
    final colors = AppColorTokens.of(context);
    return InkWell(
      onTap: () {
        setState(() => _filter = status);
        context.read<JoinRequestCubit>().loadRequests(
          status: status,
          forceRefresh: true,
        );
      },
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.accentBorder : colors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? colors.accentInk : colors.inkSecondary,
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
