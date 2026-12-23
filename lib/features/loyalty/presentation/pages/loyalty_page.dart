import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../art_core/app_strings.dart';
import '../../../../art_core/theme/app_color_tokens.dart';
import '../../../../art_core/theme/app_radius_tokens.dart';
import '../../../../art_core/widgets/app_button.dart';
import '../../../../art_core/widgets/app_text.dart';
import '../../../../art_core/widgets/kazmo/kazmo_page_header.dart';
import '../../../marketing/domain/entities/redemption_option_entity.dart';
import '../cubit/loyalty_cubit.dart';
import '../cubit/loyalty_state.dart';
import '../widgets/loyalty_filters_bar.dart';
import '../widgets/loyalty_stats_tab.dart';
import '../widgets/referrals_tab.dart';
import '../widgets/tasks_tab.dart';
import '../widgets/levels_tab.dart';
import '../widgets/loyalty_data_table.dart';
import '../widgets/redemption_option_dialog.dart';

class LoyaltyPage extends StatefulWidget {
  const LoyaltyPage({super.key});

  @override
  State<LoyaltyPage> createState() => _LoyaltyPageState();
}

class _LoyaltyPageState extends State<LoyaltyPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        context.read<LoyaltyCubit>().changeTab(_tabController.index);
      }
    });

    context.read<LoyaltyCubit>().loadLoyaltyData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showOptionDialog(
    BuildContext context,
    LoyaltyCubit cubit, {
    RedemptionOptionEntity? option,
  }) {
    showDialog(
      context: context,
      builder: (diagContext) => RedemptionOptionDialog(
        option: option,
        onSave: (newOption) {
          if (option == null) {
            cubit.createOption(newOption);
          } else {
            cubit.updateOption(newOption.id, {
              'title_ar': newOption.titleAr,
              'title_en': newOption.titleEn,
              'description_ar': newOption.descriptionAr,
              'description_en': newOption.descriptionEn,
              'points_cost': newOption.pointsCost,
              'reward_type': newOption.rewardType,
              'reward_value': newOption.rewardValue,
            });
          }
        },
      ),
    );
  }

  Widget _sectionUnavailable(LoyaltyCubit cubit) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('dashboard_data_unavailable'.tr(), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppButton(
            text: AppStrings.retry,
            onPressed: () => cubit.loadLoyaltyData(),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final loyaltyCubit = context.read<LoyaltyCubit>();

    return Padding(
      padding: EdgeInsets.all(24.r),
      child: NestedScrollView(
        headerSliverBuilder: (context, scrolled) => [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KazmoPageHeader(
                  title: AppStrings.loyaltySystemAndReferrals,
                  accentColor: AppColorTokens.of(context).warning,
                  actions: [
                    AppButton(
                      text: AppStrings.refresh,
                      icon: Icons.refresh_rounded,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => loyaltyCubit.loadLoyaltyData(),
                    ),
                    AppButton(
                      text: AppStrings.addReward,
                      onPressed: () => _showOptionDialog(context, loyaltyCubit),
                      icon: Icons.add_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Filters Bar
                const LoyaltyFiltersBar(),
                const SizedBox(height: 16),

                // Custom Styled Segmented TabBar
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColorTokens.of(context).surfaceSubtle,
                    borderRadius: BorderRadius.circular(
                      AppRadiusTokens.control,
                    ),
                    border: Border.all(
                      color: AppColorTokens.of(context).border,
                    ),
                  ),
                  child: TabBar(
                    isScrollable: MediaQuery.sizeOf(context).width < 900,
                    controller: _tabController,
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: AppColorTokens.of(context).surface,
                      borderRadius: BorderRadius.circular(
                        AppRadiusTokens.control - 2,
                      ),
                      border: Border.all(
                        color: AppColorTokens.of(context).accentBorder,
                      ),
                    ),
                    labelColor: AppColorTokens.of(context).accentInk,
                    unselectedLabelColor: AppColorTokens.of(context).ink2,
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: [
                      Tab(
                        text: AppStrings.loyaltyStatsTab,
                        icon: Icon(Icons.insights_rounded),
                      ),
                      Tab(
                        text: AppStrings.referralsTab,
                        icon: Icon(Icons.people_alt_outlined),
                      ),
                      Tab(
                        text: AppStrings.tasksTab,
                        icon: Icon(Icons.assignment_turned_in_outlined),
                      ),
                      Tab(
                        text: AppStrings.levelsTab,
                        icon: Icon(Icons.workspace_premium_outlined),
                      ),
                      Tab(
                        text: AppStrings.redemptionsTab,
                        icon: Icon(Icons.card_giftcard_outlined),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ],
        body: BlocBuilder<LoyaltyCubit, LoyaltyState>(
          builder: (context, state) {
            if (state.status == LoyaltyStatus.loading && state.stats == null) {
              return Center(
                child: CircularProgressIndicator(
                  color: AppColorTokens.of(context).accentInk,
                ),
              );
            }

            if (state.status == LoyaltyStatus.failure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText.body(
                      state.errorMessage ?? AppStrings.error,
                      color: AppColorTokens.of(context).danger,
                      fontSize: 16.sp,
                    ),
                    SizedBox(height: 16.h),
                    AppButton(
                      text: AppStrings.retry,
                      onPressed: () => loyaltyCubit.loadLoyaltyData(),
                    ),
                  ],
                ),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                // Tab 0: Stats
                state.sectionErrors.containsKey('stats')
                    ? _sectionUnavailable(loyaltyCubit)
                    : state.stats != null
                    ? LoyaltyStatsTab(stats: state.stats!)
                    : _sectionUnavailable(loyaltyCubit),

                // Tab 1: Referrals
                state.sectionErrors.containsKey('referrals')
                    ? _sectionUnavailable(loyaltyCubit)
                    : ReferralsTab(referrals: state.referrals),

                // Tab 2: Tasks
                state.sectionErrors.containsKey('tasks')
                    ? _sectionUnavailable(loyaltyCubit)
                    : TasksTab(tasks: state.tasks, cubit: loyaltyCubit),

                // Tab 3: Levels
                state.sectionErrors.containsKey('levels')
                    ? _sectionUnavailable(loyaltyCubit)
                    : LevelsTab(levels: state.levels, cubit: loyaltyCubit),

                // Tab 4: Redemption Options
                state.sectionErrors.containsKey('options')
                    ? _sectionUnavailable(loyaltyCubit)
                    : LoyaltyDataTable(
                        options: state.options,
                        cubit: loyaltyCubit,
                        onEdit: (opt) => _showOptionDialog(
                          context,
                          loyaltyCubit,
                          option: opt,
                        ),
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}
