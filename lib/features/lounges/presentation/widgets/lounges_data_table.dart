import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import '../../domain/entities/lounge.dart';
import '../cubit/lounge_cubit.dart';
import '../cubit/lounge_state.dart';
import 'edit_lounge_dialog.dart';

class LoungesDataTable extends StatefulWidget {
  const LoungesDataTable({super.key});

  @override
  State<LoungesDataTable> createState() => _LoungesDataTableState();
}

class _LoungesDataTableState extends State<LoungesDataTable> {
  String _query = '';
  String _statusFilter = 'all';

  List<Lounge> _filterLounges(List<Lounge> lounges) {
    final q = _query.trim().toLowerCase();
    return lounges.where((lounge) {
      if (_statusFilter == 'active' &&
          (lounge.status == 'pending' || !lounge.isOpen)) {
        return false;
      }
      if (_statusFilter == 'pending' && lounge.status != 'pending') {
        return false;
      }
      if (_statusFilter == 'inactive' &&
          (lounge.status == 'pending' || lounge.isOpen)) {
        return false;
      }
      if (q.isEmpty) return true;
      return lounge.name.toLowerCase().contains(q) ||
          (lounge.ownerName?.toLowerCase().contains(q) ?? false) ||
          (lounge.ownerEmail?.toLowerCase().contains(q) ?? false) ||
          (lounge.city?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoungeCubit, LoungeState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == LoungeStatus.failure,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.actionFailed),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
        }
      },
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.lounges != current.lounges,
      builder: (context, state) {
        EasyLocalization.of(context);
        final colors = AppColorTokens.of(context);

        if (state.status == LoungeStatus.loading && state.lounges.isEmpty) {
          return const TableShimmer(columns: 6);
        }

        if (state.lounges.isEmpty) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadiusTokens.card),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                Icon(Icons.business_outlined, size: 44, color: colors.inkMuted),
                const SizedBox(height: AppSpacingTokens.s12),
                Text(
                  AppStrings.noLoungesFound,
                  style: AppTypographyTokens.body(
                    color: colors.inkSecondary,
                    isArabic:
                        Localizations.localeOf(context).languageCode == "ar",
                  ),
                ),
              ],
            ),
          );
        }

        final lounges = _filterLounges(state.lounges);

        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadiusTokens.card),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: AppTextField(
                        hintText: 'search'.tr(),
                        prefixIcon: Icons.search_rounded,
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _LoungeFilterPill(
                          label: '${AppStrings.all} (${state.lounges.length})',
                          selected: _statusFilter == 'all',
                          onTap: () => setState(() => _statusFilter = 'all'),
                        ),
                        _LoungeFilterPill(
                          label: AppStrings.active,
                          selected: _statusFilter == 'active',
                          onTap: () => setState(() => _statusFilter = 'active'),
                        ),
                        _LoungeFilterPill(
                          label: AppStrings.pending,
                          selected: _statusFilter == 'pending',
                          onTap: () =>
                              setState(() => _statusFilter = 'pending'),
                        ),
                        _LoungeFilterPill(
                          label: AppStrings.inactive,
                          selected: _statusFilter == 'inactive',
                          onTap: () =>
                              setState(() => _statusFilter = 'inactive'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.border),
              if (lounges.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 44,
                    horizontal: 24,
                  ),
                  child: Text(
                    AppStrings.noResultsMatching.replaceFirst('"{}"', _query),
                    textAlign: TextAlign.center,
                    style: AppTypographyTokens.label(
                      color: colors.inkSecondary,
                      isArabic:
                          Localizations.localeOf(context).languageCode == "ar",
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 820;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!compact) _buildHeaderRow(colors),
                        for (var i = 0; i < lounges.length; i++) ...[
                          if (i > 0 || !compact)
                            Divider(height: 1, color: colors.border),
                          compact
                              ? _buildCompactRow(context, lounges[i], colors)
                              : _buildDesktopRow(context, lounges[i], colors),
                        ],
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderRow(AppColorTokens colors) {
    final style = AppTypographyTokens.caption(
      color: colors.inkMuted,
      isArabic: Localizations.localeOf(context).languageCode == "ar",
    ).copyWith(fontWeight: FontWeight.w600);
    return Container(
      color: colors.surfaceSubtle,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text(AppStrings.loungeName, style: style)),
          Expanded(
            flex: 3,
            child: Text(AppStrings.loungeOwnerAdmin, style: style),
          ),
          Expanded(flex: 2, child: Text(AppStrings.location, style: style)),
          Expanded(flex: 2, child: Text(AppStrings.status, style: style)),
          SizedBox(
            width: 96,
            child: Text(
              AppStrings.actions,
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopRow(
    BuildContext context,
    Lounge lounge,
    AppColorTokens colors,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    borderRadius: BorderRadius.circular(
                      AppRadiusTokens.control,
                    ),
                    border: Border.all(color: colors.accentBorder),
                  ),
                  child: Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: colors.accentInk,
                  ),
                ),
                const SizedBox(width: AppSpacingTokens.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lounge.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypographyTokens.body(
                          color: colors.ink,
                          isArabic:
                              Localizations.localeOf(context).languageCode ==
                              "ar",
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${lounge.availableRooms ?? 0} ${AppStrings.rooms} · ${AppStrings.pricedPerRoom}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypographyTokens.caption(
                          color: colors.inkMuted,
                          isArabic:
                              Localizations.localeOf(context).languageCode ==
                              "ar",
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lounge.ownerName ?? AppStrings.notAssigned,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypographyTokens.label(
                    color: colors.ink,
                    isArabic:
                        Localizations.localeOf(context).languageCode == "ar",
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  lounge.ownerEmail ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypographyTokens.caption(
                    color: colors.inkSecondary,
                    isArabic:
                        Localizations.localeOf(context).languageCode == "ar",
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              lounge.city ?? lounge.location ?? '-',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypographyTokens.label(
                color: colors.inkSecondary,
                isArabic: Localizations.localeOf(context).languageCode == "ar",
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _statusTag(lounge),
            ),
          ),
          SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: AppStrings.edit,
                  icon: Icon(Icons.edit_outlined, size: 18, color: colors.ink2),
                  onPressed: () => _showEditDialog(context, lounge),
                ),
                IconButton(
                  tooltip: AppStrings.delete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: colors.danger,
                  ),
                  onPressed: () =>
                      _confirmDelete(context, lounge.id, lounge.name),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactRow(
    BuildContext context,
    Lounge lounge,
    AppColorTokens colors,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lounge.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.body(
                        color: colors.ink,
                        isArabic:
                            Localizations.localeOf(context).languageCode ==
                            "ar",
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${lounge.ownerName ?? AppStrings.notAssigned} · ${lounge.city ?? lounge.location ?? '-'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyTokens.label(
                        color: colors.inkSecondary,
                        isArabic:
                            Localizations.localeOf(context).languageCode ==
                            "ar",
                      ),
                    ),
                  ],
                ),
              ),
              _statusTag(lounge),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${lounge.availableRooms ?? 0} ${AppStrings.rooms} · ${AppStrings.pricedPerRoom}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypographyTokens.caption(
                    color: colors.inkMuted,
                    isArabic:
                        Localizations.localeOf(context).languageCode == "ar",
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: AppStrings.edit,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: colors.ink2,
                    ),
                    onPressed: () => _showEditDialog(context, lounge),
                  ),
                  IconButton(
                    tooltip: AppStrings.delete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: colors.danger,
                    ),
                    onPressed: () =>
                        _confirmDelete(context, lounge.id, lounge.name),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusTag(Lounge lounge) {
    if (lounge.status == 'pending') {
      return KazmoTag(
        label: AppStrings.pending,
        tone: KazmoTone.warning,
        showDot: true,
      );
    }
    if (lounge.isOpen) {
      return KazmoTag(
        label: AppStrings.active,
        tone: KazmoTone.success,
        showDot: true,
      );
    }
    return KazmoTag(
      label: AppStrings.inactive,
      tone: KazmoTone.danger,
      showDot: true,
    );
  }

  void _showEditDialog(BuildContext context, Lounge lounge) {
    final cubit = context.read<LoungeCubit>();
    showDialog(
      context: context,
      builder: (diagContext) => BlocConsumer<LoungeCubit, LoungeState>(
        bloc: cubit,
        buildWhen: (a, b) => a.status != b.status,
        listenWhen: (a, b) =>
            a.status != b.status || a.errorMessage != b.errorMessage,
        listener: (context, state) {
          if (state.status == LoungeStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppStrings.actionFailed),
                backgroundColor: AppColorTokens.of(context).danger,
              ),
            );
          }
        },
        builder: (context, state) {
          EasyLocalization.of(context);
          return EditLoungeDialog(
            lounge: lounge,
            isLoading: state.status == LoungeStatus.loading,
            onSave: (updatedLounge) async {
              await cubit.updateLounge(updatedLounge);
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    String loungeId,
    String name,
  ) async {
    final cubit = context.read<LoungeCubit>();
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.deleteLounge,
      message: '${AppStrings.deleteLoungeWarning} ($name)',
      confirmText: AppStrings.delete,
      confirmColor: AppColorTokens.of(context).danger,
    );

    if (confirmed == true) {
      cubit.deleteLounge(loungeId);
    }
  }
}

class _LoungeFilterPill extends StatelessWidget {
  const _LoungeFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 38),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : colors.surfaceSubtle,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.accentBorder : colors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTypographyTokens.label(
            color: selected ? colors.accentInk : colors.inkSecondary,
            isArabic: Localizations.localeOf(context).languageCode == "ar",
          ).copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w600),
        ),
      ),
    );
  }
}
