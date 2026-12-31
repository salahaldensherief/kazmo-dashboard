import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'dart:io' as io;
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_button.dart';
import 'package:kazmo_dashboard/art_core/widgets/app_text.dart';
import 'package:kazmo_dashboard/features/marketing/presentation/cubit/marketing_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_cubit.dart';
import 'package:kazmo_dashboard/features/rooms/presentation/cubit/room_state.dart';
import '../../../../art_core/widgets/app_cached_image.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/promo_entity.dart';
import 'promo_form_section.dart';
import 'design_style_section.dart';

class PromoDialog extends StatefulWidget {
  final PromoEntity promo;
  final Future<bool> Function(PromoEntity)? onSave;

  const PromoDialog({super.key, required this.promo, this.onSave});

  @override
  State<PromoDialog> createState() => _PromoDialogState();
}

class _PromoDialogState extends State<PromoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  late TextEditingController _titleArController;
  late TextEditingController _titleEnController;
  late TextEditingController _expirationDateController;
  late TextEditingController _discountValueController;

  static final List<List<Color>> _colorTemplates = [
    [AppColorTokens.light.accent, AppColorTokens.dark.accent],
    [AppColorTokens.light.warning, AppColorTokens.light.danger],
    [AppColorTokens.light.success, AppColorTokens.dark.success],
    [AppColorTokens.light.accent, AppColorTokens.light.purple],
  ];

  int _selectedTemplate = 0;
  String _selectedIcon = 'Flash';
  String _selectedDeepLink = 'Specific Room';
  DateTime? _expiresAt;
  String? _selectedTag;
  bool _isRoomSpecific = false;
  String? _selectedRoomId;
  String _targetAudience = 'all';
  String _discountType = 'percentage';
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  String? _currentImageUrl;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _titleArController = TextEditingController(text: widget.promo.titleAr);
    _titleEnController = TextEditingController(text: widget.promo.titleEn);
    _expirationDateController = TextEditingController(
      text: widget.promo.expiresAt?.toLocal().toString().split(' ')[0] ?? '',
    );
    _discountValueController = TextEditingController(
      text: widget.promo.discountValue.toString(),
    );
    _selectedIcon = widget.promo.iconKey;
    _selectedDeepLink = widget.promo.deepLink ?? 'Specific Room';
    _expiresAt = widget.promo.expiresAt;
    _selectedTag = widget.promo.tag;
    _isRoomSpecific = widget.promo.isRoomSpecific;
    _selectedRoomId = widget.promo.roomId;
    _targetAudience = widget.promo.targetAudience;
    _discountType = widget.promo.discountType;
    _currentImageUrl = widget.promo.imageUrl;
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty && mounted) {
        final file = result.files.first;
        Uint8List? bytes = file.bytes;
        final filePath = file.path;
        if (bytes == null && filePath != null && filePath.isNotEmpty) {
          try {
            bytes = await io.File(filePath).readAsBytes();
          } on Object catch (_) {}
        }

        if (bytes != null) {
          setState(() {
            _selectedImageBytes = bytes;
            _selectedImageName = file.name;
          });
        }
      }
    } on Object catch (e) {
      AppLogger.error('Error picking image: $e', e);
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (mounted) setState(() => _isUploading = true);

      try {
        String? imageUrl = _currentImageUrl;
        final imageBytes = _selectedImageBytes;
        if (imageBytes != null) {
          final loungeId = widget.promo.loungeId?.trim() ?? '';
          if (loungeId.isEmpty) {
            throw Exception(
              'Lounge ID is required to upload a promotion poster.',
            );
          }
          imageUrl = await context.read<MarketingCubit>().uploadPromoPoster(
            imageBytes,
            _selectedImageName ?? 'promo_poster.png',
            loungeId,
          );
          if (imageUrl == null) {
            throw Exception(AppStrings.promoPublishError);
          }
        }

        if (!mounted) return;

        final selectedRoomId = _selectedRoomId;
        final String? formattedDeepLink =
            (_isRoomSpecific &&
                selectedRoomId != null &&
                selectedRoomId.isNotEmpty)
            ? '/room/$selectedRoomId'
            : (_selectedDeepLink != 'Specific Room' ? _selectedDeepLink : null);

        final onSave = widget.onSave;
        if (onSave != null) {
          final updatedPromo = PromoEntity(
            id: widget.promo.id,
            titleAr: _titleArController.text.trim(),
            titleEn: _titleEnController.text.trim(),
            tagAr: _selectedTag ?? '',
            tagEn: _selectedTag ?? '',
            hexColors: _colorTemplates[_selectedTemplate]
                .map((e) => '#${e.toARGB32().toRadixString(16).substring(2)}')
                .toList(),
            iconKey: _selectedIcon,
            deepLink: formattedDeepLink,
            expiresAt: _expiresAt,
            tag: _selectedTag,
            isRoomSpecific: _isRoomSpecific,
            loungeId: widget.promo.loungeId,
            roomId: _isRoomSpecific ? _selectedRoomId : null,
            targetAudience: _targetAudience,
            discountType: _discountType,
            discountValue:
                double.tryParse(_discountValueController.text.trim()) ?? 0,
            imageUrl: imageUrl,
          );
          final saved = await onSave(updatedPromo);
          if (!saved) return;
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } on Object catch (e) {
        AppLogger.error('[PROMO_DIALOG] Error submitting promo: $e', e);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.operationError(e.toString())),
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
  void dispose() {
    _scrollController.dispose();
    _titleArController.dispose();
    _titleEnController.dispose();
    _expirationDateController.dispose();
    _discountValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final isCompact = screenSize.width < 700;
    final dialogWidth = math.min(
      isCompact ? screenSize.width * 0.92 : 700.w,
      screenSize.width - 32,
    );
    final dialogPadding = isCompact ? 16.r : 24.r;
    final contentWidth = dialogWidth - dialogPadding * 2;
    return BlocBuilder<RoomCubit, RoomState>(
      buildWhen: (previous, current) => previous.rooms != current.rooms,
      builder: (context, roomState) {
        final tokens = AppColorTokens.of(context);
        final selectedBytes = _selectedImageBytes;
        final currentUrl = _currentImageUrl?.trim() ?? '';
        final cachedProvider = currentUrl.isNotEmpty
            ? AppCachedImage.provider(currentUrl)
            : null;
        return Dialog(
          backgroundColor: tokens.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Container(
            width: dialogWidth,
            constraints: BoxConstraints(maxHeight: screenSize.height * 0.88),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 16.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        widget.promo.id.isEmpty
                            ? AppStrings.createPromotion
                            : AppStrings.promotionsMarketing,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          color: AppColorTokens.of(context).ink2,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: AppColorTokens.of(context).border),
                Flexible(
                  child: Scrollbar(
                    thumbVisibility: true,
                    controller: _scrollController,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: EdgeInsets.all(dialogPadding),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 32.w,
                              runSpacing: 24.h,
                              children: [
                                SizedBox(
                                  width: isCompact
                                      ? contentWidth
                                      : (contentWidth - 32.w) * 2 / 3,
                                  child: PromoFormSection(
                                    titleArController: _titleArController,
                                    titleEnController: _titleEnController,
                                    expirationDateController:
                                        _expirationDateController,
                                    selectedDeepLink: _selectedDeepLink,
                                    onDeepLinkChanged: (v) => setState(
                                      () => _selectedDeepLink =
                                          v ?? 'Specific Room',
                                    ),
                                    expiresAt: _expiresAt,
                                    onDateChanged: (v) => setState(() {
                                      _expiresAt = v;
                                      _expirationDateController.text = v
                                          .toLocal()
                                          .toString()
                                          .split(' ')[0];
                                    }),
                                    selectedTag: _selectedTag,
                                    onTagChanged: (v) =>
                                        setState(() => _selectedTag = v),
                                    isRoomSpecific: _isRoomSpecific,
                                    onRoomSpecificChanged: (v) => setState(() {
                                      _isRoomSpecific = v;
                                      if (!v) {
                                        _selectedRoomId = null;
                                      } else if (_selectedRoomId == null &&
                                          roomState.rooms.isNotEmpty) {
                                        _selectedRoomId =
                                            roomState.rooms.first.id;
                                      }
                                    }),
                                    selectedRoomId: _selectedRoomId,
                                    onRoomChanged: (v) =>
                                        setState(() => _selectedRoomId = v),
                                    targetAudience: _targetAudience,
                                    onTargetAudienceChanged: (v) =>
                                        setState(() => _targetAudience = v),
                                    availableRooms: roomState.rooms,
                                    discountType: _discountType,
                                    onDiscountTypeChanged: (value) =>
                                        setState(() => _discountType = value),
                                    discountValueController:
                                        _discountValueController,
                                  ),
                                ),
                                SizedBox(
                                  width: isCompact
                                      ? contentWidth
                                      : (contentWidth - 32.w) / 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.promoPoster,
                                        style: TextStyle(
                                          color: AppColorTokens.of(context).ink,
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 16.h),
                                      GestureDetector(
                                        onTap: _pickImage,
                                        child: Container(
                                          height: 300.h,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: AppColorTokens.of(
                                              context,
                                            ).surfaceSubtle,
                                            borderRadius: BorderRadius.circular(
                                              12.r,
                                            ),
                                            border: Border.all(
                                              color: AppColorTokens.of(
                                                context,
                                              ).border,
                                            ),
                                            image: (selectedBytes != null)
                                                ? DecorationImage(
                                                    image: MemoryImage(
                                                      selectedBytes,
                                                    ),
                                                    fit: BoxFit.cover,
                                                  )
                                                : (cachedProvider != null)
                                                ? DecorationImage(
                                                    image: cachedProvider,
                                                    fit: BoxFit.cover,
                                                  )
                                                : null,
                                          ),
                                          child:
                                              (selectedBytes == null &&
                                                  currentUrl.isEmpty)
                                              ? Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .add_photo_alternate_outlined,
                                                      size: 48.r,
                                                      color: tokens.ink2,
                                                    ),
                                                    SizedBox(height: 8.h),
                                                    Text(
                                                      AppStrings.uploadPoster,
                                                      style: TextStyle(
                                                        color: tokens.ink2,
                                                        fontSize: 12.sp,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Align(
                                                  alignment:
                                                      AlignmentDirectional
                                                          .topEnd,
                                                  child: IconButton(
                                                    tooltip: AppStrings.close,
                                                    onPressed: () => setState(
                                                      () {
                                                        _selectedImageBytes =
                                                            null;
                                                        _currentImageUrl = null;
                                                      },
                                                    ),
                                                    icon: Container(
                                                      padding: EdgeInsets.all(
                                                        4.r,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: tokens.live
                                                            .withValues(
                                                              alpha: 0.72,
                                                            ),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Icon(
                                                        Icons.close,
                                                        color: tokens.onAccent,
                                                        size: 16,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                        ),
                                      ),
                                      if (_selectedImageBytes != null ||
                                          _currentImageUrl != null) ...[
                                        SizedBox(height: 12.h),
                                        AppButton(
                                          text: AppStrings.changePoster,
                                          onPressed: _pickImage,
                                          variant: AppButtonVariant.outlined,
                                          height: 36.h,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 24.h),
                            DesignStyleSection(
                              colorTemplates: _colorTemplates,
                              selectedTemplate: _selectedTemplate,
                              onTemplateSelected: (index) =>
                                  setState(() => _selectedTemplate = index),
                              selectedIcon: _selectedIcon,
                              onIconChanged: (v) =>
                                  setState(() => _selectedIcon = v ?? 'Flash'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColorTokens.of(context).border),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 16.h,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton(
                        text: AppStrings.cancel,
                        variant: AppButtonVariant.outlined,
                        onPressed: () => Navigator.pop(context),
                      ),
                      SizedBox(width: 16.w),
                      AppButton(
                        text: AppStrings.saveChanges,
                        onPressed: _isUploading ? null : _submit,
                        isLoading: _isUploading,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
