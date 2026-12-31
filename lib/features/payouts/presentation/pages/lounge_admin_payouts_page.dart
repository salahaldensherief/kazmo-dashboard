import 'package:kazmo_dashboard/art_core/widgets/app_adaptive_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import '../widgets/payout_status_badge.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import '../../domain/entities/payout_entity.dart';
import '../cubit/payout_cubit.dart';
import '../cubit/payout_state.dart';

class LoungeAdminPayoutsPage extends StatefulWidget {
  const LoungeAdminPayoutsPage({super.key});

  @override
  State<LoungeAdminPayoutsPage> createState() => _LoungeAdminPayoutsPageState();
}

class _LoungeAdminPayoutsPageState extends State<LoungeAdminPayoutsPage> {
  @override
  void initState() {
    super.initState();
    _fetchPayouts();
  }

  void _fetchPayouts() {
    final loungeId = context.read<LoginCubit>().state.user?.loungeId;
    if (loungeId != null) {
      context.read<PayoutCubit>().loadLoungePayouts(loungeId);
    }
  }

  Widget _buildMobilePayoutCard(PayoutEntity p) {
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
              Text(
                '${p.amount.toStringAsFixed(2)} ${AppStrings.egp}',
                style: TextStyle(
                  color: AppColorTokens.of(context).success,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              PayoutStatusBadge(status: p.status),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${p.periodStart} ${AppStrings.to} ${p.periodEnd}',
                style: TextStyle(
                  color: AppColorTokens.of(context).ink2,
                  fontSize: 12.sp,
                ),
              ),
              Text(
                DateFormat('yyyy-MM-dd').format(p.createdAt),
                style: TextStyle(
                  color: AppColorTokens.of(context).inkMuted,
                  fontSize: 11.sp,
                ),
              ),
            ],
          ),
          if (p.transferMethod != null || p.transferReference != null) ...[
            SizedBox(height: 8.h),
            Text(
              '${p.transferMethod ?? ''} ${p.transferReference != null ? '(#${p.transferReference})' : ''}'
                  .trim(),
              style: TextStyle(
                color: AppColorTokens.of(context).ink2,
                fontSize: 11.sp,
              ),
            ),
          ],
          if (p.notes != null && (p.notes?.isNotEmpty ?? false)) ...[
            SizedBox(height: 6.h),
            Text(
              p.notes ?? '',
              style: TextStyle(
                color: AppColorTokens.of(context).inkMuted,
                fontSize: 11.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PayoutCubit, PayoutState>(
      listenWhen: (a, b) =>
          a.status != b.status || a.errorMessage != b.errorMessage,
      buildWhen: (a, b) =>
          a.status != b.status ||
          a.errorMessage != b.errorMessage ||
          a.loungePayouts != b.loungePayouts ||
          a.loungePayoutsHasMore != b.loungePayoutsHasMore ||
          a.loungePayoutsLoadingMore != b.loungePayoutsLoadingMore,
      listener: (context, state) {
        if (state.status == PayoutCubitStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? ''),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
        }
      },
      builder: (context, state) {
        final payouts = state.loungePayouts;
        final hasNeedsReview = payouts.any((p) => p.status == 'needs_review');
        final isLoading =
            state.status == PayoutCubitStatus.loading && payouts.isEmpty;
        final loungeId = context.read<LoginCubit>().state.user?.loungeId;

        return DashboardLayout(
          title: AppStrings.myPayoutsHistory,
          activeRoute: 'Payouts',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAdaptivePageHeader(title: AppStrings.myPayoutsHistory),
              if (hasNeedsReview) ...[
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColorTokens.of(
                      context,
                    ).warning.withValues(alpha: 0.1),
                    border: Border.all(
                      color: AppColorTokens.of(context).warning,
                    ),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning,
                        color: AppColorTokens.of(context).warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.payoutReconciliationWarning,
                          style: TextStyle(
                            color: AppColorTokens.of(context).warning,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 24.h),
              if (isLoading)
                const TableShimmer(columns: 5)
              else if (state.status == PayoutCubitStatus.failure &&
                  payouts.isEmpty)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 48.r,
                        color: AppColorTokens.of(context).danger,
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        state.errorMessage ?? AppStrings.actionFailed,
                        style: TextStyle(
                          color: AppColorTokens.of(context).ink2,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      AppButton(
                        text: AppStrings.retry,
                        icon: Icons.refresh_rounded,
                        onPressed: _fetchPayouts,
                      ),
                    ],
                  ),
                )
              else if (payouts.isEmpty)
                AppEmptyStateWidget(
                  title: AppStrings.noPayoutHistoryFound,
                  icon: Icons.account_balance_wallet_outlined,
                )
              else
                Column(
                  children: [
                    DataTableWidget(
                      mobileCardBuilder: (ctx, index) {
                        return _buildMobilePayoutCard(payouts[index]);
                      },
                      columns: [
                        AppStrings.period,
                        AppStrings.totalAmount,
                        AppStrings.paymentsCount,
                        AppStrings.status,
                        AppStrings.transferMethod,
                        AppStrings.transferReference,
                        AppStrings.date,
                        AppStrings.paidAt,
                        AppStrings.notes,
                      ],
                      rows: payouts
                          .map(
                            (p) => DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    '${p.periodStart} ${AppStrings.to} ${p.periodEnd}',
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).ink2,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    '${p.amount.toStringAsFixed(2)} ${AppStrings.egp}',
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).success,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    (p.paymentCount ?? '-').toString(),
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).ink2,
                                    ),
                                  ),
                                ),
                                DataCell(PayoutStatusBadge(status: p.status)),
                                DataCell(
                                  Text(
                                    p.transferMethod ?? '-',
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).ink2,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    p.transferReference ?? '-',
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).ink2,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(p.createdAt),
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).ink2,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    switch (p.paidAt) {
                                      final paidAt? => DateFormat(
                                        'yyyy-MM-dd hh:mm a',
                                      ).format(paidAt),
                                      null => '-',
                                    },
                                    style: TextStyle(
                                      color: AppColorTokens.of(context).ink2,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    p.notes ?? '-',
                                    style: TextStyle(
                                      color: AppColorTokens.of(
                                        context,
                                      ).inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                    if (state.loungePayoutsHasMore) ...[
                      SizedBox(height: 12.h),
                      AppButton(
                        text: AppStrings.loadMore,
                        variant: AppButtonVariant.outlined,
                        isLoading: state.loungePayoutsLoadingMore,
                        onPressed:
                            state.loungePayoutsLoadingMore || loungeId == null
                            ? null
                            : () => context
                                  .read<PayoutCubit>()
                                  .loadMoreLoungePayouts(loungeId),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
