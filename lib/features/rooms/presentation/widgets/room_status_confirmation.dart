import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';

Future<bool> confirmRoomStatus(
  BuildContext context,
  String nameEn,
  String nameAr,
) async {
  final arabic = Directionality.of(context) == TextDirection.rtl;
  final name = arabic && nameAr.isNotEmpty || nameEn.isEmpty ? nameAr : nameEn;
  return await AppDialog.confirm(
        context: context,
        title: AppStrings.status,
        message: '$name → ${AppStrings.maintenanceStatus}',
        confirmText: AppStrings.maintenanceStatus,
        confirmColor: AppColorTokens.of(context).danger,
      ) ==
      true;
}
