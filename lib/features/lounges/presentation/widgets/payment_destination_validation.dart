import 'package:kazmo_dashboard/art_core/app_strings.dart';

String? validateWalletNumber(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return null;
  return RegExp(r'^\+?[0-9][0-9 -]*$').hasMatch(input) &&
          input.replaceAll(RegExp(r'\D'), '').length >= 7 &&
          input.replaceAll(RegExp(r'\D'), '').length <= 15
      ? null
      : AppStrings.invalidWalletNumber;
}

String? validateInstaPayHandle(String? value) {
  final input = value?.trim() ?? '';
  if (input.isEmpty) return null;
  return RegExp(r'^[^\s@]+(?:@[^\s@]+)?$').hasMatch(input)
      ? null
      : AppStrings.invalidInstapayHandle;
}
