import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_colors.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text.dart';
import 'package:play_spot_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:play_spot_dashboard/core/utils/app_logger.dart';
import 'package:play_spot_dashboard/features/analytics/presentation/dashboard_cubit.dart';
import 'package:play_spot_dashboard/features/requests/domain/entities/client_request_entity.dart';
import 'package:play_spot_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:play_spot_dashboard/features/requests/presentation/widgets/canteen_items_details_box.dart';
import 'package:play_spot_dashboard/features/requests/presentation/widgets/extension_details_row.dart';
import 'package:play_spot_dashboard/features/requests/presentation/widgets/request_card_actions.dart';
import 'package:play_spot_dashboard/features/requests/presentation/widgets/request_customer_tile.dart';

class RequestCard extends StatelessWidget {
  final ClientRequestEntity request;

  const RequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final requestsCubit = context.read<ClientRequestsCubit>();
    final dashboardCubit = context.read<DashboardCubit>();

    final isCallStaff = request.type == ClientRequestType.callStaff;
    final isExtension = request.type == ClientRequestType.extendSession;
    final isCanteen = request.isCanteenOrder;
    final timeFormatted = DateFormat('hh:mm a').format(request.createdAt);

    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final KazmoTone tagTone;
    final Color themeColor;
    final String typeTagAr;

    if (isCallStaff) {
      tagTone = KazmoTone.warning;
      themeColor = tokens.warning;
      typeTagAr = AppStrings.callStaff;
    } else if (isExtension) {
      tagTone = KazmoTone.accent;
      themeColor = tokens.accentInk;
      typeTagAr = AppStrings.clientRequestedExtension;
    } else if (isCanteen) {
      tagTone = KazmoTone.success;
      themeColor = tokens.success;
      typeTagAr = AppStrings.canteenOrder;
    } else {
      tagTone = KazmoTone.accent;
      themeColor = tokens.accentInk;
      typeTagAr = AppStrings.serviceCall;
    }

    String descriptionText = request.bodyAr;
    if (descriptionText.isEmpty || descriptionText == 'طلب من العميل') {
      if (isCallStaff) {
        descriptionText = AppStrings.callStaff;
      } else if (isCanteen) {
        descriptionText = AppStrings.clientRequestedExtras;
      } else if (isExtension) {
        descriptionText = AppStrings.clientRequestedExtension;
      }
    }

    final roomDisplayName = request.roomName ?? AppStrings.roomLabel;
    final rawUserName = request.userName;
    final userDisplayName = (rawUserName != null && rawUserName.isNotEmpty)
        ? rawUserName
        : AppStrings.anonymous;
    final bookingId = request.bookingId;

