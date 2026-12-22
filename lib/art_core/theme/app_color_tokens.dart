import 'package:flutter/material.dart';

/// Canonical KAZMO colour tokens from `ui-handoff/02-tokens.md` (Dashboard).
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceRaised,
    required this.border,
    required this.borderStrong,
    required this.borderControl,
    required this.ink,
    required this.ink2,
    required this.inkMuted,
    required this.accent,
    required this.accentPress,
    required this.accentSoft,
    required this.accentBorder,
    required this.onAccent,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.live,
    required this.scrim,
    required this.skeletonGradient,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceRaised;
  final Color border;
  final Color borderStrong;
  final Color borderControl;
  final Color ink;
  final Color ink2;
  final Color inkMuted;
  final Color accent;
  final Color accentPress;
  final Color accentSoft;
  final Color accentBorder;
  final Color onAccent;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color live;
  final Color scrim;
  final LinearGradient skeletonGradient;

  Color get surface2 => surfaceSubtle;
  Color get surface3 => surfaceRaised;
  Color get surfaceSunken => surfaceSubtle;
  Color get inkSecondary => ink2;
  Color get info => accent;
  Color get infoSoft => accentSoft;
  Color get purple =>
      isDark ? const Color(0xFFA855F7) : const Color(0xFF7C3AED);
  Color get cyan => isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2);
  Color get purpleSoft =>
      isDark ? purple.withValues(alpha: 0.16) : const Color(0xFFF5F3FF);
  LinearGradient get primaryGradient => LinearGradient(
    colors: isDark
        ? [accent, const Color(0xFF7C7FF5)]
        : [accent, const Color(0xFF3730A3)],
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
  );
  List<BoxShadow> get cardShadow => const <BoxShadow>[];
  bool get isDark => canvas.computeLuminance() < 0.2;

  /// Accessible indigo for small text/icons (tabs, links, soft buttons).
  /// Dark mode uses `#7C7FF5` (~5.2:1 on `#121826`) while primary CTA keeps `#6265F1`.
  Color get accentInk => isDark ? const Color(0xFF7C7FF5) : accent;

  static AppColorTokens of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppColorTokens>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  static const AppColorTokens light = AppColorTokens(
    canvas: Color(0xFFF8F9FB),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF1F3F6),
    surfaceRaised: Color(0xFFFBFCFE),
    border: Color(0xFFC0C9D6),
    borderStrong: Color(0xFFC0C9D6),
    borderControl: Color(0xFF868F9D),
    ink: Color(0xFF111827),
    ink2: Color(0xFF5B6472),
    inkMuted: Color(0xFF9CA3AF),
    accent: Color(0xFF4338CA),
    accentPress: Color(0xFF3730A3),
    accentSoft: Color(0xFFEEF0FF),
    accentBorder: Color(0xFFC7CBF7),
    onAccent: Color(0xFFFFFFFF),
    success: Color(0xFF059669),
    successSoft: Color(0xFFECFDF5),
    warning: Color(0xFFD97706),
    warningSoft: Color(0xFFFFF7ED),
    danger: Color(0xFFDC2626),
    dangerSoft: Color(0xFFFEF2F2),
    live: Color(0xFF111827),
    scrim: Color(0x75111827),
    skeletonGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFFF1F3F6), Color(0xFFE9ECF1), Color(0xFFF1F3F6)],
    ),
  );

  static const darkCanvas = Color(0xFF0B0F17);
  static const darkSurface = Color(0xFF121826);
  static const darkSurfaceSubtle = Color(0xFF1A2233);
  static const darkInk = Color(0xFFF8FAFC);
  static const darkInk2 = Color(0xFF94A3B8);
  static const darkAccent = Color(0xFF6265F1);
  static const darkAccentPress = Color(0xFF7C7FF5);
  static const darkOnAccent = Color(0xFFFFFFFF);
  static const darkSuccess = Color(0xFF34D399);
  static const Color starRating = Color(0xFFFFB800);
  static const Color bronzeTier = Color(0xFFCD7F32);
  static const Color silverTier = Color(0xFFC0C0C0);
  static const Color goldTier = Color(0xFFFFD700);
  static const Color platinumTier = Color(0xEFE5E4E2);

  static const AppColorTokens dark = AppColorTokens(
    canvas: darkCanvas,
    surface: darkSurface,
    surfaceSubtle: darkSurfaceSubtle,
    surfaceRaised: Color(0xFF202A3D),
    border: Color(0xFF273244),
    borderStrong: Color(0xFF3A4A63),
    borderControl: Color(0xFF626B7B),
    ink: darkInk,
    ink2: darkInk2,
    inkMuted: Color(0xFF64748B),
    accent: darkAccent,
    accentPress: darkAccentPress,
    accentSoft: Color(0x296265F1),
    accentBorder: Color(0x7A6265F1),
    onAccent: darkOnAccent,
    success: darkSuccess,
    successSoft: Color(0x1F34D399),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0x1FFBBF24),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0x1FF87171),
    live: Color(0xFF080B12),
    scrim: Color(0x9E000000),
    skeletonGradient: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xFF1A2233), Color(0xFF223047), Color(0xFF1A2233)],
    ),
  );

  @override
  AppColorTokens copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceRaised,
    Color? border,
    Color? borderStrong,
    Color? borderControl,
    Color? ink,
    Color? ink2,
    Color? inkMuted,
    Color? accent,
    Color? accentPress,
    Color? accentSoft,
    Color? accentBorder,
    Color? onAccent,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? live,
    Color? scrim,
    LinearGradient? skeletonGradient,
  }) {
    return AppColorTokens(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      borderControl: borderControl ?? this.borderControl,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      inkMuted: inkMuted ?? this.inkMuted,
      accent: accent ?? this.accent,
      accentPress: accentPress ?? this.accentPress,
      accentSoft: accentSoft ?? this.accentSoft,
      accentBorder: accentBorder ?? this.accentBorder,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      live: live ?? this.live,
      scrim: scrim ?? this.scrim,
      skeletonGradient: skeletonGradient ?? this.skeletonGradient,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppColorTokens(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      surfaceSubtle: mix(surfaceSubtle, other.surfaceSubtle),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      borderControl: mix(borderControl, other.borderControl),
      ink: mix(ink, other.ink),
      ink2: mix(ink2, other.ink2),
      inkMuted: mix(inkMuted, other.inkMuted),
      accent: mix(accent, other.accent),
      accentPress: mix(accentPress, other.accentPress),
      accentSoft: mix(accentSoft, other.accentSoft),
      accentBorder: mix(accentBorder, other.accentBorder),
      onAccent: mix(onAccent, other.onAccent),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      live: mix(live, other.live),
      scrim: mix(scrim, other.scrim),
      skeletonGradient:
          LinearGradient.lerp(skeletonGradient, other.skeletonGradient, t) ??
          skeletonGradient,
    );
  }
}
