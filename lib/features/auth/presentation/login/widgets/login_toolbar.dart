import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/theme_mode_controller.dart';

class LoginToolbar extends StatelessWidget {
  const LoginToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = context.locale.languageCode == 'ar';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: 'login_switch_language'.tr(),
          child: InkWell(
            onTap: () => context.setLocale(
              isArabic ? const Locale('en') : const Locale('ar'),
            ),
            borderRadius: BorderRadius.circular(AppRadiusTokens.control),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadiusTokens.control),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.language_rounded,
                        size: 16,
                        color: colors.inkSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'login_switch_language'.tr(),
                        style: TextStyle(
                          color: colors.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        AnimatedBuilder(
          animation: ThemeModeController.instance,
          builder: (context, _) {
            final mode = ThemeModeController.instance.mode;
            return InkWell(
              onTap: () => ThemeModeController.instance.cycle(),
              borderRadius: BorderRadius.circular(AppRadiusTokens.control),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Tooltip(
                    message: switch (mode) {
                      ThemeMode.system => AppStrings.systemTheme,
                      ThemeMode.light => AppStrings.lightTheme,
                      ThemeMode.dark => AppStrings.darkTheme,
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(
                          AppRadiusTokens.control,
                        ),
                        border: Border.all(color: colors.border),
                      ),
                      child: Icon(
                        switch (mode) {
                          ThemeMode.system => Icons.brightness_auto_rounded,
                          ThemeMode.light => Icons.light_mode_rounded,
                          ThemeMode.dark => Icons.dark_mode_rounded,
                        },
                        size: 18,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
