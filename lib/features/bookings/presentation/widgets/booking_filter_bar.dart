import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text_field.dart';
import 'package:kazmo_dashboard/art_core/widgets/custom_dropdown.dart';
import 'package:kazmo_dashboard/core/utils/debouncer.dart';
import 'package:kazmo_dashboard/features/bookings/domain/entities/booking.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_state.dart';

class BookingFilterState {
  final String searchQuery;
  final String? selectedRoomId;
  final BookingStatus? selectedStatus;
  final String? selectedTimeFilter;

  const BookingFilterState({
    this.searchQuery = '',
    this.selectedRoomId,
    this.selectedStatus,
    this.selectedTimeFilter,
  });

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedRoomId != null ||
      selectedStatus != null ||
      selectedTimeFilter != null;

  BookingFilterState copyWith({
    String? searchQuery,
    String? selectedRoomId,
    BookingStatus? selectedStatus,
    String? selectedTimeFilter,
    bool clearRoom = false,
    bool clearStatus = false,
    bool clearTime = false,
  }) {
    return BookingFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedRoomId: clearRoom
          ? null
          : (selectedRoomId ?? this.selectedRoomId),
      selectedStatus: clearStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
      selectedTimeFilter: clearTime
          ? null
          : (selectedTimeFilter ?? this.selectedTimeFilter),
    );
  }
}

class _RoomFilterOption {
  final String? id;
  final String name;
  const _RoomFilterOption({this.id, required this.name});
}

class _StatusFilterOption {
  final BookingStatus? status;
  final String name;
  const _StatusFilterOption({this.status, required this.name});
}

class _TimeFilterOption {
  final String? key;
  final String name;
  const _TimeFilterOption({this.key, required this.name});
}

class BookingFilterBar extends StatefulWidget {
  final BookingFilterState filterState;
  final ValueChanged<BookingFilterState> onFilterChanged;
  final VoidCallback onResetFilters;

  const BookingFilterBar({
    super.key,
    required this.filterState,
    required this.onFilterChanged,
    required this.onResetFilters,
  });

  @override
  State<BookingFilterBar> createState() => _BookingFilterBarState();
}

