import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kazmo_dashboard/art_core/app_strings.dart';
import 'package:kazmo_dashboard/art_core/theme/app_color_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_radius_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_spacing_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/app_typography_tokens.dart';
import 'package:kazmo_dashboard/art_core/theme/play_spot_theme.dart';

enum StartupFailureReason {
  missingSupabaseConfig,
  localAcceptanceGuard,
  generic,
}

/// Fail-closed UI displayed when required startup configuration is missing or
/// rejected, so the web splash screen never hangs silently without explanation.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.reason});

  final StartupFailureReason reason;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: PlaySpotTheme.light,
      darkTheme: PlaySpotTheme.dark,
      themeMode: ThemeMode.system,
      home: _StartupErrorScreen(reason: reason),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.reason});

  final StartupFailureReason reason;

  String _message() => switch (reason) {
    StartupFailureReason.missingSupabaseConfig =>
      AppStrings.startupConfigMissingSupabase,
    StartupFailureReason.localAcceptanceGuard =>
      AppStrings.startupConfigLocalGuard,
    StartupFailureReason.generic => AppStrings.startupConfigGenericError,
  };

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.of(context);
    final isArabic = context.locale.languageCode == 'ar';
    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsetsDirectional.all(AppSpacingTokens.s24),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadiusTokens.cardBorderRadius,
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: colors.danger,
                          size: 28,
                        ),
                        const SizedBox(width: AppSpacingTokens.s12),
                        Expanded(
                          child: Text(
                            AppStrings.startupConfigErrorTitle,
                            style: AppTypographyTokens.heading(
                              color: colors.ink,
                              isArabic: isArabic,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacingTokens.s16),
                    Text(
                      _message(),
                      style: AppTypographyTokens.body(
                        color: colors.ink2,
                        isArabic: isArabic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
