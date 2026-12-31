import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import '../support_cubit.dart';

class CreateSupportTicketDialog extends StatefulWidget {
  const CreateSupportTicketDialog({super.key});

  @override
  State<CreateSupportTicketDialog> createState() =>
      _CreateSupportTicketDialogState();
}

class _CreateSupportTicketDialogState extends State<CreateSupportTicketDialog> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  String _selectedIssueType = 'technical';
  bool _submitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  List<({String value, String label})> _issueTypes() => [
    (value: 'technical', label: AppStrings.ticketIssueTechnical),
    (value: 'billing', label: AppStrings.ticketIssueBilling),
    (value: 'account', label: AppStrings.ticketIssueAccount),
    (value: 'other', label: AppStrings.ticketIssueOther),
  ];

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() => _submitting = true);
    final ok = await context.read<SupportCubit>().createTicket(
      issueType: _selectedIssueType,
      message: message,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final types = _issueTypes();

    return AppDialog(
      title: AppStrings.newSupportTicket,
      icon: Icons.support_agent_rounded,
      maxWidth: 520,
      actions: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          text: AppStrings.submitTicket,
          variant: AppButtonVariant.primary,
          isLoading: _submitting,
          onPressed: _submitting ? null : _submit,
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.issueType,
              style: AppTypographyTokens.bodyStrong(
                color: colors.ink,
                isArabic: isArabic,
              ),
            ),
            const SizedBox(height: AppSpacingTokens.s8),
            DropdownButtonFormField<String>(
              initialValue: _selectedIssueType,
              dropdownColor: colors.surface,
              style: AppTypographyTokens.body(
                color: colors.ink,
                isArabic: isArabic,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: colors.surfaceSunken,
                border: OutlineInputBorder(
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  borderSide: BorderSide(color: colors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  borderSide: BorderSide(color: colors.border),
                ),
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacingTokens.s16,
                  vertical: AppSpacingTokens.s12,
                ),
              ),
              items: types
                  .map(
                    (t) => DropdownMenuItem<String>(
                      value: t.value,
                      child: Text(t.label),
                    ),
                  )
                  .toList(),
              onChanged: _submitting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _selectedIssueType = value);
                      }
                    },
            ),
            const SizedBox(height: AppSpacingTokens.s16),
            AppTextField(
              label: AppStrings.ticketMessageLabel,
              hintText: AppStrings.ticketMessageHint,
              controller: _messageController,
              maxLines: 4,
              minLines: 3,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return AppStrings.fieldRequired;
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}
