import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:play_spot_dashboard/art_core/app_strings.dart';
import 'package:play_spot_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:play_spot_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_button.dart';
import 'package:play_spot_dashboard/art_core/widgets/app_text_field.dart';
import 'package:play_spot_dashboard/core/di/di.dart';
import 'package:play_spot_dashboard/core/services/location_service.dart';

class LocationStep extends StatefulWidget {
  final TextEditingController cityController;
  final TextEditingController addressController;
  final void Function(double? lat, double? lng)? onCoordinatesDetected;
  final double? initialLatitude, initialLongitude;

  const LocationStep({
    super.key,
    required this.cityController,
    required this.addressController,
    this.onCoordinatesDetected,
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  State<LocationStep> createState() => _LocationStepState();
}

class _LocationStepState extends State<LocationStep> {
  bool _isLoading = false;
  String? _statusMessage;
  double? _lat;
  double? _lng;
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    _lat = widget.initialLatitude;
    _lng = widget.initialLongitude;
    _latitude.text = _lat?.toString() ?? '';
    _longitude.text = _lng?.toString() ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (_lat == null || _lng == null)) _autoDetectLocation();
    });
  }

  @override
  void dispose() {
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  double? _coordinate(String text, double limit) {
    final value = double.tryParse(text.trim());
    return value != null && value.isFinite && value.abs() <= limit
        ? value
        : null;
  }

  void _manualChanged(String _) {
    _revision++;
    _lat = _coordinate(_latitude.text, 90);
    _lng = _coordinate(_longitude.text, 180);
    final valid = _lat != null && _lng != null;
    widget.onCoordinatesDetected?.call(
      valid ? _lat : null,
      valid ? _lng : null,
    );
    setState(
      () => _statusMessage = valid
          ? 'onboarding_location.manual_saved'
          : 'onboarding_location.invalid',
    );
  }

  Future<void> _autoDetectLocation() async {
    if (!mounted || _isLoading) return;
    final revision = _revision;
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final locationService = sl<LocationService>();
      final pos = await locationService.getCurrentPosition();
      if (!mounted || revision != _revision) return;

      if (pos != null && mounted) {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _latitude.text = pos.latitude.toString();
        _longitude.text = pos.longitude.toString();

        widget.onCoordinatesDetected?.call(pos.latitude, pos.longitude);

        final city = await locationService.getCityFromPosition(pos, context);
        if (!mounted || revision != _revision) return;
        if (widget.cityController.text.trim().isEmpty &&
            city != null &&
            city.trim().isNotEmpty) {
          widget.cityController.text = city.trim();
        }

        widget.onCoordinatesDetected?.call(pos.latitude, pos.longitude);

        setState(() {
          _statusMessage = 'onboarding_location.detected';
        });
      } else {
        setState(() {
          _statusMessage = 'onboarding_location.unavailable';
        });
      }
    } catch (_) {
      if (!mounted || revision != _revision) return;
      setState(() {
        _statusMessage = 'onboarding_location.unavailable';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final tokens = AppColorTokens.of(context);
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final statusMessage = _statusMessage;
    final isGoodStatus =
        statusMessage == 'onboarding_location.detected' ||
        statusMessage == 'onboarding_location.manual_saved';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          fontSize: 15,
          label: AppStrings.city,
          hintText: AppStrings.cityHint,
          controller: widget.cityController,
        ),
        const SizedBox(height: AppSpacingTokens.s16),
        AppTextField(
          fontSize: 15,
          label: AppStrings.address,
          hintText: AppStrings.addressHint,
          controller: widget.addressController,
        ),
        const SizedBox(height: AppSpacingTokens.s24),
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s16),
          decoration: BoxDecoration(
            color: tokens.surfaceSubtle,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacingTokens.s16,
                runSpacing: AppSpacingTokens.s12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _lat != null && _lng != null
                        ? 'onboarding_location.coordinates'.tr(
                            namedArgs: {
                              'latitude': _lat?.toStringAsFixed(4) ?? '',
                              'longitude': _lng?.toStringAsFixed(4) ?? '',
                            },
                          )
                        : 'onboarding_location.title'.tr(),
                    style: AppTypographyTokens.label(
                      color: tokens.ink,
                      isArabic: isArabic,
                    ),
                  ),
                  AppButton(
                    text: 'onboarding_location.detect'.tr(),
                    icon: Icons.gps_fixed_rounded,
                    variant: AppButtonVariant.primary,
                    isLoading: _isLoading,
                    onPressed: _autoDetectLocation,
                  ),
                ],
              ),
              if (statusMessage != null) ...[
                const SizedBox(height: AppSpacingTokens.s8),
                Text(
                  statusMessage.tr(),
                  style: AppTypographyTokens.caption(
                    color: isGoodStatus ? tokens.success : tokens.warning,
                    isArabic: isArabic,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacingTokens.s12),
              Text(
                'onboarding_location.help'.tr(),
                style: AppTypographyTokens.caption(
                  color: tokens.ink2,
                  isArabic: isArabic,
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s12),
              AppTextField(
                key: const ValueKey('venue-latitude'),
                label: 'onboarding_location.latitude'.tr(),
                controller: _latitude,
                onChanged: _manualChanged,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
              const SizedBox(height: AppSpacingTokens.s12),
              AppTextField(
                key: const ValueKey('venue-longitude'),
                label: 'onboarding_location.longitude'.tr(),
                controller: _longitude,
                onChanged: _manualChanged,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
