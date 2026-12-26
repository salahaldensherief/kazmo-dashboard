import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_dialog.dart';
import '../../../../art_core/widgets/app_text.dart';
import '../../../../art_core/widgets/app_text_field.dart';
import '../../../../art_core/widgets/custom_dropdown.dart';

class AdjustUserPointsDialog extends StatefulWidget {
  final Future<List<({String id, String label})>?> Function() loadUsers;
  final Future<int?> Function(String userId) loadBalance;
  final Future<bool> Function(String userId, int pointsDelta, String reason)
  onAdjust;

  const AdjustUserPointsDialog({
    super.key,
    required this.onAdjust,
    required this.loadUsers,
    required this.loadBalance,
  });

  @override
  State<AdjustUserPointsDialog> createState() => _AdjustUserPointsDialogState();
}

class _AdjustUserPointsDialogState extends State<AdjustUserPointsDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _pointsDeltaController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  List<({String id, String label})> _users = [];
  int? _balance;
  int _request = 0;
  bool _busy = false;
  bool _loadingBalance = false;
  bool _failed = false;
  bool _isLoadingUsers = true;
  String? _selectedUserId;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  @override
  void dispose() {
    _pointsDeltaController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _fetchUsers() async {
    final users = await widget.loadUsers();
    if (!mounted) return;
    setState(() {
      _users = users ?? [];
      _isLoadingUsers = false;
      _failed = users == null;
    });
  }

  Future<void> _select(String? id) async {
    if (_busy) return;
    final request = ++_request;
    setState(() {
      _selectedUserId = id;
      _balance = null;
      _loadingBalance = id != null;
      _failed = false;
    });
    if (id == null) return;
    final balance = await widget.loadBalance(id);
    if (!mounted || request != _request) return;
    setState(() {
      _balance = balance;
      _loadingBalance = false;
      _failed = balance == null;
    });
  }

  Future<void> _submit() async {
    final id = _selectedUserId;
    final balance = _balance;
    if (_busy ||
        id == null ||
        balance == null ||
        _formKey.currentState?.validate() != true) {
      return;
    }
    final delta = int.tryParse(_pointsDeltaController.text.trim());
    if (delta == null || delta == 0 || balance + delta < 0) return;
    final reason = _reasonController.text.trim();
    setState(() {
      _busy = true;
      _failed = false;
    });
    var confirmed = false;
    try {
      final latest = await widget.loadBalance(id);
      if (mounted && latest == balance) {
        confirmed = await widget.onAdjust(id, delta, reason);
      }
    } on Object {
      confirmed = false;
    }
    if (!mounted) return;
    if (!confirmed) {
      setState(() {
        _busy = false;
        _balance = null;
        _failed = true;
      });
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final color = AppColorTokens.of(context).success;
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: AppText.body(AppStrings.pointsUpdatedSuccess),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final currentPoints = _balance;
    final labels = {for (final user in _users) user.id: user.label};
    final userIds = labels.keys.toList();

    return PopScope(
      canPop: !_busy,
      child: AppDialog(
        showCloseIcon: !_busy,
        title: AppStrings.adjustUserPoints,
        icon: Icons.edit_attributes_rounded,
        width: 480.w,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: _busy ? null : () => Navigator.pop(context),
          ),
          SizedBox(width: 12.w),
          AppButton(
            text: AppStrings.saveChanges,
            isLoading: _busy,
            onPressed: currentPoints == null || _busy ? null : _submit,
          ),
        ],
        child: AbsorbPointer(
          absorbing: _busy,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.body(
                  AppStrings.superAdminOnlyPoints,
                  fontSize: 12.sp,
                  color: AppColorTokens.of(context).warning,
                ),
                SizedBox(height: 16.h),

                // User Selector
                if (_isLoadingUsers)
                  Center(
                    child: CircularProgressIndicator(
                      color: AppColorTokens.of(context).accentInk,
                    ),
                  )
                else
                  CustomDropdown<String>(
                    label: AppStrings.selectUser,
                    value: _selectedUserId,
                    items: userIds,
                    itemLabel: (id) => labels[id] ?? id,
                    onChanged: _select,
                  ),
                if (_loadingBalance) const LinearProgressIndicator(),
                if (_failed) ...[
                  AppText.body(
                    AppStrings.actionFailed,
                    color: AppColorTokens.of(context).danger,
                  ),
                  AppButton(
                    text: AppStrings.retry,
                    onPressed: () {
                      if (_selectedUserId == null) {
                        setState(() {
                          _isLoadingUsers = true;
                          _failed = false;
                        });
                        _fetchUsers();
                      } else {
                        _select(_selectedUserId);
                      }
                    },
                  ),
                ],
                if (currentPoints != null) ...[
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorTokens.of(
                        context,
                      ).accentInk.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.body(
                          AppStrings.pointsBalance,
                          fontSize: 12.sp,
                          color: AppColorTokens.of(context).ink2,
                        ),
                        AppText.body(
                          '$currentPoints ${AppStrings.pointsUnit}',
                          fontWeight: FontWeight.bold,
                          color: AppColorTokens.of(context).accentInk,
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 16.h),

                // Points Delta (+ or -)
                AppTextField(
                  label: AppStrings.pointsDelta,
                  controller: _pointsDeltaController,
                  hintText: AppStrings.pointsDeltaHint,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return AppStrings.fieldRequired;
                    }
                    final delta = int.tryParse(val.trim());
                    if (delta == null ||
                        delta == 0 ||
                        currentPoints == null ||
                        currentPoints + delta < 0) {
                      return AppStrings.invalidNumber;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),

                // Reason
                AppTextField(
                  label: AppStrings.reasonOrNote,
                  controller: _reasonController,
                  hintText: AppStrings.reasonHint,
                  maxLines: 2,
                  validator: (val) => val == null || val.trim().isEmpty
                      ? AppStrings.fieldRequired
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
