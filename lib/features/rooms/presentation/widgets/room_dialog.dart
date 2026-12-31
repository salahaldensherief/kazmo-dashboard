import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/core/responsive/app_breakpoints.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_dialog.dart';
import 'package:flutter/material.dart';
import '../../../audit/presentation/widgets/audit_timeline.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'room_status_confirmation.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_multi_image_picker.dart';
import 'package:kazmo_dashboard/art_core/widgets/custom_dropdown.dart';
import 'package:kazmo_dashboard/core/di/di.dart';
import 'package:kazmo_dashboard/core/services/storage_service.dart';
import 'package:uuid/uuid.dart';
import '../../../categories/presentation/categories/category_cubit.dart';
import '../../domain/entities/room_entity.dart';
import '../../domain/entities/room_space_type.dart';
import '../cubit/room_cubit.dart';
import '../cubit/room_state.dart';
import 'room_basic_info_form.dart';
import 'room_features_section.dart';
import 'room_open_time_section.dart';
import 'room_specs_form.dart';
import 'room_activity_selector.dart';
import 'room_resource_type.dart';
import 'room_activity_pricing_dialog.dart';
import '../cubit/room_activity_pricing_cubit.dart';
import '../../domain/repositories/room_repository.dart';
import 'package:flutter/foundation.dart';
import '../../../permissions/presentation/cubit/permissions_cubit.dart';
import '../../../auth/presentation/login/login_cubit.dart';
import '../../../categories/presentation/categories/widgets/activity_type_dialog.dart';
import '../../../categories/domain/entities/activity_type_entity.dart';

class RoomDialog extends StatefulWidget {
  final String loungeId;
  final bool Function()? canSubmit;
  final RoomEntity? room;
  final CategoryCubit categoryCubit;
  final Future<bool> Function(RoomEntity)? onSave;

  const RoomDialog({
    super.key,
    required this.loungeId,
    this.canSubmit,
    required this.categoryCubit,
    this.room,
    this.onSave,
  });

  @override
  State<RoomDialog> createState() => _RoomDialogState();
}

