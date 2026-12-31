/* ==========================================================================
   KAZMO Dashboard — "Counter" v2 (OpenCode design, transcribed to Figma)
   Tokens mirror kazmo-dashboard-ui/screens/styles.css (:root + [data-theme=dark]).
   ========================================================================== */

var THEMES = {
  light: {
    canvas: '#f8f9fb',
    surface: '#ffffff',
    surface2: '#f1f3f6',
    surface3: '#fbfcfe',
    border: '#c0c9d6',
    borderStrong: '#c0c9d6',
    borderControl: '#868f9d',
    ink: '#111827',
    ink2: '#5b6472',
    inkMuted: '#9ca3af',
    accent: '#4338ca',
    accentPress: '#3730a3',
    accentSoft: '#eef0ff', accentSoftA: 1,
    accentBorder: '#c7cbf7', accentBorderA: 1,
    accentInk: '#4338ca',
    onAccent: '#ffffff',
    success: '#059669',
    successSoft: '#ecfdf5', successSoftA: 1,
    warning: '#d97706',
    warningSoft: '#fff7ed', warningSoftA: 1,
    danger: '#dc2626',
    dangerSoft: '#fef2f2', dangerSoftA: 1,
    scrim: '#111827', scrimA: 0.46,
    badgeInk: '#1b1300'
  },
  dark: {
    canvas: '#0b0f17',
    surface: '#121826',
    surface2: '#1a2233',
    surface3: '#202a3d',
    border: '#273244',
    borderStrong: '#3a4a63',
    borderControl: '#626b7b',
    ink: '#f8fafc',
    ink2: '#94a3b8',
    inkMuted: '#64748b',
    accent: '#6265f1',
    accentPress: '#7c7ff5',
    accentSoft: '#6265f1', accentSoftA: 0.16,
    accentBorder: '#818cf8', accentBorderA: 0.55,
    accentInk: '#c7d2fe',
    onAccent: '#ffffff',
    success: '#34d399',
    successSoft: '#34d399', successSoftA: 0.12,
    warning: '#fbbf24',
    warningSoft: '#fbbf24', warningSoftA: 0.12,
    danger: '#f87171',
    dangerSoft: '#f87171', dangerSoftA: 0.12,
    scrim: '#000000', scrimA: 0.62,
    badgeInk: '#1b1300'
  }
};

/* active palette — swapped by setTheme() before each frame is built */
var K = THEMES.light;
var THEME_NAME = 'light';
function setTheme(name) {
  THEME_NAME = name;
  K = THEMES[name] || THEMES.light;
  return K;
}

/* --------------------------------------------------------------------------
   Language / direction. Frames are written in logical reading order (first
   child = inline-start). RTL reverses H rows for Figma's LTR auto layout;
   LTR keeps them as written. L(ar, en) picks the copy per language.
   -------------------------------------------------------------------------- */
var LANG = 'ar';
var RTL = true;
function setLang(lang) {
  LANG = lang === 'en' ? 'en' : 'ar';
  RTL = LANG === 'ar';
  return LANG;
}
function L(ar, en) { return LANG === 'en' ? en : ar; }
function langTag() { return LANG === 'en' ? 'EN' : 'AR'; }

var FONTS = {
  sans: {
    family: 'Tajawal',
    styles: { 300: 'Light', 400: 'Regular', 500: 'Medium', 700: 'Bold', 800: 'ExtraBold' }
  },
  wordmark: {
    family: 'Orbitron',
    styles: { 600: 'SemiBold', 700: 'Bold' }
  }
};

var FONT_FALLBACK = {
  sans: {
    family: 'Inter',
    styles: { 300: 'Regular', 400: 'Regular', 500: 'Medium', 700: 'Bold', 800: 'Bold' }
  },
  wordmark: {
    family: 'Inter',
    styles: { 600: 'Bold', 700: 'Bold' }
  }
};

/* viewport per breakpoint (px) — mirrors render.js sizes */
var VP = {
  '1440': { w: 1440, h: 900 },
  '1024': { w: 1024, h: 768 },
  '390': { w: 390, h: 844 }
};
