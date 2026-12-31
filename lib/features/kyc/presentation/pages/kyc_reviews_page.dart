import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_stat_tile.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import '../../domain/entities/kyc_request.dart';
import '../cubit/kyc_cubit.dart';
import '../cubit/kyc_state.dart';
import '../widgets/kyc_inspection_dialog.dart';

class KycReviewsPage extends StatefulWidget {
  const KycReviewsPage({super.key});

  @override
  State<KycReviewsPage> createState() => _KycReviewsPageState();
}

class _KycReviewsPageState extends State<KycReviewsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KycCubit>().loadPendingReviews();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final kycCubit = context.read<KycCubit>();

    return DashboardLayout(
      title: AppStrings.kycReviews,
      activeRoute: 'KYC',
      isScrollable: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KazmoPageHeader(
            title: AppStrings.kycReviews,
            subtitle: AppStrings.kycHeaderDesc,
            accentColor: AppColorTokens.of(context).warning,
            actions: [
              AppButton(
                text: AppStrings.refresh,
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: () => kycCubit.loadPendingReviews(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BlocBuilder<KycCubit, KycState>(
            bloc: kycCubit,
            buildWhen: (prev, curr) => prev.requests != curr.requests,
            builder: (context, state) {
              final colors = AppColorTokens.of(context);
              final uniqueLounges = state.requests
                  .map((r) => r.loungeName)
                  .toSet()
                  .length;
              return KazmoStatStrip(
                tiles: [
                  KazmoStatTile(
                    label: 'kyc_kpi_pending'.tr(),
                    value: '${state.requests.length}',
                    icon: Icons.verified_user_outlined,
                    accentColor: colors.warning,
                  ),
                  KazmoStatTile(
                    label: 'kyc_kpi_lounges'.tr(),
                    value: '$uniqueLounges',
                    icon: Icons.storefront_outlined,
                    accentColor: colors.accentInk,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          BlocBuilder<KycCubit, KycState>(
            bloc: kycCubit,
            buildWhen: (prev, curr) =>
                prev.status != curr.status ||
                prev.requests != curr.requests ||
                prev.errorMessage != curr.errorMessage,
            builder: (context, state) {
              if (state.status == KycStatus.loading) {
                return const TableShimmer(rows: 4, columns: 5);
              }
              if (state.status == KycStatus.failure) {
                final colors = AppColorTokens.of(context);
                return Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 420),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadiusTokens.card),
                      border: Border.all(
                        color: colors.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: colors.danger,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        AppText.body(
                          state.errorMessage ?? AppStrings.error,
                          color: colors.ink,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          text: AppStrings.retry,
                          icon: Icons.refresh_rounded,
                          variant: AppButtonVariant.outlined,
                          onPressed: () => kycCubit.loadPendingReviews(),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (state.requests.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: _buildEmptyState(),
                );
              }
              return _KycDataTable(requests: state.requests, cubit: kycCubit);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final colors = AppColorTokens.of(context);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadiusTokens.card),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.successSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.verified_user_outlined,
                color: colors.success,
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              AppStrings.noKycPending,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KycDataTable extends StatelessWidget {
  final List<KycRequest> requests;
  final KycCubit cubit;
  const _KycDataTable({required this.requests, required this.cubit});

  @override
  Widget build(BuildContext context) {
    return DataTableWidget(
      columns: [
        AppStrings.ownerName,
        AppStrings.loungeName,
        AppStrings.idCard,
        AppStrings.businessDoc,
        AppStrings.actions,
      ],
      mobileCardBuilder: (context, index) {
        final req = requests[index];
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
                    child: Text(
                      req.ownerName,
                      style: TextStyle(
                        color: AppColorTokens.of(context).ink,
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    req.loungeName,
                    style: TextStyle(
                      color: AppColorTokens.of(context).accentInk,
                      fontWeight: FontWeight.w500,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                req.ownerEmail,
                style: TextStyle(
                  color: AppColorTokens.of(context).ink2,
                  fontSize: 12.sp,
                ),
              ),
              if (req.ownerPhone.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  req.ownerPhone,
                  style: TextStyle(
                    color: AppColorTokens.of(context).accentInk,
                    fontSize: 12.sp,
                  ),
                ),
              ],
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: AppStrings.viewDocument,
                      icon: Icons.visibility_outlined,
                      variant: AppButtonVariant.outlined,
                      height: 36.h,
                      fontSize: 12.sp,
                      onPressed: () => _showInspection(context, req, cubit),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: AppButton(
                      text: AppStrings.kycInspection,
                      icon: Icons.fact_check_outlined,
                      variant: AppButtonVariant.primary,
                      height: 36.h,
                      fontSize: 12.sp,
                      onPressed: () => _showInspection(context, req, cubit),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      rows: requests
          .map(
            (req) => DataRow(
              cells: [
                DataCell(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText.body(
                        req.ownerName,
                        color: AppColorTokens.of(context).ink,
                        fontWeight: FontWeight.bold,
                      ),
                      AppText.body(
                        req.ownerEmail,
                        color: AppColorTokens.of(context).ink2,
                        fontSize: 11.sp,
                      ),
                      if (req.ownerPhone.isNotEmpty)
                        AppText.body(
                          req.ownerPhone,
                          color: AppColorTokens.of(context).accentInk,
                          fontSize: 11.sp,
                        ),
                    ],
                  ),
                ),
                DataCell(AppText.body(req.loungeName)),
                DataCell(
                  AppButton(
                    text: AppStrings.viewDocument,
                    icon: Icons.visibility_outlined,
                    variant: AppButtonVariant.text,
                    onPressed: () => _showInspection(context, req, cubit),
                  ),
                ),
                DataCell(
                  req.businessDocumentUrl != null
                      ? AppButton(
                          text: AppStrings.viewDocument,
                          icon: Icons.visibility_outlined,
                          variant: AppButtonVariant.text,
                          onPressed: () => _showInspection(context, req, cubit),
                        )
                      : const Text('-'),
                ),
                DataCell(
                  AppButton(
                    text: AppStrings.kycInspection,
                    onPressed: () => _showInspection(context, req, cubit),
                    variant: AppButtonVariant.primary,
                    width: 160.w,
                    height: 36.h,
                    icon: Icons.fact_check_outlined,
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }

  void _showInspection(
    BuildContext context,
    KycRequest request,
    KycCubit cubit,
  ) {
    showDialog(
      context: context,
      builder: (context) => KycInspectionDialog(request: request, cubit: cubit),
    );
  }
}
