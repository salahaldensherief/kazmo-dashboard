import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/core/audio/audio_service.dart';
import 'package:kazmo_dashboard/core/di/di.dart';

class TopBarAudioToggle extends StatelessWidget {
  const TopBarAudioToggle({super.key});

  @override
  Widget build(BuildContext context) {
    EasyLocalization.of(context);
    final colors = AppColorTokens.of(context);
    final audioService = sl<AudioService>();
    return ListenableBuilder(
      listenable: audioService,
      builder: (context, _) {
        final isMuted = audioService.isMuted;
        return Tooltip(
          message: isMuted
              ? 'enable_notification_sounds'.tr()
              : 'mute_notification_sounds'.tr(),
          child: Material(
            color: isMuted ? colors.surfaceSubtle : colors.accentSoft,
            borderRadius: AppRadiusTokens.controlBorderRadius,
            child: InkWell(
              borderRadius: AppRadiusTokens.controlBorderRadius,
              onTap: () => audioService.toggleMute(),
              onLongPress: () {
                if (!isMuted) {
                  audioService.playNotificationSound();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('preview_notification_sound'.tr()),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: AppRadiusTokens.controlBorderRadius,
                  border: Border.all(
                    color: isMuted ? colors.border : colors.accentBorder,
                  ),
                ),
                child: Icon(
                  isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  color: isMuted ? colors.inkMuted : colors.accentInk,
                  size: 19,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
