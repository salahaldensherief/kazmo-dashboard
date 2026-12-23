import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_stat_tile.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:kazmo_dashboard/core/di/di.dart';
import 'package:kazmo_dashboard/core/utils/app_logger.dart';
import '../../domain/entities/payout_entity.dart';
import '../../domain/repositories/payout_repository.dart';
import '../widgets/all_payouts_history_tab.dart';
import '../widgets/complete_payout_dialog.dart';
import '../widgets/create_payout_dialog.dart';
import '../widgets/payout_details_dialog.dart';
import '../widgets/payout_reason_dialog.dart';
import '../widgets/pending_payouts_tab.dart';
import '../widgets/resolve_payout_review_dialog.dart';
import '../widgets/payment_funds_review_dialog.dart';

class SuperAdminPayoutsPage extends StatefulWidget {
  const SuperAdminPayoutsPage({super.key});

  @override
  State<SuperAdminPayoutsPage> createState() => _SuperAdminPayoutsPageState();
}

class _SuperAdminPayoutsPageState extends State<SuperAdminPayoutsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _pendingOverview = [];
  List<Map<String, dynamic>> _allPayouts = [];
  bool _isLoading = true;
  int _allPayoutsNextPage = 2;
  bool _allPayoutsHasMore = false;
  bool _allPayoutsLoadingMore = false;

  static const int _pageSize = 50;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMorePayouts() async {
    if (_allPayoutsLoadingMore || !_allPayoutsHasMore) return;
    setState(() => _allPayoutsLoadingMore = true);

    final payoutsRes = await sl<PayoutRepository>().getAllPayouts(
      page: _allPayoutsNextPage,
      pageSize: _pageSize,
    );
    if (!mounted) return;

    payoutsRes.fold(
      (failure) {
        AppLogger.error('Failed to load more payouts: ${failure.message}');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
        setState(() {
          _allPayoutsLoadingMore = false;
          _allPayoutsHasMore = false;
        });
      },
      (payouts) {
        setState(() {
          _allPayouts.addAll(payouts.map(_payoutToMap));
          _allPayoutsNextPage += 1;
          _allPayoutsHasMore = payouts.length == _pageSize;
          _allPayoutsLoadingMore = false;
        });
      },
    );
  }

  Map<String, dynamic> _payoutToMap(PayoutEntity p) {
    return {
      'id': p.id,
      'lounge_id': p.loungeId,
      'lounges': {'name': p.loungeName ?? '-'},
      'amount': p.amount,
      'total_amount': p.amount,
      'period_start': p.periodStart,
      'period_end': p.periodEnd,
      'status': p.status,
      'notes': p.notes,
      'created_at': p.createdAt.toIso8601String(),
      'paid_at': p.paidAt?.toIso8601String(),
      'transfer_reference': p.transferReference,
      'transfer_method': p.transferMethod,
      'payment_count': p.paymentCount,
    };
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final repo = sl<PayoutRepository>();
    final overviewRes = await repo.getPendingPayoutsOverview();
    final payoutsRes = await repo.getAllPayouts(page: 1, pageSize: _pageSize);

    if (!mounted) return;

    overviewRes.fold(
      (failure) {
        AppLogger.error(
          'Failed to load pending payouts overview: ${failure.message}',
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
        setState(() => _isLoading = false);
      },
      (overview) {
        payoutsRes.fold(
          (failure) {
            AppLogger.error('Failed to load all payouts: ${failure.message}');
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(failure.message)));
            setState(() => _isLoading = false);
          },
          (payouts) {
            setState(() {
              _pendingOverview = overview
                  .map(
                    (o) => {
                      'lounge_id': o.loungeId,
                      'lounge_name': o.loungeName,
                      'pending_amount': o.pendingAmount,
                      'pending_payments_count': o.pendingPaymentsCount,
                    },
                  )
                  .toList();
              _allPayouts = payouts.map(_payoutToMap).toList();
              _allPayoutsNextPage = 2;
              _allPayoutsHasMore = payouts.length == _pageSize;
              _isLoading = false;
            });
          },
        );
      },
    );
  }

  void _showCreatePayout(String loungeId, String loungeName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CreatePayoutDialog(
        loungeId: loungeId,
        loungeName: loungeName,
        onSuccess: _fetchData,
      ),
    );
  }

  void _showCompletePayout(String payoutId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          CompletePayoutDialog(payoutId: payoutId, onSuccess: _fetchData),
    );
  }

  void _showActionWithReason(String title, String rpcName, String payoutId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PayoutReasonDialog(
        title: title,
        rpcName: rpcName,
        payoutId: payoutId,
        onSuccess: _fetchData,
      ),
    );
  }

  void _showResolveReview(String payoutId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          ResolvePayoutReviewDialog(payoutId: payoutId, onSuccess: _fetchData),
    );
  }

  Future<void> _viewDetails(String payoutId) async {
    final detailsRes = await sl<PayoutRepository>().getPayoutDetails(
      payoutId: payoutId,
    );
    if (!mounted) return;

    detailsRes.fold(
      (failure) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message))),
      (details) => showDialog(
        context: context,
        builder: (_) => PayoutDetailsDialog(details: details),
      ),
    );
  }

  Future<void> _approvePayout(String payoutId) async {
    final messenger = ScaffoldMessenger.of(context);
    final res = await sl<PayoutRepository>().approvePayout(payoutId: payoutId);
    res.fold(
      (failure) =>
          messenger.showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => _fetchData(),
    );
  }

  Future<void> _processPayout(String payoutId) async {
    final messenger = ScaffoldMessenger.of(context);
    final res = await sl<PayoutRepository>().startPayoutProcessing(
      payoutId: payoutId,
    );
    res.fold(
      (failure) =>
          messenger.showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => _fetchData(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final formatter = NumberFormat('#,##0');
    final pendingCount = _pendingOverview.length;
    final pendingTotal = _pendingOverview.fold<double>(
      0,
      (sum, row) =>
          sum +
          ((row['total_amount'] ?? row['amount'] ?? 0) as num).toDouble(),
    );
    final paidTotal = _allPayouts
        .where((p) => p['status'] == 'paid')
        .fold<double>(
          0,
          (sum, row) => sum + ((row['amount'] ?? 0) as num).toDouble(),
        );

    return DashboardLayout(
      title: AppStrings.loungePayouts,
      activeRoute: 'Payouts',
      isScrollable: false,
      child: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KazmoPageHeader(
                  title: AppStrings.loungePayouts,
                  accentColor: colors.success,
                  actions: [
                    AppButton(
                      text: AppStrings.refresh,
                      icon: Icons.refresh_rounded,
                      variant: AppButtonVariant.outlined,
                      onPressed: _fetchData,
                    ),
                    AppButton(
                      text: AppStrings.paymentFundsReview,
                      icon: Icons.fact_check_outlined,
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) =>
                            PaymentFundsReviewDialog(onChanged: _fetchData),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                KazmoStatStrip(
                  tiles: [
                    KazmoStatTile(
                      label: 'payouts_kpi_pending_count'.tr(),
                      value: '$pendingCount',
                      icon: Icons.pending_actions_outlined,
                      accentColor: colors.warning,
                    ),
                    KazmoStatTile(
                      label: 'payouts_kpi_pending_amount'.tr(),
                      value: formatter.format(pendingTotal.round()),
                      unit: AppStrings.egp,
                      icon: Icons.account_balance_wallet_outlined,
                      accentColor: colors.accentInk,
                    ),
                    KazmoStatTile(
                      label: 'payouts_kpi_loaded_records'.tr(),
                      value: '${_allPayouts.length}',
                      icon: Icons.receipt_long_outlined,
                      accentColor: colors.cyan,
                    ),
                    KazmoStatTile(
                      label: 'payouts_kpi_paid_total'.tr(),
                      value: formatter.format(paidTotal.round()),
                      unit: AppStrings.egp,
                      icon: Icons.check_circle_outline_rounded,
                      accentColor: colors.success,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TabBar(
                  controller: _tabController,
                  labelColor: colors.accentInk,
                  unselectedLabelColor: colors.ink2,
                  tabs: [
                    Tab(text: AppStrings.pendingOverview),
                    Tab(text: AppStrings.allPayoutsHistory),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
        body: _isLoading
            ? const SingleChildScrollView(child: TableShimmer(columns: 5))
            : TabBarView(
                controller: _tabController,
                children: [
                  PendingPayoutsTab(
                    pendingOverview: _pendingOverview,
                    onCreatePayout: _showCreatePayout,
                  ),
                  AllPayoutsHistoryTab(
                    payouts: _allPayouts,
                    hasMore: _allPayoutsHasMore,
                    isLoadingMore: _allPayoutsLoadingMore,
                    onLoadMore: _loadMorePayouts,
                    onApprove: _approvePayout,
                    onCancel: (id) => _showActionWithReason(
                      AppStrings.cancelPayout,
                      'cancel_payout',
                      id,
                    ),
                    onProcess: _processPayout,
                    onPay: _showCompletePayout,
                    onFail: (id) => _showActionWithReason(
                      AppStrings.markFailed,
                      'fail_payout',
                      id,
                    ),
                    onResolve: _showResolveReview,
                    onViewDetails: _viewDetails,
                  ),
                ],
              ),
      ),
    );
  }
}