    return Container(
      decoration: BoxDecoration(
        color: request.isAttended
            ? tokens.surfaceSubtle.withValues(alpha: 0.7)
            : tokens.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(
          color: request.isAttended
              ? tokens.border
              : themeColor.withValues(alpha: 0.35),
        ),
      ),
      child: ClipRRect(
        borderRadius: AppRadiusTokens.cardBorderRadius,
        child: Container(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: themeColor, width: 3.5),
            ),
          ),
          padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: KazmoTag(
                      label: typeTagAr,
                      tone: tagTone,
                      showDot: !request.isAttended,
                    ),
                  ),
                  const SizedBox(width: AppSpacingTokens.s8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 13,
                        color: tokens.inkMuted,
                      ),
                      const SizedBox(width: AppSpacingTokens.s4),
                      KazmoNumText(
                        timeFormatted,
                        size: 11,
                        weight: FontWeight.w500,
                        color: tokens.inkMuted,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s8),
              Text(
                roomDisplayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypographyTokens.bodyStrong(
                  color: tokens.ink,
                  isArabic: isArabic,
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s8),
              RequestCustomerTile(
                userName: userDisplayName,
                userPhone: request.userPhone,
                userAvatarUrl: request.userAvatarUrl,
              ),
              const SizedBox(height: AppSpacingTokens.s8),
              Text(
                descriptionText,
                style: AppTypographyTokens.caption(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
              if (isExtension) ...[
                const SizedBox(height: AppSpacingTokens.s8),
                ExtensionDetailsRow(metadata: request.metadata),
              ] else if (isCanteen && request.canteenItems.isNotEmpty) ...[
                const SizedBox(height: AppSpacingTokens.s8),
                CanteenItemsDetailsBox(
                  items: request.canteenItems,
                  totalPrice: request.totalPrice,
                  note: request.metadata.notes,
                ),
              ],
              if (bookingId != null && bookingId.isNotEmpty)
                _RequestReceiptPreview(bookingId: bookingId),
              const SizedBox(height: AppSpacingTokens.s12),
              SizedBox(
                width: double.infinity,
                child: RequestCardActions(
                  request: request,
                  dashboardCubit: dashboardCubit,
                  requestsCubit: requestsCubit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestReceiptPreview extends StatefulWidget {
  final String bookingId;

  const _RequestReceiptPreview({required this.bookingId});

  @override
  State<_RequestReceiptPreview> createState() => _RequestReceiptPreviewState();
}

class _RequestReceiptPreviewState extends State<_RequestReceiptPreview> {
  String? _receiptUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReceipt();
  }

  Future<void> _loadReceipt() async {
    try {
      final res = await Supabase.instance.client
          .from('bookings')
          .select('receipt_url')
          .eq('id', widget.bookingId)
          .maybeSingle();

      if (res != null && res['receipt_url'] != null) {
        final rawPath = res['receipt_url'].toString().trim();
        if (rawPath.isNotEmpty && rawPath != 'null') {
          if (rawPath.startsWith('http://') || rawPath.startsWith('https://')) {
            if (mounted) {
              setState(() {
                _receiptUrl = rawPath;
                _isLoading = false;
              });
            }
            return;
          }
          final bucketsToTry = [
            'payment-proofs',
            'receipts',
            'booking_receipts',
            'payment_receipts',
            'wallets',
            'payouts',
            'attachments',
          ];
          String cleanPath = rawPath.replaceAll(
            RegExp(
              r'^(payment-proofs|receipts|booking_receipts|payment_receipts|wallets)/',
            ),
            '',
          );

          for (final bucket in bucketsToTry) {
            for (final p in [cleanPath, rawPath]) {
              try {
                final url = await Supabase.instance.client.storage
                    .from(bucket)
                    .createSignedUrl(p, 3600);
                if (url.isNotEmpty && !url.contains('error')) {
                  if (mounted) {
                    setState(() {
                      _receiptUrl = url;
                      _isLoading = false;
                    });
                  }
                  return;
                }
              } catch (e) {
                AppLogger.warning(
                  'Receipt signed URL generation failed for $bucket/$p: $e',
                );
              }
            }
          }
        }
      }
    } catch (e) {
      AppLogger.warning('Receipt image loading error: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    if (_isLoading) {
      return Container(
        height: 40.h,
        alignment: Alignment.center,
        child: const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.neonBlue,
          ),
        ),
      );
    }

    if (_receiptUrl == null || _receiptUrl!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10.h),
        AppText.body(
          AppStrings.attachedPaymentReceiptLabel,
          fontSize: 11.sp,
          color: AppColors.neonBlue,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 6.h),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => Dialog(
                backgroundColor: AppColors.cardBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppText.heading(
                            AppStrings.paymentTransferReceipt,
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Image.network(
                          _receiptUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image, color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          child: Container(
            height: 90.h,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: AppColors.neonBlue.withValues(alpha: 0.4),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      _receiptUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(Icons.broken_image, color: Colors.red),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 6,
                    left: 6,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.zoom_in_rounded,
                            color: AppColors.neonBlue,
                            size: 14.sp,
                          ),
                          SizedBox(width: 4.w),
                          AppText.body(
                            AppStrings.zoomPaymentReceipt,
                            fontSize: 10.sp,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
