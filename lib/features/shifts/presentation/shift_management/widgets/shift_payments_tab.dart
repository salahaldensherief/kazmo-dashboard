import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import '../shift_cubit.dart';
import '../shift_state.dart';

class ShiftPaymentsTab extends StatelessWidget {
  const ShiftPaymentsTab({super.key});

  String _localizedCategory(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'gaming_time':
      case 'play_time':
      case 'booking':
      case 'session':
        return AppStrings.paymentCategoryGamingTime;
      case 'extras':
      case 'canteen':
      case 'food_beverage':
        return AppStrings.paymentCategoryExtras;
      case 'deposit':
        return AppStrings.paymentCategoryDeposit;
      default:
        return raw.replaceAll('_', ' ');
    }
  }

  String _localizedMethod(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'cash':
        return AppStrings.paymentMethodCash;
      case 'instapay':
        return AppStrings.paymentMethodInstapay;
      case 'wallet':
      case 'vodafone_cash':
      case 'e_wallet':
        return AppStrings.paymentMethodWallet;
      case 'card':
      case 'credit_card':
        return AppStrings.paymentMethodCard;
      default:
        return raw.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final locale = context.locale.languageCode;
    return BlocBuilder<ShiftCubit, ShiftState>(
      buildWhen: (prev, curr) =>
          prev.payments != curr.payments ||
          prev.paymentsUnavailable != curr.paymentsUnavailable ||
          prev.selectedShiftDetails?.financialsVisible !=
              curr.selectedShiftDetails?.financialsVisible,
      builder: (context, state) {
        if (state.paymentsUnavailable) {
          return Center(child: AppText.body('cashier.unavailable'.tr()));
        }
        if (state.payments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 48.r,
                  color: AppColorTokens.of(context).ink2,
                ),
                SizedBox(height: 12.h),
                AppText.body(
                  AppStrings.noPaymentsRecorded,
                  color: AppColorTokens.of(context).ink2,
                ),
              ],
            ),
          );
        }

        final showAmounts =
            state.selectedShiftDetails?.financialsVisible ?? true;

        return ListView.separated(
          itemCount: state.payments.length,
          separatorBuilder: (context, index) =>
              Divider(color: AppColorTokens.of(context).border, height: 1.h),
          itemBuilder: (context, index) {
            final item = state.payments[index];
            final isCash = item.isCash;

            return ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    (isCash
                            ? AppColorTokens.of(context).success
                            : AppColorTokens.of(context).warning)
                        .withValues(alpha: 0.15),
                child: Icon(
                  isCash ? Icons.money : Icons.credit_card,
                  color: isCash
                      ? AppColorTokens.of(context).success
                      : AppColorTokens.of(context).warning,
                  size: 20.r,
                ),
              ),
              title: Text(
                AppStrings.paymentItem(_localizedCategory(item.category)),
                style: TextStyle(
                  color: AppColorTokens.of(context).ink,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${AppStrings.paymentMethodLabel(_localizedMethod(item.paymentMethod))} | ${DateFormat('MMM dd, hh:mm a', locale).format(item.createdAt.toLocal())}',
                style: TextStyle(
                  color: AppColorTokens.of(context).ink2,
                  fontSize: 13,
                ),
              ),
              trailing: Text(
                showAmounts
                    ? '${item.amount.toStringAsFixed(2)} ${AppStrings.egp}'
                    : AppStrings.shiftReconciliationMasked,
                style: TextStyle(
                  color: isCash
                      ? AppColorTokens.of(context).success
                      : AppColorTokens.of(context).warning,
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
