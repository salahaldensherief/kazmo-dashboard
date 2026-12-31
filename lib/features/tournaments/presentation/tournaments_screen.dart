import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../art_core/app_strings.dart';
import '../../../art_core/layouts/dashboard_layout.dart';
import '../../../art_core/theme/app_color_tokens.dart';
import '../../../art_core/widgets/app_button.dart';
import '../../../art_core/widgets/app_dialog.dart';
import '../../../art_core/widgets/app_text_field.dart';
import '../../../core/router/router_keys.dart';
import '../../auth/presentation/login/login_cubit.dart';
import '../domain/entities/tournament_entity.dart';
import 'tournament_cubit.dart';
import 'tournament_matches_cubit.dart';
import 'tournament_matches_state.dart';
import 'tournament_participants_cubit.dart';
import 'tournament_participants_state.dart';
import 'tournament_state.dart';
import 'widgets/tournament_form_dialog.dart';
import 'widgets/tournament_header_bar.dart';
import 'widgets/tournament_prizes_dialog.dart';
import 'widgets/tournament_selector_bar.dart';
import 'widgets/tournament_tab_bar_view.dart';

class TournamentsScreen extends StatefulWidget {
  const TournamentsScreen({super.key});

  @override
  State<TournamentsScreen> createState() => _TournamentsScreenState();
}

