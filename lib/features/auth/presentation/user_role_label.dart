import 'package:play_spot_dashboard/art_core/app_strings.dart';
import '../domain/entities/user_entity.dart';

String userRoleLabel(UserEntity user) {
  if (user.role == UserRole.superAdmin) return AppStrings.superAdmin;
  if (user.role == UserRole.owner) return AppStrings.loungeOwnerLabel;
  if (user.role == UserRole.manager) return AppStrings.loungeManager;
  if (user.role == UserRole.cashier) return AppStrings.cashierLabel;
  return AppStrings.roleStaff;
}
