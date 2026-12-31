import 'package:flutter/material.dart';

import 'app_color_tokens.dart';
import 'app_component_tokens.dart';
import 'app_elevation_tokens.dart';
import 'app_radius_tokens.dart';
import 'app_typography_tokens.dart';

/// Semantic PlaySpot / KAZMO Dashboard surfaces and ink.
/// Backed by canonical [AppColorTokens] so Light and Dark stay in lockstep
/// with the mobile app and `ui-handoff/02-tokens.md`.
@immutable
class PlaySpotColors extends ThemeExtension<PlaySpotColors> {
  const PlaySpotColors({
    required this.canvas,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onAccent,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color border;
  final Color borderStrong;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onAccent;

  static PlaySpotColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<PlaySpotColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  static const dark = PlaySpotColors(
    canvas: Color(0xFF080B14),
    surface: Color(0xFF101625),
    surfaceRaised: Color(0xFF1E2842),
    surfaceSunken: Color(0xFF161E31),
    border: Color(0xFF222E47),
    borderStrong: Color(0xFF334366),
    ink: Color(0xFFF8FAFC),
    inkSecondary: Color(0xFF94A3B8),
    inkMuted: Color(0xFF8D9BB1),
    accent: Color(0xFF6265F1),
    accentSoft: Color(0x266265F1),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    onAccent: Color(0xFFFFFFFF),
  );

  static const light = PlaySpotColors(
    canvas: Color(0xFFF3F5FA),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF6F8FC),
    border: Color(0xFFDCE3EE),
    borderStrong: Color(0xFF9AA5B8),
    ink: Color(0xFF0F172A),
    inkSecondary: Color(0xFF475569),
    inkMuted: Color(0xFF64748B),
    accent: Color(0xFF4338CA),
    accentSoft: Color(0xFFEEF2FF),
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    danger: Color(0xFFDC2626),
    onAccent: Color(0xFFFFFFFF),
  );

  bool get isDark => canvas.computeLuminance() < 0.2;
  Color get info => accent;
  Color get purple =>
      isDark ? const Color(0xFFA855F7) : const Color(0xFF7C3AED);
  Color get cyan => isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2);
  Color get successSoft =>
      isDark ? const Color(0x1F34D399) : const Color(0xFFECFDF5);
  Color get warningSoft =>
      isDark ? const Color(0x1FFBBF24) : const Color(0xFFFFF7ED);
  Color get dangerSoft =>
      isDark ? const Color(0x1FF87171) : const Color(0xFFFEF2F2);
  Color get infoSoft => accentSoft;
  Color get purpleSoft =>
      isDark ? purple.withValues(alpha: 0.16) : const Color(0xFFF5F3FF);
  LinearGradient get primaryGradient => LinearGradient(
    colors: isDark
        ? [accent, const Color(0xFF818CF8)]
        : [accent, const Color(0xFF4F46E5)],
    begin: AlignmentDirectional.topStart,
    end: AlignmentDirectional.bottomEnd,
  );
  List<BoxShadow> get cardShadow => AppElevationTokens.cardShadow(isDark);

  @override
  PlaySpotColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? border,
    Color? borderStrong,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onAccent,
  }) {
    return PlaySpotColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  PlaySpotColors lerp(PlaySpotColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return PlaySpotColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      surfaceSunken: mix(surfaceSunken, other.surfaceSunken),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      ink: mix(ink, other.ink),
      inkSecondary: mix(inkSecondary, other.inkSecondary),
      inkMuted: mix(inkMuted, other.inkMuted),
      accent: mix(accent, other.accent),
      accentSoft: mix(accentSoft, other.accentSoft),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      danger: mix(danger, other.danger),
      onAccent: mix(onAccent, other.onAccent),
    );
  }
}

class PlaySpotTheme {
  static ThemeData get light =>
      _build(Brightness.light, PlaySpotColors.light, AppColorTokens.light);
  static ThemeData get dark =>
      _build(Brightness.dark, PlaySpotColors.dark, AppColorTokens.dark);

