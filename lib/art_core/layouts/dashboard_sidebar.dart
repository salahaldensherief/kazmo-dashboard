import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/features/auth/presentation/user_role_label.dart';
import '../../core/responsive/responsive.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/login/login_cubit.dart';
import '../../features/auth/presentation/login/login_state.dart';
import '../../features/permissions/presentation/cubit/permissions_cubit.dart';
import '../../features/permissions/presentation/cubit/permissions_state.dart';
import '../app_strings.dart';
import '../theme/app_color_tokens.dart';
import '../theme/app_radius_tokens.dart';
import '../theme/app_spacing_tokens.dart';
import '../widgets/app_dialog.dart';
import '../widgets/logo/impact_painter.dart';
import '../widgets/logo/logo_widget.dart';
import 'sidebar/sidebar_item.dart';
import 'sidebar/sidebar_navigation_items.dart';

class DashboardSidebar extends StatelessWidget {
  final String activeRoute;
  const DashboardSidebar({super.key, required this.activeRoute});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      buildWhen: (prev, curr) => prev.user != curr.user,
      builder: (context, state) {
        final user = state.user;
        final isSuperAdmin = user?.isSuperAdmin ?? false;

        return BlocBuilder<PermissionsCubit, PermissionsState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.userPermissions != curr.userPermissions,
          builder: (context, permState) {
            final tokens = AppColorTokens.of(context);
            final double sidebarWidth = Responsive.isDesktop(context)
                ? 264.0
                : 280.0;

            return Container(
              width: sidebarWidth,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.24, 1.0],
                  colors: [
                    Color.alphaBlend(
                      tokens.accent.withValues(
                        alpha: tokens.isDark ? 0.1 : 0.04,
                      ),
                      tokens.surface,
                    ),
                    tokens.surface,
                    tokens.surface,
                  ],
                ),
                border: BorderDirectional(
                  end: BorderSide(color: tokens.border),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacingTokens.s24),
                  _buildLogo(context, user),
                  const SizedBox(height: AppSpacingTokens.s16),
                  Expanded(
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.0, 0.92, 1.0],
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                      ).createShader(bounds),
                      blendMode: BlendMode.dstIn,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 24),
                        child: SidebarNavigationItems(
                          isSuperAdmin: isSuperAdmin,
                          user: user,
                          activeRoute: activeRoute,
                        ),
                      ),
                    ),
                  ),
                  Divider(color: tokens.border, height: 1),
                  const SizedBox(height: AppSpacingTokens.s8),
                  SidebarItem(
                    icon: Icons.language_rounded,
                    label: context.locale.languageCode == 'en'
                        ? 'العربية'
                        : 'English',
                    isActive: false,
                    onTap: () {
                      if (context.locale.languageCode == 'en') {
                        context.setLocale(const Locale('ar'));
                      } else {
                        context.setLocale(const Locale('en'));
                      }
                    },
                  ),
                  _buildUserFooter(context, user, tokens),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLogoutConfirmation(BuildContext context) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.logoutConfirmation,
      message: AppStrings.logoutWarning,
      confirmText: AppStrings.logout,
      confirmColor: AppColorTokens.of(context).danger,
    );

    if (confirmed == true && context.mounted) {
      context.read<LoginCubit>().logout();
    }
  }

  Widget _buildLogo(BuildContext context, UserEntity? user) {
    final colors = AppColorTokens.of(context);
    final String roleLabel = user != null
        ? userRoleLabel(user)
        : AppStrings.roleStaff;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacingTokens.s16,
      ),
      child: Row(
        children: [
          const KazmoImpactBadge(size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LogoWidget(fontSize: 19, color: colors.ink),
                const SizedBox(height: 1),
                Text(
                  roleLabel,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    color: colors.inkSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserFooter(
    BuildContext context,
    UserEntity? user,
    AppColorTokens tokens,
  ) {
    final rawName = user?.name.trim() ?? '';
    final name = rawName.isNotEmpty ? rawName : AppStrings.roleStaff;
    final roleLabel = user != null ? userRoleLabel(user) : AppStrings.roleStaff;
    final initials = name
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: tokens.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadiusTokens.control),
          border: Border.all(color: tokens.border),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tokens.accentSoft,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.accentBorder),
              ),
              child: Text(
                initials.isEmpty ? 'K' : initials,
                style: TextStyle(
                  color: tokens.accentInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: tokens.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    roleLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: tokens.inkSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: AppStrings.logout,
              onPressed: () => _showLogoutConfirmation(context),
              style: IconButton.styleFrom(
                hoverColor: tokens.dangerSoft,
                minimumSize: const Size(44, 44),
              ),
              icon: Icon(
                Icons.logout_rounded,
                size: 18,
                color: tokens.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