class _BookingFilterBarState extends State<BookingFilterBar> {
  late TextEditingController _searchController;
  final _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 400));

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.filterState.searchQuery,
    );
  }

  @override
  void didUpdateWidget(covariant BookingFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterState.searchQuery != _searchController.text) {
      _searchController.text = widget.filterState.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final isNarrow = MediaQuery.sizeOf(context).width < 800;

    final panel = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
        boxShadow: colors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isNarrow) ...[
            _buildSearchTextField(),
            const SizedBox(height: 10),
            _buildRoomDropdown(context),
            const SizedBox(height: 10),
            _buildStatusDropdown(),
            const SizedBox(height: 10),
            _buildTimeDropdown(),
            if (widget.filterState.hasActiveFilters) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  text: AppStrings.resetFilters,
                  variant: AppButtonVariant.text,
                  icon: Icons.clear_all_rounded,
                  foregroundColor: colors.danger,
                  onPressed: widget.onResetFilters,
                ),
              ),
            ],
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 3, child: _buildSearchTextField()),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: _buildRoomDropdown(context)),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: _buildStatusDropdown()),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: _buildTimeDropdown()),
                if (widget.filterState.hasActiveFilters) ...[
                  const SizedBox(width: 10),
                  IconButton(
                    icon: Icon(
                      Icons.clear_all_rounded,
                      color: colors.danger,
                      size: 20,
                    ),
                    tooltip: AppStrings.resetFilters,
                    onPressed: widget.onResetFilters,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
    if (!isNarrow) return panel;
    return ExpansionTile(
      maintainState: true,
      collapsedBackgroundColor: colors.surface,
      backgroundColor: colors.surface,
      iconColor: colors.accent,
      collapsedIconColor: colors.accent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      leading: Icon(Icons.tune_rounded, color: colors.accent),
      title: Text(
        'cashier.filterOptions'.tr(),
        style: TextStyle(
          color: colors.ink,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      children: [panel],
    );
  }

  Widget _buildSearchTextField() {
    final colors = AppColorTokens.of(context);
    return AppTextField(
      controller: _searchController,
      hintText: AppStrings.userSearchHint,
      prefixIcon: Icons.search_rounded,
      suffix: _searchController.text.isNotEmpty
          ? IconButton(
              icon: Icon(Icons.close, size: 16.r, color: colors.inkMuted),
              onPressed: () {
                _searchDebouncer.cancel();
                _searchController.clear();
                widget.onFilterChanged(
                  widget.filterState.copyWith(searchQuery: ''),
                );
              },
            )
          : null,
      onChanged: (val) {
        _searchDebouncer.run(() {
          widget.onFilterChanged(widget.filterState.copyWith(searchQuery: val));
        });
      },
    );
  }

  Widget _buildRoomDropdown(BuildContext context) {
    return BlocBuilder<RoomCubit, RoomState>(
      buildWhen: (prev, curr) => prev.rooms != curr.rooms,
      builder: (context, state) {
        final rooms = state.rooms;
        final roomOptions = <_RoomFilterOption>[
          _RoomFilterOption(id: null, name: AppStrings.rooms),
          ...rooms.map(
            (r) => _RoomFilterOption(
              id: r.id,
              name: r.nameAr.isNotEmpty ? r.nameAr : r.nameEn,
            ),
          ),
        ];

        final currentOption = roomOptions.firstWhere(
          (opt) => opt.id == widget.filterState.selectedRoomId,
          orElse: () => roomOptions.first,
        );

        return CustomDropdown<_RoomFilterOption>(
          label: '',
          value: currentOption,
          items: roomOptions,
          itemLabel: (opt) => opt.name,
          onChanged: (opt) {
            final val = opt?.id;
            widget.onFilterChanged(
              widget.filterState.copyWith(
                selectedRoomId: val,
                clearRoom: val == null,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatusDropdown() {
    final statusOptions = <_StatusFilterOption>[
      _StatusFilterOption(status: null, name: AppStrings.filterByStatus),
      _StatusFilterOption(
        status: BookingStatus.pendingVerification,
        name: AppStrings.pendingVerification,
      ),
      _StatusFilterOption(
        status: BookingStatus.pending,
        name: AppStrings.pending,
      ),
      _StatusFilterOption(
        status: BookingStatus.upcoming,
        name: AppStrings.upcoming,
      ),
      _StatusFilterOption(
        status: BookingStatus.inProgress,
        name: AppStrings.inProgress,
      ),
      _StatusFilterOption(
        status: BookingStatus.completed,
        name: AppStrings.completed,
      ),
      _StatusFilterOption(
        status: BookingStatus.cancelled,
        name: AppStrings.cancelled,
      ),
      _StatusFilterOption(
        status: BookingStatus.noShow,
        name: AppStrings.noShow,
      ),
    ];

    final currentOption = statusOptions.firstWhere(
      (opt) => opt.status == widget.filterState.selectedStatus,
      orElse: () => statusOptions.first,
    );

    return CustomDropdown<_StatusFilterOption>(
      label: '',
      value: currentOption,
      items: statusOptions,
      itemLabel: (opt) => opt.name,
      onChanged: (opt) {
        final val = opt?.status;
        widget.onFilterChanged(
          widget.filterState.copyWith(
            selectedStatus: val,
            clearStatus: val == null,
          ),
        );
      },
    );
  }

  Widget _buildTimeDropdown() {
    final timeOptions = <_TimeFilterOption>[
      _TimeFilterOption(key: null, name: AppStrings.filterByDate),
      _TimeFilterOption(key: 'current_shift', name: AppStrings.currentShift),
      _TimeFilterOption(key: 'morning', name: AppStrings.morningPeriod),
      _TimeFilterOption(key: 'evening', name: AppStrings.eveningPeriod),
    ];

    final currentOption = timeOptions.firstWhere(
      (opt) => opt.key == widget.filterState.selectedTimeFilter,
      orElse: () => timeOptions.first,
    );

    return CustomDropdown<_TimeFilterOption>(
      label: '',
      value: currentOption,
      items: timeOptions,
      itemLabel: (opt) => opt.name,
      onChanged: (opt) {
        final val = opt?.key;
        widget.onFilterChanged(
          widget.filterState.copyWith(
            selectedTimeFilter: val,
            clearTime: val == null,
          ),
        );
      },
    );
  }
}
