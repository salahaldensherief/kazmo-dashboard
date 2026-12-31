import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_cached_image.dart';
import '../../domain/entities/extra_entity.dart';
import '../cubit/extras_cubit.dart';
import 'extra_dialog.dart';
import 'extra_stock_badge.dart';

class ExtraCardMobile extends StatelessWidget {
  final ExtraEntity extra;
  final bool canEdit;
  final String loungeId;

  const ExtraCardMobile({
    super.key,
    required this.extra,
    required this.canEdit,
    required this.loungeId,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final isOut =
        extra.isOutOfStock || (extra.trackStock && extra.stockQuantity <= 0);

    return Container(
      decoration: BoxDecoration(
        color: AppColorTokens.of(context).surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isOut
              ? AppColorTokens.of(context).danger.withValues(alpha: 0.3)
              : AppColorTokens.of(context).border,
        ),
      ),
      padding: EdgeInsets.all(12.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 80.r,
            height: 80.r,
            decoration: BoxDecoration(
              color: AppColorTokens.of(
                context,
              ).surfaceSubtle.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: (extra.imageUrl?.trim().isNotEmpty ?? false)
                  ? AppCachedImage(imageUrl: extra.imageUrl, fit: BoxFit.cover)
                  : Center(
                      child: Icon(
                        Icons.restaurant_menu_outlined,
                        size: 32.r,
                        color: AppColorTokens.of(context).accentInk,
                      ),
                    ),
            ),
          ),
          SizedBox(width: AppSpacingTokens.s12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  extra.name,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: AppSpacingTokens.s4.h),
                Text(
                  '${extra.price.toStringAsFixed(0)} ${AppStrings.egp}',
                  style: TextStyle(
                    color: AppColorTokens.of(context).success,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6.h),
                ExtraStockBadge(extra: extra),
              ],
            ),
          ),
          if (canEdit) ...[
            SizedBox(width: AppSpacingTokens.s8.w),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.scale(
                  scale: 0.85,
                  child: Switch(
                    value: !extra.isOutOfStock,
                    activeThumbColor: AppColorTokens.of(context).success,
                    inactiveThumbColor: AppColorTokens.of(context).danger,
                    onChanged: (val) async {
                      if (!val) {
                        final ok = await AppDialog.confirm(
                          context: context,
                          title: AppStrings.inactive,
                          message:
                              '${AppStrings.confirmDeactivateItem} (${extra.name})',
                          confirmText: AppStrings.inactive,
                          confirmColor: AppColorTokens.of(context).danger,
                        );
                        if (!context.mounted || ok != true) return;
                      }
                      context.read<ExtrasCubit>().toggleStock(
                        extra.id,
                        !val,
                        loungeId,
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit_outlined, size: 20),
                      color: AppColorTokens.of(context).accentInk,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => ExtraDialog(
                            loungeId: loungeId,
                            extra: extra,
                            onSave: (updatedExtra) => context
                                .read<ExtrasCubit>()
                                .updateExtra(updatedExtra),
                          ),
                        );
                      },
                    ),
                    SizedBox(width: AppSpacingTokens.s12.w),
                    IconButton(
                      icon: Icon(Icons.delete_outline, size: 20),
                      color: AppColorTokens.of(context).danger,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => _confirmDelete(context),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      useRootNavigator: false,
      builder: (dialogCtx) => AppDialog(
        title: AppStrings.deleteConfirmation,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.pop(dialogCtx),
          ),
          AppButton(
            text: AppStrings.delete,
            variant: AppButtonVariant.danger,
            onPressed: () {
              context.read<ExtrasCubit>().deleteExtra(extra.id, loungeId);
              Navigator.pop(dialogCtx);
            },
          ),
        ],
        child: Text('${AppStrings.deleteWarning} "${extra.name}"?'),
      ),
    );
  }
}