  static ThemeData _build(
    Brightness brightness,
    PlaySpotColors colors,
    AppColorTokens tokens,
  ) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: tokens.accent,
          brightness: brightness,
        ).copyWith(
          primary: tokens.accent,
          onPrimary: tokens.onAccent,
          surface: tokens.surface,
          onSurface: tokens.ink,
          onSurfaceVariant: tokens.ink2,
          error: tokens.danger,
          outline: tokens.borderControl,
          outlineVariant: tokens.border,
          surfaceContainerLow: tokens.surfaceSubtle,
          surfaceContainerHighest: tokens.surfaceRaised,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.canvas,
      fontFamily: AppTypographyTokens.uiFontFamily,
    );
    TextStyle? centerStyle(TextStyle? style) => style?.copyWith(
      fontFamily: AppTypographyTokens.uiFontFamily,
      leadingDistribution: TextLeadingDistribution.even,
      height: style.height ?? 1.35,
    );

    final appliedText = base.textTheme.apply(
      fontFamily: AppTypographyTokens.uiFontFamily,
      bodyColor: tokens.ink,
      displayColor: tokens.ink,
    );
    final centeredTextTheme = appliedText.copyWith(
      displayLarge: centerStyle(appliedText.displayLarge),
      displayMedium: centerStyle(appliedText.displayMedium),
      displaySmall: centerStyle(appliedText.displaySmall),
      headlineLarge: centerStyle(appliedText.headlineLarge),
      headlineMedium: centerStyle(appliedText.headlineMedium),
      headlineSmall: centerStyle(appliedText.headlineSmall),
      titleLarge: centerStyle(appliedText.titleLarge),
      titleMedium: centerStyle(appliedText.titleMedium),
      titleSmall: centerStyle(appliedText.titleSmall),
      bodyLarge: centerStyle(appliedText.bodyLarge),
      bodyMedium: centerStyle(appliedText.bodyMedium),
      bodySmall: centerStyle(appliedText.bodySmall),
      labelLarge: centerStyle(appliedText.labelLarge),
      labelMedium: centerStyle(appliedText.labelMedium),
      labelSmall: centerStyle(appliedText.labelSmall),
    );

    return base.copyWith(
      extensions: [colors, tokens],
      textTheme: centeredTextTheme,
      dividerColor: tokens.border,
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadiusTokens.cardBorderRadius,
          side: BorderSide(color: tokens.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadiusTokens.dialogBorderRadius,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surface,
        border: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: tokens.borderControl),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: tokens.borderControl),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: tokens.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: tokens.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          borderSide: BorderSide(color: tokens.danger, width: 1.5),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: tokens.surfaceSubtle,
        selectedColor: tokens.accentSoft,
        side: BorderSide(color: tokens.border),
        labelStyle: TextStyle(
          color: tokens.ink,
          fontFamily: AppTypographyTokens.uiFontFamily,
          height: 1.35,
          leadingDistribution: TextLeadingDistribution.even,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadiusTokens.pillBorderRadius,
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.border, thickness: 1),
      iconTheme: IconThemeData(color: tokens.ink2),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(tokens.surfaceSubtle),
        headingTextStyle: centeredTextTheme.labelLarge?.copyWith(
          color: tokens.ink2,
          fontWeight: FontWeight.w600,
        ),
        dataTextStyle: centeredTextTheme.bodyMedium?.copyWith(
          color: tokens.ink,
        ),
        dataRowMinHeight: AppComponentTokens.buttonHeight,
        dataRowMaxHeight: double.infinity,
        dividerThickness: 1,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: tokens.accentInk,
        unselectedLabelColor: tokens.ink2,
        dividerColor: tokens.border,
        indicatorColor: tokens.accent,
        indicatorSize: TabBarIndicatorSize.tab,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: tokens.ink2,
        textColor: tokens.ink,
        selectedColor: tokens.accentInk,
        selectedTileColor: tokens.accentSoft,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: tokens.border),
          borderRadius: AppRadiusTokens.controlBorderRadius,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.ink,
          side: BorderSide(color: tokens.borderControl),
          minimumSize: const Size(48, AppComponentTokens.buttonHeight),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadiusTokens.controlBorderRadius,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.accent,
          foregroundColor: tokens.onAccent,
          elevation: 0,
          minimumSize: const Size(0, AppComponentTokens.buttonHeight),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadiusTokens.controlBorderRadius,
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.isDark ? tokens.surfaceRaised : tokens.ink,
          borderRadius: AppRadiusTokens.controlBorderRadius,
          border: tokens.isDark ? Border.all(color: tokens.borderStrong) : null,
        ),
        textStyle: TextStyle(
          color: tokens.isDark ? tokens.ink : tokens.surface,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          fontFamily: AppTypographyTokens.uiFontFamily,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        waitDuration: const Duration(milliseconds: 350),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(999),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return tokens.borderStrong;
          }
          return tokens.border;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.isDark ? tokens.surfaceRaised : tokens.ink,
        contentTextStyle: TextStyle(
          color: tokens.isDark ? tokens.ink : tokens.surface,
          fontFamily: AppTypographyTokens.uiFontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadiusTokens.controlBorderRadius,
          side: tokens.isDark
              ? BorderSide(color: tokens.borderStrong)
              : BorderSide.none,
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : tokens.borderControl,
        ),
      ),
    );
  }
}
