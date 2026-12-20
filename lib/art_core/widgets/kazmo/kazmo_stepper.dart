import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';

/// Horizontal workflow stepper (e.g. `Finish session ✓ → Collect`).
class KazmoStepper extends StatelessWidget {
  const KazmoStepper({
    super.key,
    required this.steps,
  });

  final List<KazmoStep> steps;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacingTokens.s8,
      runSpacing: AppSpacingTokens.s4,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _StepChip(step: steps[i], isArabic: isArabic),
          if (i < steps.length - 1)
            Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: tokens.inkMuted,
            ),
        ],
      ],
    );
  }
}

enum KazmoStepStatus { completed, active, pending }

class KazmoStep {
  const KazmoStep({
    required this.label,
    required this.status,
  });

  final String label;
  final KazmoStepStatus status;
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.step, required this.isArabic});

  final KazmoStep step;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final tokens = AppColorTokens.of(context);
    final color = switch (step.status) {
      KazmoStepStatus.completed => tokens.success,
      KazmoStepStatus.active => tokens.accentInk,
      KazmoStepStatus.pending => tokens.inkMuted,
    };
    final background = switch (step.status) {
      KazmoStepStatus.completed => tokens.successSoft,
      KazmoStepStatus.active => tokens.accentSoft,
      KazmoStepStatus.pending => tokens.surfaceSubtle,
    };
    final icon = switch (step.status) {
      KazmoStepStatus.completed => Icons.check_circle_rounded,
      KazmoStepStatus.active => Icons.radio_button_checked_rounded,
      KazmoStepStatus.pending => Icons.radio_button_unchecked_rounded,
    };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s8,
        vertical: AppSpacingTokens.s4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: AppSpacingTokens.s4),
          Text(
            step.label,
            maxLines: 1,
            softWrap: false,
            style: AppTypographyTokens.chip(color: color, isArabic: isArabic),
          ),
        ],
      ),
    );
  }
}
