import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_component_tokens.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_adaptive_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/art_core/widgets/data_table_widget.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:kazmo_dashboard/art_core/widgets/status_badge.dart';
import '../domain/entities/app_settings_entity.dart';
import '../domain/entities/support_ticket_entity.dart';
import 'support_cubit.dart';
import 'support_state.dart';
import 'widgets/create_support_ticket_dialog.dart';

class LoungeOwnerSupportScreen extends StatefulWidget {
  const LoungeOwnerSupportScreen({super.key});

  @override
  State<LoungeOwnerSupportScreen> createState() =>
      _LoungeOwnerSupportScreenState();
}

class _LoungeOwnerSupportScreenState extends State<LoungeOwnerSupportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SupportCubit>().loadAppSettings();
        context.read<SupportCubit>().loadTickets();
      }
    });
  }

  void _showCreateTicketDialog() {
    final cubit = context.read<SupportCubit>();
    showDialog<bool>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const CreateSupportTicketDialog(),
      ),
    );
  }

  String _localizedIssueType(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'technical':
        return AppStrings.ticketIssueTechnical;
      case 'billing':
        return AppStrings.ticketIssueBilling;
      case 'account':
        return AppStrings.ticketIssueAccount;
      case 'other':
        return AppStrings.ticketIssueOther;
      default:
        return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return DashboardLayout(
      title: AppStrings.supportAndHelp,
      activeRoute: 'Support',
      child: BlocConsumer<SupportCubit, SupportState>(
        listenWhen: (previous, current) =>
            previous.actionStatus != current.actionStatus &&
            (current.actionStatus == SupportStatus.success ||
                current.actionStatus == SupportStatus.failure),
        listener: (context, state) {
          final colors = AppColorTokens.of(context);
          if (state.actionStatus == SupportStatus.success &&
              state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage ?? ''),
                backgroundColor: colors.success,
              ),
            );
          } else if (state.actionStatus == SupportStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? AppStrings.error),
                backgroundColor: colors.danger,
              ),
            );
          }
        },
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.settings != current.settings ||
            previous.tickets != current.tickets,
        builder: (context, state) {
          final isLoading = state.status == SupportStatus.loading;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAdaptivePageHeader(
                title: AppStrings.supportAndHelp,
                subtitle: AppStrings.supportCenterSubtitle,
                primaryAction: Wrap(
                  spacing: AppSpacingTokens.s8,
                  runSpacing: AppSpacingTokens.s8,
                  children: [
                    AppButton(
                      text: AppStrings.refresh,
                      icon: Icons.refresh,
                      variant: AppButtonVariant.outlined,
                      onPressed: () {
                        context.read<SupportCubit>().loadAppSettings();
                        context.read<SupportCubit>().loadTickets();
                      },
                    ),
                    AppButton(
                      text: AppStrings.newSupportTicket,
                      icon: Icons.add_comment_outlined,
                      variant: AppButtonVariant.primary,
                      onPressed: _showCreateTicketDialog,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s24),

              // Direct Support Channels
              _buildSupportSettingsCard(state.settings),
              const SizedBox(height: AppSpacingTokens.s24),

              // User's Support Tickets
              AppText(
                AppStrings.supportTickets,
                style: AppTypographyTokens.title(
                  color: AppColorTokens.of(context).ink,
                  isArabic: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s12),

              if (isLoading)
                const TableShimmer(rows: 4, columns: 4)
              else if (state.tickets.isEmpty)
                _buildEmptyTicketsCard()
              else
                _buildTicketsTable(state.tickets),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSupportSettingsCard(AppSettingsEntity? settings) {
    final colors = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final whatsapp = settings?.whatsappPhone.trim() ?? '';
    final phone = settings?.supportPhone.trim() ?? '';
    final email = settings?.supportEmail.trim() ?? '';
    final configuredTiles = <Widget>[
      if (whatsapp.isNotEmpty)
        _buildContactTile(
          icon: Icons.chat_bubble_outline,
          color: colors.success,
          title: AppStrings.whatsappSupport,
          value: whatsapp,
        ),
      if (phone.isNotEmpty)
        _buildContactTile(
          icon: Icons.phone_outlined,
          color: colors.accent,
          title: AppStrings.phone,
          value: phone,
        ),
      if (email.isNotEmpty)
        _buildContactTile(
          icon: Icons.email_outlined,
          color: colors.warning,
          title: AppStrings.email,
          value: email,
        ),
    ];

    return Container(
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
          AppText(
            AppStrings.directSupportChannels,
            style: AppTypographyTokens.title(
              color: colors.ink,
              isArabic: isArabic,
            ),
          ),
          const SizedBox(height: AppSpacingTokens.s16),
          if (configuredTiles.isEmpty)
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: colors.inkSecondary,
                  size: AppComponentTokens.buttonIconSize,
                ),
                const SizedBox(width: AppSpacingTokens.s12),
                Expanded(
                  child: AppText(
                    AppStrings.noSupportChannelsConfigured,
                    style: AppTypographyTokens.body(
                      color: colors.inkSecondary,
                      isArabic: isArabic,
                    ),
                  ),
                ),
              ],
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = AppSpacingTokens.s12;
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final narrow =
                    constraints.maxWidth <
                    (2 * AppComponentTokens.tableCardWidth + gap) * scale;
                final width = narrow || configuredTiles.length == 1
                    ? constraints.maxWidth
                    : (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final tile in configuredTiles)
                      SizedBox(width: width, child: tile),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyTicketsCard() {
    final colors = AppColorTokens.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacingTokens.s32),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadiusTokens.cardBorderRadius,
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        children: [
          Icon(
            Icons.assignment_outlined,
            color: colors.inkMuted,
            size: AppSpacingTokens.s48,
          ),
          const SizedBox(height: AppSpacingTokens.s12),
          AppText.body(AppStrings.noTicketsFound, color: colors.inkSecondary),
        ],
      ),
    );
  }

  Widget _buildTicketsTable(List<SupportTicketEntity> tickets) {
    final colors = AppColorTokens.of(context);
    final locale = context.locale.languageCode;
    return DataTableWidget(
      columns: [
        AppStrings.nameAndDetails,
        AppStrings.issueType,
        AppStrings.status,
        AppStrings.date,
      ],
      mobileCardBuilder: (context, index) {
        final ticket = tickets[index];
        final createdAt = ticket.createdAt;
        final dateStr = createdAt != null
            ? DateFormat('yyyy-MM-dd hh:mm a', locale).format(createdAt)
            : AppStrings.notAvailable;
        return Container(
          padding: const EdgeInsets.all(AppSpacingTokens.s16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            border: Border.all(color: colors.border),
            boxShadow: colors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      ticket.userName,
                      style: AppTypographyTokens.bodyStrong(
                        color: colors.ink,
                        isArabic:
                            Directionality.of(context) == TextDirection.rtl,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _getStatusBadge(ticket.status),
                ],
              ),
              const SizedBox(height: AppSpacingTokens.s8),
              Text(
                ticket.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypographyTokens.body(
                  color: colors.inkSecondary,
                  isArabic: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s12),
              Wrap(
                spacing: AppSpacingTokens.s8,
                runSpacing: AppSpacingTokens.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacingTokens.s8,
                      vertical: AppSpacingTokens.s4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceSunken,
                      borderRadius: AppRadiusTokens.controlBorderRadius,
                    ),
                    child: Text(
                      _localizedIssueType(ticket.issueType),
                      style: AppTypographyTokens.label(
                        color: colors.ink,
                        isArabic:
                            Directionality.of(context) == TextDirection.rtl,
                      ),
                    ),
                  ),
                  Text(
                    dateStr,
                    style: AppTypographyTokens.label(
                      color: colors.inkMuted,
                      isArabic: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      rows: tickets.map((ticket) {
        final createdAt = ticket.createdAt;
        final dateStr = createdAt != null
            ? DateFormat('yyyy-MM-dd hh:mm a', locale).format(createdAt)
            : AppStrings.notAvailable;
        return DataRow(
          cells: [
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ticket.userName,
                    style: AppTypographyTokens.bodyStrong(
                      color: colors.ink,
                      isArabic: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                  const SizedBox(height: AppSpacingTokens.s4),
                  Text(
                    ticket.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypographyTokens.label(
                      color: colors.inkSecondary,
                      isArabic: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ),
            DataCell(
              Text(
                _localizedIssueType(ticket.issueType),
                style: AppTypographyTokens.body(
                  color: colors.ink,
                  isArabic: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
            DataCell(_getStatusBadge(ticket.status)),
            DataCell(
              Text(
                dateStr,
                style: AppTypographyTokens.label(
                  color: colors.inkSecondary,
                  isArabic: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildContactTile({
    required IconData icon,
    required Color color,
    required String title,
    required String? value,
  }) {
    final colors = AppColorTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacingTokens.s12),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: AppRadiusTokens.controlBorderRadius,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacingTokens.s8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: AppRadiusTokens.controlBorderRadius,
            ),
            child: Icon(
              icon,
              color: color,
              size: AppComponentTokens.buttonIconSize,
            ),
          ),
          const SizedBox(width: AppSpacingTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: AppTypographyTokens.label(
                    color: colors.inkSecondary,
                    isArabic: Directionality.of(context) == TextDirection.rtl,
                  ),
                ),
                const SizedBox(height: AppSpacingTokens.s4),
                if (value != null && value.trim().isNotEmpty)
                  SelectableText(
                    value,
                    textDirection: TextDirection.ltr,
                    style: AppTypographyTokens.bodyStrong(
                      color: colors.ink,
                      isArabic: Directionality.of(context) == TextDirection.rtl,
                    ),
                  )
                else
                  AppText(AppStrings.notAvailable, color: colors.ink2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getStatusBadge(String status) {
    switch (status.toLowerCase()) {
      case 'open':
      case 'new':
        return StatusBadge.info(AppStrings.open);
      case 'in_progress':
        return StatusBadge.warning(AppStrings.inProgress);
      case 'resolved':
      case 'closed':
        return StatusBadge.success(AppStrings.ticketStatusResolved);
      default:
        return StatusBadge.secondary(status);
    }
  }
}
