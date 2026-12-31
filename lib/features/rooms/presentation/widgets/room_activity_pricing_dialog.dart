import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import '../../domain/entities/room_activity_pricing.dart';
import '../cubit/room_activity_pricing_cubit.dart';

class RoomActivityPricingDialog extends StatefulWidget {
  const RoomActivityPricingDialog({super.key});
  @override
  State<RoomActivityPricingDialog> createState() =>
      _RoomActivityPricingDialogState();
}

class _RoomActivityPricingDialogState extends State<RoomActivityPricingDialog> {
  final form = GlobalKey<FormState>();
  final controllers = <String, TextEditingController>{};
  final enabled = <String, bool>{};
  String mode = 'unified';
  @override
  void initState() {
    super.initState();
    context.read<RoomActivityPricingCubit>().load();
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void initialize(RoomActivityPricing p) {
    for (final c in controllers.values) {
      c.dispose();
    }
    controllers.clear();
    enabled.clear();
    mode = p.mode;
    for (final a in p.activities) {
      final override = a.overrideMinor;
      controllers[a.id] = TextEditingController(
        text: override == null ? '' : (override / 100).toStringAsFixed(2),
      );
      enabled[a.id] = a.enabled;
    }
  }

  String? validate(String? value, bool active) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return mode == 'activity_specific' && active
          ? AppStrings.activityRateRequired
          : null;
    }
    final amount = double.tryParse(text);
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text) ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        amount > 1000000) {
      return AppStrings.activityRateInvalid;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final dialog = _editor();
    if (!media.size.isEmpty) return dialog;
    // Embedded hosts can override text scaling without supplying a viewport.
    return LayoutBuilder(
      builder: (context, bounds) {
        final size = bounds.biggest.isFinite
            ? bounds.biggest
            : MediaQueryData.fromView(View.of(context)).size;
        if (size.isEmpty) return const SizedBox.shrink();
        return MediaQuery(
          data: media.copyWith(size: size),
          child: dialog,
        );
      },
    );
  }

  Widget
  _editor() => BlocConsumer<RoomActivityPricingCubit, RoomActivityPricingState>(
    listenWhen: (previous, current) =>
        previous.saved != current.saved ||
        previous.pricing != current.pricing ||
        previous.busy != current.busy,
    buildWhen: (previous, current) =>
        previous.busy != current.busy ||
        previous.pricing != current.pricing ||
        previous.error != current.error,
    listener: (context, state) {
      if (state.saved) {
        Navigator.of(context).pop(true);
        return;
      }
      final pricing = state.pricing;
      if (pricing != null && !state.busy) {
        setState(() => initialize(pricing));
      }
    },
    builder: (context, state) => AppDialog(
      title: AppStrings.activityPricing,
      maxWidth: 560,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.text,
          onPressed: state.busy ? null : () => Navigator.pop(context),
        ),
        AppButton(
          key: const ValueKey('activity-save'),
          text: AppStrings.saveChanges,
          variant: AppButtonVariant.primary,
          onPressed: state.busy || state.pricing?.canConfigure != true
              ? null
              : () async {
                  final pricing = state.pricing;
                  if (pricing == null ||
                      form.currentState?.validate() != true) {
                    return;
                  }
                  final entries = <RoomActivityRate>[];
                  final disabled = <String>[];
                  for (final a in pricing.activities) {
                    final text = controllers[a.id]?.text.trim();
                    if (text == null) return;
                    final active = enabled[a.id] ?? a.enabled;
                    if (a.enabled && !active) disabled.add(a.label);
                    entries.add(
                      a.copyWith(
                        enabled: active,
                        inherit: mode != 'unified' && text.isEmpty,
                        overrideMinor: mode == 'unified'
                            ? a.overrideMinor
                            : text.isEmpty
                            ? null
                            : (double.parse(text) * 100).round(),
                      ),
                    );
                  }
                  if (disabled.isNotEmpty) {
                    final confirmed = await AppDialog.confirm(
                      context: context,
                      title: AppStrings.activityPricing,
                      message:
                          '${disabled.join(', ')} → ${AppStrings.inactive}',
                      confirmText: AppStrings.saveChanges,
                      confirmColor: AppColorTokens.of(context).danger,
                    );
                    if (!context.mounted || confirmed != true) return;
                  }
                  final cubit = context.read<RoomActivityPricingCubit>();
                  if (cubit.state == state) await cubit.save(mode, entries);
                },
        ),
      ],
      child: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.busy) LinearProgressIndicator(),
                if (state.error case final error?) ...[
                  Text(
                    error.tr(),
                    style: TextStyle(color: AppColorTokens.of(context).danger),
                  ),
                  AppButton(
                    text: AppStrings.retry,
                    variant: AppButtonVariant.text,
                    onPressed: state.busy
                        ? null
                        : context.read<RoomActivityPricingCubit>().load,
                  ),
                ],
                if (state.pricing case final pricing?) ...[
                  if (!pricing.canConfigure)
                    Text(AppStrings.activityPricingOwnerOnly),
                  DropdownButtonFormField<String>(
                    key: const ValueKey('activity-mode'),
                    itemHeight: null,
                    initialValue: mode,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: AppStrings.activityPricingMode,
                    ),
                    items: [
                      for (final v in ['unified', 'activity_specific', 'mixed'])
                        DropdownMenuItem(
                          value: v,
                          child: Text('activity_mode_$v'.tr()),
                        ),
                    ],
                    onChanged: state.busy || !pricing.canConfigure
                        ? null
                        : (v) => setState(() => mode = v ?? mode),
                  ),
                  const SizedBox(height: AppSpacingTokens.s12),
                  Text(AppStrings.activityPricingExplanation),
                  for (final a in pricing.activities)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: Text(a.label),
                            value: enabled[a.id] ?? a.enabled,
                            onChanged: state.busy || !pricing.canConfigure
                                ? null
                                : (v) => setState(() => enabled[a.id] = v),
                          ),
                          if (a.singleRate case final singleRate?)
                            Text(
                              '${AppStrings.activitySavedHourlyRate}: ${singleRate.toStringAsFixed(2)} ${AppStrings.egp}',
                              style: TextStyle(
                                color: AppColorTokens.of(context).ink2,
                              ),
                            ),
                          if (mode != 'unified')
                            AppTextField(
                              key: ValueKey('activity-rate-${a.id}'),
                              controller: controllers[a.id],
                              onChanged: (_) => setState(() {}),
                              enabled: !state.busy && pricing.canConfigure,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              label: AppStrings.activityOverrideRate,
                              hintText: AppStrings.activityRateInherited,
                              suffix: Text(AppStrings.egp),
                              validator: (s) =>
                                  validate(s, enabled[a.id] ?? a.enabled),
                            ),
                          if (mode == 'unified' ||
                              controllers[a.id]?.text.trim().isEmpty == true)
                            Text(
                              AppStrings.activityRateInherited,
                              style: TextStyle(
                                color: AppColorTokens.of(context).ink2,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
