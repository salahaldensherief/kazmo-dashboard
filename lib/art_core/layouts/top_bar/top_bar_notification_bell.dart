import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'package:kazmo_dashboard/features/auth/presentation/login/login_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_cubit.dart';
import 'package:kazmo_dashboard/features/requests/presentation/client_requests_state.dart';

class TopBarNotificationBell extends StatelessWidget {
  const TopBarNotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final colors = AppColorTokens.of(context);
    final user = context.read<LoginCubit>().state.user;
    if (user == null || user.isSuperAdmin) {
      return const SizedBox.shrink();
    }

    return BlocBuilder<ClientRequestsCubit, ClientRequestsState>(
      buildWhen: (prev, curr) =>
          prev.requests != curr.requests || prev.status != curr.status,
      builder: (context, state) {
        final pendingCount = state.requests.where((r) => !r.isAttended).length;

        return Tooltip(
          message: pendingCount > 0
              ? '$pendingCount ${AppStrings.pendingRequests}'
              : AppStrings.noNotifications,
          child: Material(
            color: pendingCount > 0 ? colors.warningSoft : colors.surfaceSubtle,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            child: InkWell(
              borderRadius: AppRadiusTokens.controlBorderRadius,
              onTap: () => context.go(RouterKeys.loungeAdminLiveOps),
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  border: Border.all(
                    color: pendingCount > 0
                        ? colors.warning.withValues(alpha: 0.4)
                        : colors.border,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      pendingCount > 0
                          ? Icons.notifications_active_outlined
                          : Icons.notifications_outlined,
                      color: pendingCount > 0 ? colors.warning : colors.ink2,
                      size: 19,
                    ),
                    if (pendingCount > 0)
                      PositionedDirectional(
                        top: -6,
                        end: -6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.danger,
                            borderRadius: AppRadiusTokens.pillBorderRadius,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '$pendingCount',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.onAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
