import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'app_button.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final double? width;
  final double? maxWidth;
  final bool showCloseIcon;
  final IconData? icon;

  const AppDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.width,
    this.maxWidth,
    this.showCloseIcon = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final screenSize = MediaQuery.sizeOf(context);
    final targetWidth = width ?? maxWidth ?? 580.0;
    final dialogWidth = math.min(targetWidth, screenSize.width - 32);
    final actionList = actions;

    return Dialog(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadiusTokens.dialogBorderRadius,
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: dialogWidth,
          minWidth: math.min(dialogWidth, 300),
          maxHeight: screenSize.height * 0.88,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacingTokens.s24,
                AppSpacingTokens.s24,
                AppSpacingTokens.s16,
                AppSpacingTokens.s16,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle.withValues(alpha: 0.45),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadiusTokens.dialog),
                ),
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.accentSoft,
                        borderRadius: AppRadiusTokens.controlBorderRadius,
                        border: Border.all(color: colors.accentBorder),
                      ),
                      child: Icon(icon, color: colors.accentInk, size: 20),
                    ),
                    const SizedBox(width: AppSpacingTokens.s12),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.heading(
                        color: colors.ink,
                        isArabic: isArabic,
                      ),
                    ),
                  ),
                  if (showCloseIcon) ...[
                    const SizedBox(width: AppSpacingTokens.s8),
                    IconButton(
                      tooltip: AppStrings.close,
                      onPressed: () => Navigator.pop(context),
                      style: IconButton.styleFrom(
                        hoverColor: colors.surfaceSubtle,
                        minimumSize: const Size(44, 44),
                      ),
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.inkSecondary,
                        size: 20,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Divider(height: 1, color: colors.border),
            Flexible(
              child: Scrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacingTokens.s24),
                  child: child,
                ),
              ),
            ),
            if (actionList != null && actionList.isNotEmpty) ...[
              Divider(height: 1, color: colors.border),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacingTokens.s24,
                  vertical: AppSpacingTokens.s16,
                ),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacingTokens.s12,
                  runSpacing: AppSpacingTokens.s8,
                  children: actionList,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    List<Widget>? actions,
    double? width,
    IconData? icon,
  }) {
    return showDialog<T>(
      context: context,
      builder: (context) => AppDialog(
        title: title,
        width: width,
        icon: icon,
        actions: actions,
        child: child,
      ),
    );
  }

  /// Shows a standardized confirmation dialog.
  static Future<bool?> confirm({
    required BuildContext context,
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    Color? confirmColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = AppColorTokens.of(context);
        final isArabic = Directionality.of(context) == TextDirection.rtl;
        final isDanger = confirmColor == colors.danger;
        final badgeBg = isDanger ? colors.dangerSoft : colors.accentSoft;
        final badgeFg = isDanger ? colors.danger : colors.accentInk;

        return AlertDialog(
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadiusTokens.dialogBorderRadius,
            side: BorderSide(color: colors.border),
          ),
          titlePadding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacingTokens.s24,
            AppSpacingTokens.s24,
            AppSpacingTokens.s24,
            AppSpacingTokens.s12,
          ),
          contentPadding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacingTokens.s24,
            0,
            AppSpacingTokens.s24,
            AppSpacingTokens.s24,
          ),
          actionsPadding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacingTokens.s24,
            0,
            AppSpacingTokens.s24,
            AppSpacingTokens.s24,
          ),
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                ),
                child: Icon(
                  isDanger
                      ? Icons.warning_amber_rounded
                      : Icons.help_outline_rounded,
                  color: badgeFg,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacingTokens.s12),
              Expanded(
                child: Text(
                  title,
                  style: AppTypographyTokens.title(
                    color: colors.ink,
                    isArabic: isArabic,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              message,
              style: AppTypographyTokens.body(
                color: colors.inkSecondary,
                isArabic: isArabic,
              ),
            ),
          ),
          actions: [
            AppButton(
              text: cancelText ?? 'cancel'.tr(),
              variant: AppButtonVariant.outlined,
              onPressed: () => Navigator.pop(context, false),
            ),
            AppButton(
              text: confirmText ?? 'confirm'.tr(),
              variant: isDanger
                  ? AppButtonVariant.danger
                  : AppButtonVariant.primary,
              backgroundColor: isDanger ? null : confirmColor,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        );
      },
    );
  }
}
