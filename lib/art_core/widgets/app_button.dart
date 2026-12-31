import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_radius_tokens.dart';
import '../theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';

enum AppButtonVariant { primary, gradient, outlined, success, danger, text }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? disabledBackgroundColor;
  final Color? disabledForegroundColor;
  final Gradient? gradient;
  final double? borderRadius;
  final double? fontSize;
  final EdgeInsetsGeometry? padding;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    this.gradient,
    this.borderRadius,
    this.fontSize,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final bool isGradient = variant == AppButtonVariant.gradient;
    final bool isPrimary = variant == AppButtonVariant.primary;
    final bool isSuccess = variant == AppButtonVariant.success;
    final bool isDanger = variant == AppButtonVariant.danger;
    final bool isOutlined = variant == AppButtonVariant.outlined;
    final bool isText = variant == AppButtonVariant.text;

    final Color effectiveBg =
        backgroundColor ??
        (isPrimary
            ? colors.accent
            : isSuccess
            ? colors.success
            : isDanger
            ? colors.danger
            : Colors.transparent);

    final bool isDisabled = onPressed == null || isLoading;
    final Color effectiveFg = isDisabled
        ? (disabledForegroundColor ?? colors.inkMuted)
        : (foregroundColor ??
              (isPrimary && effectiveBg == colors.accent
                  ? colors.onAccent
                  : isSuccess || isDanger
                  ? Colors.white
                  : isPrimary || isGradient
                  ? colors.onAccent
                  : isText
                  ? colors.accent
                  : colors.ink));

    final double effectiveRadius = borderRadius ?? AppRadiusTokens.control;

    Widget buttonContent = isLoading
        ? SizedBox(
            height: AppSpacingTokens.s16,
            width: AppSpacingTokens.s16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: effectiveFg,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSpacingTokens.s16, color: effectiveFg),
                const SizedBox(width: AppSpacingTokens.s8),
              ],
              Flexible(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: effectiveFg,
                    fontWeight: FontWeight.bold,
                    fontSize: math.max(fontSize ?? 15, 14),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          );

    final EdgeInsetsGeometry defaultPadding =
        padding ?? EdgeInsets.symmetric(horizontal: 14, vertical: 10);

    final bool useRichGradient =
        isGradient || (isPrimary && backgroundColor == null);

    if (useRichGradient) {
      final Gradient effectiveGradient = gradient ?? colors.primaryGradient;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacingTokens.s4),
        child: Container(
          width: width,
          constraints: BoxConstraints(minHeight: math.max(height ?? 48, 48)),
          decoration: BoxDecoration(
            gradient: isDisabled ? null : effectiveGradient,
            color: isDisabled
                ? (disabledBackgroundColor ?? colors.surfaceSunken)
                : null,
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: isDisabled
                ? Border.all(color: colors.border)
                : Border.all(
                    color: colors.onAccent.withValues(
                      alpha: colors.isDark ? 0.16 : 0.12,
                    ),
                  ),
            boxShadow: isDisabled
                ? null
                : [
                    BoxShadow(
                      color: colors.accent.withValues(
                        alpha: colors.isDark ? 0.36 : 0.28,
                      ),
                      blurRadius: colors.isDark ? 16 : 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: effectiveFg,
              disabledForegroundColor:
                  disabledForegroundColor ?? colors.inkMuted,
              shadowColor: Colors.transparent,
              padding: defaultPadding,
              minimumSize: Size(width ?? 0, math.max(height ?? 48, 48)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(effectiveRadius),
              ),
            ),
            child: buttonContent,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacingTokens.s4),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBg,
          foregroundColor: effectiveFg,
          disabledBackgroundColor:
              disabledBackgroundColor ?? colors.surfaceRaised,
          disabledForegroundColor: disabledForegroundColor ?? colors.inkMuted,
          padding: defaultPadding,
          minimumSize: Size(width ?? 0, math.max(height ?? 48, 48)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(effectiveRadius),
            side: isOutlined
                ? BorderSide(color: colors.border)
                : BorderSide.none,
          ),
          elevation: 0,
        ),
        child: buttonContent,
      ),
    );
  }
}