class _RoomDialogState extends State<RoomDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameArController;
  late TextEditingController _nameEnController;
  late TextEditingController _descriptionArController;
  late TextEditingController _descriptionEnController;
  late TextEditingController _hourlyRateSingleController;
  late TextEditingController _hourlyRateMultiController;
  late TextEditingController _maxCapacityController;
  late TextEditingController _controllersController;
  late TextEditingController _screenSizeController;
  late TextEditingController _extraPriceController;
  late TextEditingController _openTimeSurchargePercentController;
  late TextEditingController _openTimeCustomRateController;
  late TextEditingController _openTimeMinMinutesController;

  final List<String> _selectedActivityIds = [];
  final List<String> _featuresAr = [];
  final List<String> _featuresEn = [];

  RoomStatusEnum _selectedStatus = RoomStatusEnum.available;
  String? _selectedSpaceTypeId;
  bool _openTimeEnabled = true;
  String _openTimePricingMode = 'same_hourly';
  int _openTimeRoundingMinutes = 15;
  List<SelectedImage> _roomImages = [];
  bool _isUploading = false;

  RoomSpaceType? _spaceTypeFor(List<RoomSpaceType> types) {
    if (_selectedSpaceTypeId != null) {
      return types.where((type) => type.id == _selectedSpaceTypeId).firstOrNull;
    }
    final existing = widget.room;
    if (existing != null) {
      return types
          .where(
            (type) => type.categoryKey == roomSpaceTypeKey(existing.spaceType),
          )
          .firstOrNull;
    }
    return types.firstOrNull;
  }

  Future<void> _editActivity([ActivityTypeEntity? activity]) =>
      showDialog<void>(
        context: context,
        builder: (_) => ActivityTypeDialog(
          activity: activity,
          loungeId: widget.loungeId,
          onSave: (value) async {
            if (widget.canSubmit?.call() == false) return null;
            return widget.categoryCubit.saveActivityType(value);
          },
        ),
      );

  @override
  void initState() {
    super.initState();
    final r = widget.room;
    _nameArController = TextEditingController(text: r?.nameAr);
    _nameEnController = TextEditingController(text: r?.nameEn);
    _descriptionArController = TextEditingController(text: r?.descriptionAr);
    _descriptionEnController = TextEditingController(text: r?.descriptionEn);
    _hourlyRateSingleController = TextEditingController(
      text: r?.hourlyRateSingle.toString() ?? '0.0',
    );
    _hourlyRateMultiController = TextEditingController(
      text: r?.hourlyRateMulti.toString() ?? '0.0',
    );
    _maxCapacityController = TextEditingController(
      text: r?.maxCapacity.toString() ?? (r?.isOpenArea == true ? '2' : '4'),
    );
    _controllersController = TextEditingController(
      text: r?.controllersCount.toString() ?? '2',
    );
    _screenSizeController = TextEditingController(text: r?.screenSize ?? '43"');
    _extraPriceController = TextEditingController(
      text: r?.extraControllerPrice.toString() ?? '0.0',
    );
    _openTimeEnabled = r?.openTimeEnabled ?? true;
    _openTimePricingMode = r?.openTimePricingMode ?? 'same_hourly';
    _openTimeRoundingMinutes = r?.openTimeRoundingMinutes ?? 15;
    final initialPct = r != null && r.openTimePriceMultiplier > 1.0
        ? ((r.openTimePriceMultiplier - 1.0) * 100)
        : 0.0;
    _openTimeSurchargePercentController = TextEditingController(
      text: initialPct == initialPct.roundToDouble()
          ? initialPct.toInt().toString()
          : initialPct.toStringAsFixed(1),
    );
    _openTimeCustomRateController = TextEditingController(
      text: r?.openTimeCustomHourlyRate?.toString() ?? '',
    );
    _openTimeMinMinutesController = TextEditingController(
      text: (r?.openTimeMinimumMinutes ?? 30).toString(),
    );

    _selectedSpaceTypeId = r?.spaceTypeId;

    _selectedStatus = r?.status ?? RoomStatusEnum.available;
    if (r != null) {
      _selectedActivityIds.addAll(r.activityIds);
      // Legacy rows can have a translation on only one side.
      for (var i = 0; i < r.featuresAr.length || i < r.featuresEn.length; i++) {
        _featuresAr.add(
          i < r.featuresAr.length ? r.featuresAr[i] : r.featuresEn[i],
        );
        _featuresEn.add(
          i < r.featuresEn.length ? r.featuresEn[i] : r.featuresAr[i],
        );
      }
    }
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _descriptionArController.dispose();
    _descriptionEnController.dispose();
    _hourlyRateSingleController.dispose();
    _hourlyRateMultiController.dispose();
    _maxCapacityController.dispose();
    _controllersController.dispose();
    _screenSizeController.dispose();
    _extraPriceController.dispose();
    _openTimeSurchargePercentController.dispose();
    _openTimeCustomRateController.dispose();
    _openTimeMinMinutesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isUploading || widget.canSubmit?.call() == false) return;
    final form = _formKey.currentState;
    if (form != null && form.validate()) {
      final selectedSpaceType = _spaceTypeFor(
        context.read<RoomCubit>().state.spaceTypes,
      );
      if (selectedSpaceType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.roomSpaceTypesUnavailable)),
        );
        return;
      }
      if (_roomImages.isEmpty && (widget.room?.images.isEmpty ?? true)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.minImagesError),
            backgroundColor: AppColorTokens.of(context).danger,
          ),
        );
        return;
      }

      if (widget.room?.status == RoomStatusEnum.available &&
          _selectedStatus == RoomStatusEnum.maintenance) {
        final confirmed = await confirmRoomStatus(
          context,
          _nameEnController.text,
          _nameArController.text,
        );
        if (!mounted || !confirmed || widget.canSubmit?.call() == false) return;
      }
      setState(() => _isUploading = true);

      try {
        List<String> images = widget.room?.images ?? [];
        if (_roomImages.isNotEmpty) {
          final newUrls = await sl<StorageService>().uploadRoomImages(
            _roomImages.map((e) => e.bytes).toList(),
            _roomImages.map((e) => e.name).toList(),
            widget.loungeId,
          );
          images = [...images, ...newUrls];
        }

        if (mounted && widget.canSubmit?.call() != false) {
          final isOpenArea = selectedSpaceType.categoryKey == 'open_area';
          final activityTypes = context
              .read<CategoryCubit>()
              .state
              .activityTypes;
          final selectedActivities = activityTypes
              .where((activity) => _selectedActivityIds.contains(activity.id))
              .toList();
          if (selectedActivities.length != _selectedActivityIds.length) {
            throw StateError('Selected room activities are unavailable.');
          }

          final requiresScreen = roomRequiresEquipment(
            widget.room?.requiresScreen,
            selectedActivities.any((activity) => activity.requiresScreen),
          );
          final requiresControllers = roomRequiresEquipment(
            widget.room?.requiresControllers,
            selectedActivities.any((activity) => activity.requiresControllers),
          );
          final supportsMultiRate = roomUsesMultiRate(
            widget.room?.pricingModel,
            selectedActivities.any(
              (activity) => activity.pricingModel == 'single_multi_hour',
            ),
          );
          final categories = selectedActivities
              .map((activity) => activity.category)
              .where((value) => value.trim().isNotEmpty)
              .toSet();
          final resourceType = roomResourceTypeForSave(
            widget.room?.resourceType,
            categories,
          );
          final pricingModel = roomPricingModelForSave(
            widget.room?.pricingModel,
            supportsMultiRate
                ? 'single_multi_hour'
                : selectedActivities.firstOrNull?.pricingModel ??
                      'per_room_hour',
          );

          final singleRate =
              double.tryParse(_hourlyRateSingleController.text) ?? 0.0;
          final multiRate = supportsMultiRate
              ? (double.tryParse(_hourlyRateMultiController.text) ?? singleRate)
              : singleRate;

          final room = RoomEntity(
            id: widget.room?.id ?? const Uuid().v4(),
            loungeId: widget.loungeId,
            nameAr: _nameArController.text,
            nameEn: _nameEnController.text,
            descriptionAr: _descriptionArController.text,
            descriptionEn: _descriptionEnController.text,
            spaceType: selectedSpaceType.name,
            spaceTypeId: selectedSpaceType.id,
            hourlyRateSingle: singleRate,
            hourlyRateMulti: multiRate,
            extraControllerPrice: requiresControllers
                ? (double.tryParse(_extraPriceController.text) ?? 0)
                : (widget.room?.extraControllerPrice ?? 0),
            maxCapacity:
                int.tryParse(_maxCapacityController.text) ??
                (isOpenArea ? 2 : 4),
            controllersCount: requiresControllers
                ? (int.tryParse(_controllersController.text) ?? 2)
                : (widget.room?.controllersCount ?? 0),
            screenSize: requiresScreen
                ? _screenSizeController.text
                : (widget.room?.screenSize ?? ''),
            resourceType: resourceType,
            requiresScreen: requiresScreen,
            requiresControllers: requiresControllers,
            pricingModel: pricingModel,
            activityIds: _selectedActivityIds,
            featuresAr: _featuresAr,
            featuresEn: _featuresEn,
            images: images,
            isAvailable: _selectedStatus == RoomStatusEnum.available,
            status: _selectedStatus,
            hasOffer: widget.room?.hasOffer ?? false,
            offerTitle: widget.room?.offerTitle,
            offerTag: widget.room?.offerTag,
            activePromotionId: widget.room?.activePromotionId,
            openTimeEnabled: _openTimeEnabled,
            openTimePricingMode: _openTimePricingMode,
            openTimeCustomHourlyRate: _openTimePricingMode == 'custom_hourly'
                ? double.tryParse(_openTimeCustomRateController.text.trim())
                : null,
            openTimePriceMultiplier:
                _openTimePricingMode == 'hourly_plus_percentage'
                ? 1.0 +
                      ((double.tryParse(
                                    _openTimeSurchargePercentController.text
                                        .trim(),
                                  ) ??
                                  0.0)
                              .clamp(0.0, 500.0) /
                          100.0)
                : 1.0,
            openTimeMinimumMinutes:
                (int.tryParse(_openTimeMinMinutesController.text.trim()) ?? 30)
                    .clamp(1, 240),
            openTimeRoundingMinutes: _openTimeRoundingMinutes,
            openTimeMaxMinutes: widget.room?.openTimeMaxMinutes,
            openTimeBufferBeforeBookingMinutes:
                widget.room?.openTimeBufferBeforeBookingMinutes ?? 15,
          );

          final saved = await widget.onSave?.call(room) ?? false;
          if (mounted && saved) Navigator.pop(context);
        }
      } on Object {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.error),
              backgroundColor: AppColorTokens.of(context).danger,
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<PermissionsCubit?>();
    if (widget.canSubmit?.call() == false) {
      return AppDialog(
        title: AppStrings.error,
        child: Text(AppStrings.unauthorizedAccessMsg),
      );
    }
    final isMobile = AppBreakpoints.isMobile(context);
    final roomState = context.watch<RoomCubit>().state;
    final spaceTypes = roomState.spaceTypes;
    final effectiveSpaceType = _spaceTypeFor(spaceTypes);
    final effectiveSpaceTypeId = effectiveSpaceType?.id;
    final isOpenArea = effectiveSpaceType?.categoryKey == 'open_area';
    final categoryState = context.watch<CategoryCubit>().state;
    final activityTypes = categoryState.activityTypes;
    final scopedActivities = activityTypes
        .where(
          (activity) =>
              activity.loungeId == null || activity.loungeId == widget.loungeId,
        )
        .toList();
    final actor = context.read<LoginCubit>().state.user;
    final canManageActivities =
        actor?.isOwner == true || actor?.isSuperAdmin == true;
    final selectedActivities = activityTypes
        .where((activity) => _selectedActivityIds.contains(activity.id))
        .toList();
    final requiresScreen = roomRequiresEquipment(
      widget.room?.requiresScreen,
      selectedActivities.any((activity) => activity.requiresScreen),
    );
    final requiresControllers = roomRequiresEquipment(
      widget.room?.requiresControllers,
      selectedActivities.any((activity) => activity.requiresControllers),
    );
    final supportsMultiRate = roomUsesMultiRate(
      widget.room?.pricingModel,
      selectedActivities.any(
        (activity) => activity.pricingModel == 'single_multi_hour',
      ),
    );

    return Dialog(
      backgroundColor: AppColorTokens.of(context).surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12.w : 24.w,
        vertical: 24.h,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 800,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16.r : 32.r),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                SizedBox(height: 32.h),
                if (spaceTypes.isNotEmpty)
                  CustomDropdown<String>(
                    label: AppStrings.spaceType,
                    value: effectiveSpaceTypeId,
                    items: spaceTypes.map((type) => type.id).toList(),
                    itemLabel: (id) =>
                        spaceTypes
                            .where((type) => type.id == id)
                            .map((type) => type.label)
                            .firstOrNull ??
                        id,
                    onChanged: (v) => setState(() => _selectedSpaceTypeId = v),
                  )
                else if (roomState.spaceTypesStatus == RoomStatus.loading)
                  LinearProgressIndicator()
                else
                  AppButton(
                    text: AppStrings.roomSpaceTypesUnavailable,
                    variant: AppButtonVariant.text,
                    icon: Icons.refresh,
                    onPressed: context.read<RoomCubit>().loadSpaceTypes,
                  ),
                SizedBox(height: AppSpacingTokens.s24.h),
                Text(
                  AppStrings.roomActivities,
                  style: TextStyle(
                    color: AppColorTokens.of(context).ink,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(AppStrings.roomActivitiesOptional),
                if (canManageActivities)
                  AppButton(
                    text: AppStrings.addNewActivity,
                    variant: AppButtonVariant.text,
                    icon: Icons.add,
                    onPressed: _isUploading ? null : _editActivity,
                  ),
                if (activityTypes.isEmpty && categoryState.status.isLoading)
                  LinearProgressIndicator()
                else if (activityTypes.isEmpty)
                  Text(AppStrings.roomActivitiesOptional)
                else
                  RoomActivitySelector(
                    activities: scopedActivities,
                    onEdit: canManageActivities && !_isUploading
                        ? _editActivity
                        : null,
                    selectedIds: _selectedActivityIds,
                    onChanged: (id, selected) {
                      setState(() {
                        if (selected) {
                          if (!_selectedActivityIds.contains(id)) {
                            _selectedActivityIds.add(id);
                          }
                        } else {
                          _selectedActivityIds.remove(id);
                        }
                      });
                    },
                  ),
                if (widget.room case final room?) ...[
                  AppButton(
                    text: AppStrings.activityPricing,
                    variant: AppButtonVariant.text,
                    icon: Icons.tune,
                    onPressed:
                        _isUploading ||
                            !setEquals(
                              room.activityIds.toSet(),
                              _selectedActivityIds.toSet(),
                            )
                        ? null
                        : () => showDialog<bool>(
                            context: context,
                            builder: (_) => BlocProvider(
                              create: (_) => RoomActivityPricingCubit(
                                sl<RoomRepository>(),
                                room.id,
                                canAccess: widget.canSubmit,
                              ),
                              child: const RoomActivityPricingDialog(),
                            ),
                          ),
                  ),
                  Text(
                    AppStrings.activityPricingSaveAssignmentsFirst,
                    style: TextStyle(color: AppColorTokens.of(context).ink2),
                  ),
                ],
                SizedBox(height: AppSpacingTokens.s24.h),
                AppMultiImagePicker(
                  label: AppStrings.roomStationImage,
                  initialUrls: widget.room?.images,
                  onImagesSelected: (images) {
                    _roomImages = images;
                  },
                ),
                SizedBox(height: AppSpacingTokens.s24.h),
                RoomBasicInfoForm(
                  nameArController: _nameArController,
                  nameEnController: _nameEnController,
                  descriptionArController: _descriptionArController,
                  descriptionEnController: _descriptionEnController,
                  hourlyRateSingleController: _hourlyRateSingleController,
                  hourlyRateMultiController: _hourlyRateMultiController,
                  isOpenArea: isOpenArea,
                  supportsMultiRate: supportsMultiRate,
                ),
                SizedBox(height: 20.h),
                RoomOpenTimeSection(
                  enabled: _openTimeEnabled,
                  onEnabledChanged: (v) => setState(() => _openTimeEnabled = v),
                  pricingMode: _openTimePricingMode,
                  onPricingModeChanged: (m) =>
                      setState(() => _openTimePricingMode = m),
                  surchargePercentController:
                      _openTimeSurchargePercentController,
                  customRateController: _openTimeCustomRateController,
                  minMinutesController: _openTimeMinMinutesController,
                  roundingMinutes: _openTimeRoundingMinutes,
                  onRoundingMinutesChanged: (v) =>
                      setState(() => _openTimeRoundingMinutes = v),
                  hourlyRateSingleController: _hourlyRateSingleController,
                  hourlyRateMultiController: _hourlyRateMultiController,
                  supportsMultiRate: supportsMultiRate,
                ),
                SizedBox(height: 20.h),
                RoomSpecsForm(
                  capacityController: _maxCapacityController,
                  controllersController: _controllersController,
                  screenSizeController: _screenSizeController,
                  extraPriceController: _extraPriceController,
                  selectedSpaceTypeId: effectiveSpaceType?.categoryKey,
                  requiresControllers: requiresControllers,
                  requiresScreen: requiresScreen,
                  status: _selectedStatus,
                  onStatusChanged: (v) {
                    if (v != null) {
                      setState(() => _selectedStatus = v);
                    }
                  },
                  featuresEn: _featuresEn,
                  onFeatureChanged: (feature, selected) {
                    setState(() {
                      if (selected) {
                        if (!_featuresEn.contains(feature)) {
                          _featuresEn.add(feature);
                          _featuresAr.add(feature);
                        }
                      } else {
                        final idx = _featuresEn.indexOf(feature);
                        if (idx != -1) {
                          _featuresEn.removeAt(idx);
                          _featuresAr.removeAt(idx);
                        }
                      }
                    });
                  },
                ),
                SizedBox(height: AppSpacingTokens.s24.h),
                RoomFeaturesSection(
                  featuresAr: _featuresAr,
                  featuresEn: _featuresEn,
                  selectedActivityIds: _selectedActivityIds,
                  activitiesList: activityTypes,
                  onAddFeature: (en, ar) => setState(() {
                    _featuresEn.add(en);
                    _featuresAr.add(ar);
                  }),
                  onRemoveFeature: (idx) => setState(() {
                    _featuresEn.removeAt(idx);
                    _featuresAr.removeAt(idx);
                  }),
                  onToggleTag: (tag) => setState(() {
                    if (_featuresEn.contains(tag)) {
                      final idx = _featuresEn.indexOf(tag);
                      _featuresEn.removeAt(idx);
                      _featuresAr.removeAt(idx);
                    } else {
                      _featuresEn.add(tag);
                      _featuresAr.add(tag);
                    }
                  }),
                ),
                if (widget.room case final room?) ...[
                  SizedBox(height: AppSpacingTokens.s24.h),
                  AuditTimeline(
                    entityType: 'room',
                    entityId: room.id,
                    loungeId: widget.loungeId,
                  ),
                ],
                SizedBox(height: 32.h),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          widget.room == null ? AppStrings.addNewRoom : AppStrings.editRoom,
          style: TextStyle(
            color: AppColorTokens.of(context).ink,
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: AppColorTokens.of(context).ink2),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16.w,
      runSpacing: 12.h,
      children: [
        AppButton(
          text: AppStrings.cancel,
          variant: AppButtonVariant.outlined,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          text: widget.room == null
              ? AppStrings.createStation
              : AppStrings.updateStation,
          isLoading: _isUploading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
