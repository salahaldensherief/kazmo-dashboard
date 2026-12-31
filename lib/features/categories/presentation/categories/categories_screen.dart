import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/layouts/dashboard_layout.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/kazmo/kazmo_page_header.dart';
import 'package:kazmo_dashboard/art_core/widgets/shimmer_loading.dart';
import 'package:kazmo_dashboard/core/responsive/responsive.dart';
import '../../domain/entities/activity_type_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/city_entity.dart';
import 'category_cubit.dart';
import 'category_state.dart';
import 'widgets/activity_type_dialog.dart';
import 'widgets/category_card.dart';
import 'widgets/category_dialog.dart';
import 'widgets/city_dialog.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_handleTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CategoryCubit>().loadCategories();
      }
    });
  }

  void _handleTabChanged() {
    if (mounted && !_tabController.indexIsChanging) setState(() {});
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _showCategoryDialog(
    BuildContext context,
    CategoryCubit cubit, {
    CategoryEntity? category,
  }) {
    showDialog(
      context: context,
      builder: (diagContext) => CategoryDialog(
        category: category,
        onSave: (value) {
          if (category == null) {
            cubit.addCategory(value);
          } else {
            cubit.updateCategory(value);
          }
        },
      ),
    );
  }

  void _showActivityDialog(
    BuildContext context,
    CategoryCubit cubit, {
    ActivityTypeEntity? activity,
  }) {
    showDialog(
      context: context,
      builder: (diagContext) => ActivityTypeDialog(
        activity: activity,
        onSave: cubit.saveActivityType,
      ),
    );
  }

  void _showCityDialog(
    BuildContext context,
    CategoryCubit cubit, {
    CityEntity? city,
  }) {
    showDialog(
      context: context,
      builder: (diagContext) => CityDialog(
        city: city,
        onSave: (newCity) {
          if (city == null) {
            cubit.addCity(newCity);
          } else {
            cubit.updateCity(newCity);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final categoryCubit = context.read<CategoryCubit>();

    return DashboardLayout(
      title: AppStrings.categories,
      activeRoute: 'Categories',
      isScrollable: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KazmoPageHeader(
            title: AppStrings.categories,
            subtitle: AppStrings.manageRoomsDesc,
            actions: [
              AppButton(
                text: _tabController.index == 0
                    ? AppStrings.addCategory
                    : _tabController.index == 1
                    ? AppStrings.addNewActivity
                    : AppStrings.addCity,
                onPressed: () {
                  if (_tabController.index == 0) {
                    _showCategoryDialog(context, categoryCubit);
                  } else if (_tabController.index == 1) {
                    _showActivityDialog(context, categoryCubit);
                  } else {
                    _showCityDialog(context, categoryCubit);
                  }
                },
                icon: Icons.add_rounded,
              ),
            ],
          ),
          const SizedBox(height: 18),
          BlocBuilder<CategoryCubit, CategoryState>(
            buildWhen: (prev, curr) =>
                prev.categories.length != curr.categories.length ||
                prev.activityTypes.length != curr.activityTypes.length ||
                prev.cities.length != curr.cities.length,
            builder: (context, state) {
              final colors = AppColorTokens.of(context);
              return Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppRadiusTokens.control),
                  border: Border.all(color: colors.border),
                ),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: AppColorTokens.of(context).surface.withAlpha(0),
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(
                      AppRadiusTokens.control - 2,
                    ),
                    border: Border.all(color: colors.accentBorder),
                  ),
                  labelColor: colors.accentInk,
                  unselectedLabelColor: colors.ink2,
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  tabs: [
                    Tab(
                      text:
                          '${AppStrings.categories} (${state.categories.length})',
                    ),
                    Tab(
                      text:
                          '${AppStrings.roomActivities} (${state.activityTypes.length})',
                    ),
                    Tab(text: '${AppStrings.cities} (${state.cities.length})'),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCategoryDefinitionsGrid(context, categoryCubit),
                _buildActivityTypesGrid(context, categoryCubit),
                _buildCitiesList(context, categoryCubit),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDefinitionsGrid(
    BuildContext context,
    CategoryCubit categoryCubit,
  ) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        if (state.status.isLoading) {
          return const GridShimmer(itemCount: 6, aspectRatio: 2.5);
        }
        if (state.status.isFailure) {
          return Center(
            child: Text(
              state.errorMessage ?? 'Error',
              style: TextStyle(color: AppColorTokens.of(context).danger),
            ),
          );
        }
        if (state.categories.isEmpty) {
          return Center(
            child: Text(
              AppStrings.noCategoriesFound,
              style: TextStyle(color: AppColorTokens.of(context).ink2),
            ),
          );
        }

        final crossAxisCount = Responsive.isMobile(context)
            ? 1
            : (Responsive.isTablet(context) ? 2 : 3);

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16.r,
            mainAxisSpacing: 16.r,
            mainAxisExtent: 100.h,
          ),
          itemCount: state.categories.length,
          itemBuilder: (context, index) {
            final category = state.categories[index];
            return CategoryCard(
              category: category,
              onEdit: () => _showCategoryDialog(
                context,
                categoryCubit,
                category: category,
              ),
              onDelete: () =>
                  _confirmCategoryDelete(context, categoryCubit, category),
            );
          },
        );
      },
    );
  }

  Widget _buildActivityTypesGrid(
    BuildContext context,
    CategoryCubit categoryCubit,
  ) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        if (state.status.isLoading) {
          return const GridShimmer(itemCount: 6, aspectRatio: 2.5);
        }
        if (state.status.isFailure) {
          return Center(
            child: Text(
              state.errorMessage ?? 'Error',
              style: TextStyle(color: AppColorTokens.of(context).danger),
            ),
          );
        }
        if (state.activityTypes.isEmpty) {
          return Center(
            child: Text(
              AppStrings.noCategoriesFound,
              style: TextStyle(color: AppColorTokens.of(context).ink2),
            ),
          );
        }

        final crossAxisCount = Responsive.isMobile(context)
            ? 1
            : (Responsive.isTablet(context) ? 2 : 3);

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16.r,
            mainAxisSpacing: 16.r,
            mainAxisExtent: 120.h,
          ),
          itemCount: state.activityTypes.length,
          itemBuilder: (context, index) {
            final activity = state.activityTypes[index];
            final coverUrl = activity.imageUrl?.trim();
            return Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColorTokens.of(context).surface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColorTokens.of(context).border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: coverUrl != null && coverUrl.isNotEmpty
                        ? Image.network(
                            coverUrl,
                            width: 52.r,
                            height: 52.r,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 52.r,
                              height: 52.r,
                              decoration: BoxDecoration(
                                color: AppColorTokens.of(
                                  context,
                                ).accentInk.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.sports_esports_outlined,
                                color: AppColorTokens.of(context).accentInk,
                              ),
                            ),
                          )
                        : Container(
                            width: 52.r,
                            height: 52.r,
                            decoration: BoxDecoration(
                              color: AppColorTokens.of(
                                context,
                              ).accentInk.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.sports_esports_outlined,
                              color: AppColorTokens.of(context).accentInk,
                            ),
                          ),
                  ),
                  SizedBox(width: AppSpacingTokens.s12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          activity.label,
                          style: TextStyle(
                            color: AppColorTokens.of(context).ink,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: AppSpacingTokens.s4.h),
                        Text(
                          activity.name,
                          style: TextStyle(
                            color: AppColorTokens.of(context).ink2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: AppSpacingTokens.s4.h),
                        Text(
                          '${activity.category} • ${activity.pricingModel}',
                          style: TextStyle(
                            color: AppColorTokens.of(context).inkMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.edit,
                    icon: Icon(
                      Icons.edit_outlined,
                      color: AppColorTokens.of(context).ink2,
                    ),
                    onPressed: () => _showActivityDialog(
                      context,
                      categoryCubit,
                      activity: activity,
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.delete,
                    icon: Icon(
                      Icons.delete_outline,
                      color: AppColorTokens.of(context).danger,
                    ),
                    onPressed: () => _confirmActivityDelete(
                      context,
                      categoryCubit,
                      activity,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCitiesList(BuildContext context, CategoryCubit cubit) {
    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, state) {
        if (state.status.isLoading) return const TableShimmer(columns: 1);
        if (state.cities.isEmpty) {
          return Center(
            child: Text(
              AppStrings.noCitiesFound,
              style: TextStyle(color: AppColorTokens.of(context).ink2),
            ),
          );
        }

        return ListView.separated(
          itemCount: state.cities.length,
          separatorBuilder: (_, _) =>
              Divider(color: AppColorTokens.of(context).border),
          itemBuilder: (context, index) {
            final city = state.cities[index];
            return ListTile(
              title: Text(
                city.nameEn,
                style: TextStyle(color: AppColorTokens.of(context).ink),
              ),
              subtitle: Text(
                city.nameAr,
                style: TextStyle(color: AppColorTokens.of(context).ink2),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: city.isActive,
                    onChanged: (val) =>
                        cubit.updateCity(city.copyWith(isActive: val)),
                    activeThumbColor: AppColorTokens.of(context).success,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      color: AppColorTokens.of(context).ink2,
                    ),
                    onPressed: () =>
                        _showCityDialog(context, cubit, city: city),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete,
                      color: AppColorTokens.of(context).danger,
                    ),
                    onPressed: () => _confirmCityDelete(context, cubit, city),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmCategoryDelete(
    BuildContext context,
    CategoryCubit cubit,
    CategoryEntity category,
  ) {
    showDialog(
      context: context,
      builder: (diagContext) => AppDialog(
        title: AppStrings.deleteConfirmation,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(diagContext),
          ),
          AppButton(
            text: AppStrings.delete,
            variant: AppButtonVariant.danger,
            onPressed: () {
              cubit.deleteCategory(category.id);
              Navigator.pop(diagContext);
            },
          ),
        ],
        child: Text(
          '${AppStrings.deleteWarning} "${category.nameEn}"?',
          style: TextStyle(color: AppColorTokens.of(context).ink2),
        ),
      ),
    );
  }

  void _confirmActivityDelete(
    BuildContext context,
    CategoryCubit cubit,
    ActivityTypeEntity activity,
  ) {
    showDialog(
      context: context,
      builder: (diagContext) => AppDialog(
        title: AppStrings.deleteConfirmation,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(diagContext),
          ),
          AppButton(
            text: AppStrings.delete,
            variant: AppButtonVariant.danger,
            onPressed: () {
              cubit.deleteActivityType(activity.id);
              Navigator.pop(diagContext);
            },
          ),
        ],
        child: Text(
          '${AppStrings.deleteWarning} "${activity.label}"?',
          style: TextStyle(color: AppColorTokens.of(context).ink2),
        ),
      ),
    );
  }

  void _confirmCityDelete(
    BuildContext context,
    CategoryCubit cubit,
    CityEntity city,
  ) {
    showDialog(
      context: context,
      builder: (diagContext) => AppDialog(
        title: AppStrings.deleteCity,
        actions: [
          AppButton(
            text: AppStrings.cancel,
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.pop(diagContext),
          ),
          AppButton(
            text: AppStrings.delete,
            variant: AppButtonVariant.danger,
            onPressed: () {
              cubit.deleteCity(city.id);
              Navigator.pop(diagContext);
            },
          ),
        ],
        child: Text('${AppStrings.deleteCityWarning} "${city.nameEn}"?'),
      ),
    );
  }
}
