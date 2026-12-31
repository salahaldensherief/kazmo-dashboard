import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/core/router/router_keys.dart';
import 'planned_module_dialog.dart';

class _ModuleItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool isActive;
  final String? route;

  const _ModuleItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.isActive,
    this.route,
  });
}

class LoungeCapabilitiesGrid extends StatelessWidget {
  const LoungeCapabilitiesGrid({super.key});

  List<_ModuleItem> _getModules(AppColorTokens colors) {
    return [
      _ModuleItem(
        title: AppStrings.tournamentsEngineTitle,
        description: AppStrings.tournamentsEngineDesc,
        icon: Icons.emoji_events_outlined,
        color: colors.warning,
        isActive: true,
        route: RouterKeys.loungeAdminTournaments,
      ),
      _ModuleItem(
        title: AppStrings.smartRebookTitle,
        description: AppStrings.smartRebookDesc,
        icon: Icons.sync_rounded,
        color: colors.accentInk,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.waitlistTitle,
        description: AppStrings.waitlistDesc,
        icon: Icons.notifications_active_outlined,
        color: colors.cyan,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.membershipsTitle,
        description: AppStrings.membershipsDesc,
        icon: Icons.card_membership_rounded,
        color: colors.purple,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.pricingRulesTitle,
        description: AppStrings.pricingRulesDesc,
        icon: Icons.price_change_outlined,
        color: colors.success,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.gamerCrmTitle,
        description: AppStrings.gamerCrmDesc,
        icon: Icons.group_add_outlined,
        color: colors.accentInk,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.missionsQuestsTitle,
        description: AppStrings.missionsQuestsDesc,
        icon: Icons.military_tech_outlined,
        color: colors.warning,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.groupSplitTitle,
        description: AppStrings.groupSplitDesc,
        icon: Icons.call_split_rounded,
        color: colors.cyan,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.auditTimelineTitle,
        description: AppStrings.auditTimelineDesc,
        icon: Icons.history_toggle_off_rounded,
        color: colors.danger,
        isActive: false,
      ),
      _ModuleItem(
        title: AppStrings.corporateEventsTitle,
        description: AppStrings.corporateEventsDesc,
        icon: Icons.celebration_outlined,
        color: colors.purple,
        isActive: false,
      ),
    ];
  }

  void _onModuleTap(BuildContext context, _ModuleItem item) {
    final route = item.route;
    if (item.isActive && route != null) {
      context.go(route);
    } else {
      showDialog(
        context: context,
        builder: (_) => PlannedModuleDialog(
          title: item.title,
          description: item.description,
          icon: item.icon,
          accentColor: item.color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final modules = _getModules(colors);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacingTokens.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(colors, isArabic),
          const SizedBox(height: AppSpacingTokens.s16),
          LayoutBuilder(
            builder: (context, constraints) {
              final int crossAxisCount = constraints.maxWidth >= 1220
                  ? 5
                  : constraints.maxWidth >= 860
                  ? 3
                  : constraints.maxWidth >= 460
                  ? 2
                  : 1;
              const double spacing = 10.0;
              final double itemWidth =
                  (constraints.maxWidth - (crossAxisCount - 1) * spacing) /
                  crossAxisCount;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: modules.map((m) {
                  return SizedBox(
                    width: itemWidth,
                    child: _ModuleTile(
                      item: m,
                      onTap: () => _onModuleTap(context, m),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppColorTokens colors, bool isArabic) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.purpleSoft,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: colors.purple.withValues(alpha: 0.3)),
          ),
          child: Icon(Icons.apps_rounded, color: colors.purple, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.loungeOsModules,
                style: AppTypographyTokens.title(
                  color: colors.ink,
                  isArabic: isArabic,
                ).copyWith(fontSize: 16),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.loungeOsModulesSubtitle,
                style: AppTypographyTokens.caption(
                  color: colors.inkSecondary,
                  isArabic: isArabic,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModuleTile extends StatefulWidget {
  const _ModuleTile({required this.item, required this.onTap});

  final _ModuleItem item;
  final VoidCallback onTap;

  @override
  State<_ModuleTile> createState() => _ModuleTileState();
}

class _ModuleTileState extends State<_ModuleTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final item = widget.item;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (mounted && !_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (mounted && _hovered) setState(() => _hovered = false);
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: AppRadiusTokens.controlBorderRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: (item.isActive || _hovered)
                  ? LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [
                        Color.alphaBlend(
                          item.color.withValues(
                            alpha: item.isActive
                                ? (colors.isDark ? 0.14 : 0.08)
                                : (colors.isDark ? 0.1 : 0.05),
                          ),
                          colors.surfaceSubtle,
                        ),
                        colors.surfaceSubtle,
                      ],
                    )
                  : null,
              color: (item.isActive || _hovered) ? null : colors.surfaceSubtle,
              borderRadius: AppRadiusTokens.controlBorderRadius,
              border: Border.all(
                color: _hovered
                    ? item.color.withValues(alpha: 0.6)
                    : item.isActive
                    ? item.color.withValues(alpha: 0.45)
                    : colors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: item.color.withValues(
                          alpha: colors.isDark ? 0.18 : 0.13,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: item.color.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Icon(item.icon, size: 17, color: item.color),
                    ),
                    _buildStatusChip(colors, item),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.title,
                  style: AppTypographyTokens.label(
                    color: colors.ink,
                    isArabic: isArabic,
                  ).copyWith(fontWeight: FontWeight.w700, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  style: AppTypographyTokens.caption(
                    color: colors.inkSecondary,
                    isArabic: isArabic,
                  ).copyWith(fontSize: 11.5, height: 1.3),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(AppColorTokens colors, _ModuleItem item) {
    if (item.isActive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: colors.successSoft,
          borderRadius: AppRadiusTokens.pillBorderRadius,
          border: Border.all(color: colors.success.withValues(alpha: 0.3)),
        ),
        child: Text(
          AppStrings.moduleStatusActive,
          style: TextStyle(
            color: colors.success,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.pillBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Text(
        AppStrings.moduleStatusPlanned,
        style: TextStyle(
          color: colors.inkMuted,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