class _TournamentsScreenState extends State<TournamentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<TournamentCubit>().setTab(_tabController.index);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshTournaments();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refreshTournaments({bool requestLocation = true}) {
    final loungeId =
        context.read<LoginCubit>().state.userLounge?.id ??
        context.read<LoginCubit>().state.user?.loungeId;
    context.read<TournamentCubit>().loadTournaments(
      loungeId: loungeId,
      requestLocation: requestLocation,
    );
  }

  void _openCreateDialog() {
    final activeLoungeId =
        context.read<LoginCubit>().state.userLounge?.id ??
        context.read<LoginCubit>().state.user?.loungeId;
    showDialog(
      context: context,
      builder: (ctx) => TournamentFormDialog(
        loungeId: activeLoungeId,
        onSubmit: (entity, bytes, name) => context
            .read<TournamentCubit>()
            .createTournament(entity, bannerBytes: bytes, bannerName: name),
      ),
    );
  }

  void _openEditDialog(TournamentEntity tournament) {
    if (!tournament.canEditDetails) return;
    showDialog(
      context: context,
      builder: (ctx) => TournamentFormDialog(
        tournament: tournament,
        onSubmit: (entity, bytes, name) => context
            .read<TournamentCubit>()
            .updateTournament(entity, bannerBytes: bytes, bannerName: name),
      ),
    );
  }

  void _openPrizesDialog(TournamentEntity tournament) {
    if (!tournament.canManagePrizes) return;
    showDialog(
      context: context,
      builder: (ctx) => TournamentPrizesDialog(
        tournament: tournament,
        onSave: (prizes) {
          context.read<TournamentCubit>().saveTournamentPrizes(
            tournament.id,
            prizes,
          );
        },
      ),
    );
  }

  void _confirmCancel(TournamentEntity tournament) async {
    var reason = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AppDialog(
        title: AppStrings.cancelTournament,
        width: 440.w,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          SizedBox(width: 12.w),
          AppButton(
            text: AppStrings.cancelTournament,
            variant: AppButtonVariant.danger,
            onPressed: () {
              if (reason.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppStrings.cancelTournament} "${tournament.title}"؟',
              style: TextStyle(color: AppColorTokens.of(context).ink2, fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            AppTextField(
              onChanged: (value) => reason = value,
              hintText: AppStrings.reasonOrNote,
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      context.read<TournamentCubit>().cancelTournament(
        tournament.id,
        reason.trim(),
      );
    }
  }

  Future<void> _confirmDeleteDraft(TournamentEntity tournament) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: AppStrings.deleteDraft,
      message: '${AppStrings.deleteWarning} "${tournament.title}"؟',
      confirmText: AppStrings.deleteDraft,
      cancelText: AppStrings.cancel,
      confirmColor: AppColorTokens.of(context).danger,
    );

    if (confirmed == true && mounted) {
      context.read<TournamentCubit>().deleteDraftTournament(tournament.id);
    }
  }

  Future<void> _confirmAwardPrizes(TournamentEntity tournament) async {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AppDialog(
        title: AppStrings.confirmAwardPrizesTitle,
        width: 440.w,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          SizedBox(width: 12.w),
          AppButton(
            text: AppStrings.awardTournamentPrizes,
            variant: AppButtonVariant.success,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
        child: Text(
          AppStrings.confirmAwardPrizesBody(
            tournament.localizedTitle(isArabic),
          ),
          style: TextStyle(
            color: AppColorTokens.of(context).ink2,
            fontSize: 14.sp,
          ),
        ),
      ),
    );

    if (confirmed == true && mounted) {
      context.read<TournamentCubit>().awardPrizes(tournament.id);
    }
  }

  void _onSelectTournament(TournamentEntity found) {
    context.read<TournamentCubit>().selectTournament(found);
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<TournamentCubit, TournamentState>(
          listenWhen: (previous, current) =>
              current.selectedTournament != null &&
              (previous.selectedTournament?.id !=
                      current.selectedTournament?.id ||
                  (previous.status == TournamentCubitStatus.loading &&
                      current.status == TournamentCubitStatus.success)),
          listener: (context, state) {
            final selected = state.selectedTournament;
            if (selected == null) return;
            final id = selected.id;
            context.read<TournamentParticipantsCubit>().loadParticipants(id);
            context.read<TournamentMatchesCubit>().loadMatches(id);
            context.read<TournamentMatchesCubit>().startWatchingDisputes(id);
          },
        ),
        BlocListener<TournamentMatchesCubit, TournamentMatchesState>(
          listenWhen: (previous, current) =>
              (current.status == TournamentMatchesStatus.actionSuccess &&
                  previous.status != current.status) ||
              (current.status == TournamentMatchesStatus.failure &&
                  (previous.status != current.status ||
                      previous.errorMessage != current.errorMessage)),
          listener: (context, state) {
            if (state.status == TournamentMatchesStatus.actionSuccess) {
              _refreshTournaments(requestLocation: false);
              return;
            }
            final errorMessage = state.errorMessage;
            if (errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(errorMessage),
                  backgroundColor: AppColorTokens.of(context).danger,
                ),
              );
            }
          },
        ),
      ],
      child: BlocConsumer<TournamentCubit, TournamentState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          final successMessage = state.successMessage;
          final errorMessage = state.errorMessage;
          if (state.status == TournamentCubitStatus.actionSuccess &&
              successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(successMessage),
                backgroundColor: AppColorTokens.of(context).success,
              ),
            );
          } else if (state.status == TournamentCubitStatus.failure &&
              errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: AppColorTokens.of(context).danger,
              ),
            );
          }
        },
        buildWhen: (prev, curr) =>
            prev.tournaments != curr.tournaments ||
            prev.selectedTournament != curr.selectedTournament ||
            prev.participants != curr.participants ||
            prev.matches != curr.matches ||
            prev.disputedMatches != curr.disputedMatches ||
            prev.auditLogs != curr.auditLogs ||
            prev.status != curr.status,
        builder: (context, state) {
          final selected = state.selectedTournament;
          final disputedCount = state.disputedMatches.length;
          final isSuperAdmin =
              context.read<LoginCubit>().state.user?.isSuperAdmin ?? false;
          final tokens = AppColorTokens.of(context);

          return DashboardLayout(
            title: AppStrings.tournaments,
            activeRoute: isSuperAdmin
                ? RouterKeys.superAdminTournaments
                : RouterKeys.loungeAdminTournaments,
            isScrollable: false,
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TournamentHeaderBar(
                        onRefresh: _refreshTournaments,
                        onCreate: _openCreateDialog,
                      ),
                      SizedBox(height: 12.h),
                      if (state.status == TournamentCubitStatus.loading) ...[
                        LinearProgressIndicator(
                          color: tokens.accentInk,
                          backgroundColor: tokens.surfaceSubtle,
                        ),
                        SizedBox(height: 12.h),
                      ],
                      TournamentSelectorBar(
                        tournaments: state.tournaments,
                        selected: selected,
                        onSelect: _onSelectTournament,
                        onManagePrizes: () {
                          if (selected != null) _openPrizesDialog(selected);
                        },
                        onPublish: () {
                          if (selected != null) {
                            context.read<TournamentCubit>().publishTournament(
                              selected.id,
                            );
                          }
                        },
                        onDeleteDraft: () {
                          if (selected != null) _confirmDeleteDraft(selected);
                        },
                        onCancel: () {
                          if (selected != null) _confirmCancel(selected);
                        },
                        onAwardPrizes: () {
                          if (selected != null) _confirmAwardPrizes(selected);
                        },
                        onComplete: () {
                          if (selected != null) {
                            context.read<TournamentCubit>().completeTournament(
                              selected.id,
                            );
                          }
                        },
                      ),
                      if (state.tournaments.isNotEmpty) SizedBox(height: 12.h),
                      TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        indicatorColor: tokens.accentInk,
                        labelColor: tokens.accentInk,
                        unselectedLabelColor: tokens.ink2,
                        tabs: [
                          Tab(text: AppStrings.tournaments),
                          Tab(
                            child:
                                BlocSelector<
                                  TournamentParticipantsCubit,
                                  TournamentParticipantsState,
                                  int
                                >(
                                  selector: (state) =>
                                      state.participants.length,
                                  builder: (context, count) =>
                                      Text('${AppStrings.users} ($count)'),
                                ),
                          ),
                          Tab(text: AppStrings.drawBracket),
                          Tab(
                            child: Row(
                              children: [
                                Text(AppStrings.disputesRoom),
                                if (disputedCount > 0) ...[
                                  SizedBox(width: 6.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6.w,
                                      vertical: 2.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tokens.danger,
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Text(
                                      '$disputedCount',
                                      style: TextStyle(
                                        color: tokens.onAccent,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Tab(
                            text:
                                '${AppStrings.auditTrail} (${state.auditLogs.length})',
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                    ],
                  ),
                ),
              ],
              body: TournamentTabBarView(
                tabController: _tabController,
                state: state,
                selected: selected,
                onEdit: _openEditDialog,
              ),
            ),
          );
        },
      ),
    );
  }
}
