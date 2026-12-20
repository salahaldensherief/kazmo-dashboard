/* ==========================================================================
   KAZMO "Counter" v2 kit — RTL-aware auto-layout primitives.

   Convention: rows are written in RTL reading order (first child = rightmost)
   and `frame()` reverses them before appending, because Figma auto layout is
   always left-to-right in layer order. Money follows the CSS `.money` rule
   (direction: ltr) so the number sits on the left and "ج.م" on its right.
   ========================================================================== */

function paint(hex, a) {
  var h = String(hex).replace('#', '');
  var n = parseInt(h, 16);
  var p = {
    type: 'SOLID',
    color: { r: ((n >> 16) & 255) / 255, g: ((n >> 8) & 255) / 255, b: (n & 255) / 255 }
  };
  if (a != null && a < 1) p.opacity = a;
  return p;
}

/* Grows along the parent's primary axis; S stretches across the cross axis. */
function G(n) {
  if (n) {
    n.layoutGrow = 1;
    /* a text column that grows keeps its text at the inline-start edge */
    if (n.layoutMode === 'VERTICAL') n.counterAxisAlignItems = RTL ? 'MAX' : 'MIN';
  }
  return n;
}

/* inline-start / inline-end offsets for absolutely positioned children */
function startX(containerW, elW) { return RTL ? containerW - elW : 0; }
function endX(containerW, elW) { return RTL ? 0 : containerW - elW; }
function S(n) { if (n) n.layoutAlign = 'STRETCH'; return n; }

/* Absolutely positioned child inside an auto-layout (or free) parent. */
/* Marks a child to be absolutely positioned inside its parent. The real
   layoutPositioning flag can only be set AFTER the node is appended to an
   auto-layout parent (Figma throws otherwise), so frame() applies it.
   Figma nodes are NOT extensible (assigning n._abs throws "object is not
   extensible"), so the pending coordinates live in a WeakMap side table. */
var ABS_PENDING = new WeakMap();
function ABS(n, x, y) {
  if (!n) return n;
  ABS_PENDING.set(n, { x: x, y: y });
  if (n.parent && n.parent.layoutMode && n.parent.layoutMode !== 'NONE') {
    n.layoutPositioning = 'ABSOLUTE';
    n.x = x; n.y = y;
  }
  return n;
}

/* Figma drop shadow (the CSS --shadow-dialog); silently skipped on the mock. */
function shadow(n, alpha, blur, dy) {
  try {
    n.effects = [{
      type: 'DROP_SHADOW',
      color: { r: 0, g: 0, b: 0, a: alpha == null ? 0.3 : alpha },
      offset: { x: 0, y: dy == null ? 16 : dy },
      radius: blur == null ? 48 : blur,
      spread: 0,
      visible: true,
      blendMode: 'NORMAL'
    }];
  } catch (e) {}
  return n;
}

/* focus ring — box-shadow: 0 0 0 3px var(--accent-soft) */
function ring(n, hex, a, spread) {
  var h = String(hex).replace('#', '');
  var v = parseInt(h, 16);
  try {
    n.effects = [{
      type: 'DROP_SHADOW',
      color: { r: ((v >> 16) & 255) / 255, g: ((v >> 8) & 255) / 255, b: (v & 255) / 255, a: a == null ? 0.16 : a },
      offset: { x: 0, y: 0 },
      radius: 0,
      spread: spread == null ? 3 : spread,
      visible: true,
      blendMode: 'NORMAL'
    }];
  } catch (e) {}
  return n;
}

/* ---------------------------------------------------------------- text --- */

function txt(str, o) {
  o = o || {};
  var t = figma.createText();
  var fam = o.font === 'wordmark' ? FONTS.wordmark : FONTS.sans;
  var w = o.w || 400;
  t.fontName = { family: fam.family, style: fam.styles[w] || fam.styles[400] || fam.styles[700] };
  t.fontSize = o.size || 13;
  t.fills = [paint(o.color || K.ink, o.alpha)];
  t.characters = str;
  t.lineHeight = { unit: 'PIXELS', value: o.lh || Math.round((o.size || 13) * 1.45) };
  if (o.lsPx) t.letterSpacing = { unit: 'PIXELS', value: o.lsPx };
  else if (o.ls) t.letterSpacing = { unit: 'PERCENT', value: o.ls };
  if (o.width != null) {
    t.resize(o.width, 12);
    t.textAutoResize = 'HEIGHT';
    t.textAlignHorizontal = o.align || (RTL ? 'RIGHT' : 'LEFT');
  } else {
    t.textAutoResize = 'WIDTH_AND_HEIGHT';
  }
  if (o.name) t.name = o.name;
  return t;
}

/* -------------------------------------------------------------- frames --- */

function frame(name, o, kids) {
  o = o || {};
  kids = (kids || []).filter(Boolean);
  var f = figma.createFrame();
  f.name = name;
  if (o.G) {
    f.layoutGrow = 1;
    if (o.dir === 'V' && !o.align) f.counterAxisAlignItems = RTL ? 'MAX' : 'MIN';
  }
  f.fills = o.bg ? [paint(o.bg, o.bgA)] : [];
  f.clipsContent = !!o.clip;
  if (o.stroke) {
    f.strokes = [paint(o.stroke, o.strokeA)];
    f.strokeWeight = o.sw || 1;
    f.strokeAlign = 'INSIDE';
    if (o.dash) f.dashPattern = [4, 3];
  }
  if (o.radius) f.cornerRadius = o.radius;
  if (o.opacity != null) f.opacity = o.opacity;

  var isH = o.dir === 'H';
  var isV = o.dir === 'V';
  if (isH || isV) {
    f.layoutMode = isH ? 'HORIZONTAL' : 'VERTICAL';
    f.itemSpacing = o.gap || 0;
    var px = o.px != null ? o.px : (o.pad != null ? o.pad : 0);
    var py = o.py != null ? o.py : (o.pad != null ? o.pad : 0);
    f.paddingLeft = o.pl != null ? o.pl : px;
    f.paddingRight = o.pr != null ? o.pr : px;
    f.paddingTop = o.pt != null ? o.pt : py;
    f.paddingBottom = o.pb != null ? o.pb : py;
    f.counterAxisAlignItems = o.align === 'center' ? 'CENTER'
      : o.align === 'end' || o.align === 'max' ? 'MAX'
      : o.align === 'baseline' ? 'BASELINE' : 'MIN';
    /* RTL note: a fixed-width H row keeps its content at the inline-start
       (right) edge — Figma's MAX — unless the caller says otherwise. */
    f.primaryAxisAlignItems = o.justify === 'center' ? 'CENTER'
      : o.justify === 'end' ? 'MAX'
      : o.justify === 'between' ? 'SPACE_BETWEEN'
      : o.justify === 'start' ? 'MIN'
      : (isH && o.w != null ? (RTL ? 'MAX' : 'MIN') : 'MIN');
  }

  var list = (isH && RTL) ? kids.slice().reverse() : kids;
  list.forEach(function (k) {
    f.appendChild(k);
    var ab = ABS_PENDING.get(k);
    if (ab) {
      if (isH || isV) k.layoutPositioning = 'ABSOLUTE';
      k.x = ab.x; k.y = ab.y;
    }
  });

  if (isH || isV) {
    var wFixed = o.w != null;
    var hFixed = o.h != null;
    f.primaryAxisSizingMode = 'FIXED';
    f.counterAxisSizingMode = 'FIXED';
    f.resize(wFixed ? o.w : 8, hFixed ? o.h : 8);
    if (isH) {
      if (!wFixed) f.primaryAxisSizingMode = 'AUTO';
      if (!hFixed) f.counterAxisSizingMode = 'AUTO';
    } else {
      if (!hFixed) f.primaryAxisSizingMode = 'AUTO';
      if (!wFixed) f.counterAxisSizingMode = 'AUTO';
    }
  } else {
    f.resize(o.w || 100, o.h || 100);
  }
  return f;
}

function spacer() {
  var n = frame('spacer', { w: 1, h: 1 });
  n.layoutGrow = 1;
  return n;
}

/* 1px rule; S() stretches it across a VERTICAL parent */
function rule(color, a) {
  return S(frame('rule', { w: 10, h: 1, bg: color || K.border, bgA: a }));
}
function vrule(h, color, a) {
  return frame('vrule', { w: 1, h: h || 32, bg: color || K.border, bgA: a });
}

/* --------------------------------------------------------------- icons --- */

function icon(name, color, size) {
  var inner = ICONS[name] || ICONS['i-info'];
  var s = size || 20;
  var col = color || K.ink2;
  var sw = s <= 13 ? 2 : 1.7;
  var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="' + s + '" height="' + s +
    '" viewBox="0 0 24 24" fill="none" stroke="' + col +
    '" stroke-width="' + sw + '" stroke-linecap="round" stroke-linejoin="round">' +
    inner.replace(/currentColor/g, col) + '</svg>';
  var n = figma.createNodeFromSvg(svg);
  n.name = 'icon/' + name;
  n.fills = [];
  n.clipsContent = false;
  n.resize(s, s);
  return n;
}

/* ------------------------------------------------------------ atoms ------ */

function dot(color, size) {
  var s = size || 6;
  return frame('dot', { w: s, h: s, radius: 999, bg: color });
}

function avatar(initials, size, muted) {
  var s = size || 40;
  var fs = s >= 40 ? 13 : s >= 32 ? 11 : 10;
  return frame('avatar/' + initials, {
    dir: 'H', w: s, h: s, radius: 999, align: 'center', justify: 'center',
    bg: muted ? K.surface2 : K.accentSoft, bgA: muted ? 1 : K.accentSoftA,
    stroke: muted ? K.border : K.accentBorder, strokeA: muted ? 1 : K.accentBorderA
  }, [
    txt(initials, { size: fs, w: 700, color: muted ? K.ink2 : K.accent, lh: Math.round(fs * 1.4) })
  ]);
}

/* tag tones → {bg, bgA, stroke, strokeA, color} */
function toneOf(tone) {
  if (tone === 'ok') return { bg: K.successSoft, bgA: K.successSoftA, stroke: K.success, strokeA: 1, color: K.success };
  if (tone === 'warn') return { bg: K.warningSoft, bgA: K.warningSoftA, stroke: K.warning, strokeA: 1, color: K.warning };
  if (tone === 'bad') return { bg: K.dangerSoft, bgA: K.dangerSoftA, stroke: K.danger, strokeA: 1, color: K.danger };
  if (tone === 'acc') return { bg: K.accentSoft, bgA: K.accentSoftA, stroke: K.accentBorder, strokeA: K.accentBorderA, color: K.accentInk };
  return { bg: K.surface2, bgA: 1, stroke: K.border, strokeA: 1, color: K.ink2 };
}

function tag(label, tone, o) {
  o = o || {};
  var t = toneOf(tone);
  var kids = [];
  if (o.dot) kids.push(dot(t.color, 6));
  if (o.icon) kids.push(icon(o.icon, t.color, 13));
  kids.push(txt(label, { size: o.size || 11, w: 700, color: t.color, lh: 16 }));
  return frame('tag/' + label, {
    dir: 'H', h: o.h || 24, px: 8, gap: 4, radius: 999, align: 'center',
    bg: t.bg, bgA: t.bgA, stroke: t.stroke, strokeA: t.strokeA
  }, kids);
}

function pill(label, o) {
  o = o || {};
  var on = !!o.on;
  var fg = on ? K.onAccent : K.ink2;
  var kids = [];
  if (o.dot) kids.push(dot(on ? K.onAccent : o.dot, 6));
  kids.push(txt(label, { size: 12, w: 700, color: fg, lh: 18 }));
  if (o.count != null) kids.push(txt(String(o.count), { size: 11, w: 700, color: on ? K.onAccent : K.inkMuted, alpha: on ? 0.8 : 1, lh: 16 }));
  return frame('pill/' + label, {
    dir: 'H', w: o.w, h: o.h || 34, px: o.px != null ? o.px : 12, gap: o.gap != null ? o.gap : 6, radius: 999, align: 'center',
    bg: on ? K.accent : K.surface, stroke: on ? K.accent : K.border
  }, kids);
}

function seg(items, active) {
  return frame('seg', {
    dir: 'H', h: 36, px: 3, py: 3, gap: 2, radius: 999, align: 'center',
    bg: K.surface2, stroke: K.border
  }, items.map(function (it, i) {
    var on = i === active;
    return frame('seg-item/' + it.label, {
      dir: 'H', h: 28, px: 10, gap: 5, radius: 999, align: 'center',
      bg: on ? K.surface : null, stroke: on ? K.border : null
    }, [
      it.icon ? icon(it.icon, on ? K.ink : K.ink2, 16) : null,
      txt(it.label, { size: 12, w: 700, color: on ? K.ink : K.ink2, lh: 16 })
    ]);
  }));
}

function iconBtn(name, o) {
  o = o || {};
  var s = o.size || 40;
  var kids = [icon(name, o.color || K.ink2, o.iconSize || 16)];
  if (o.dot) {
    var d = frame('dot-badge', { w: 8, h: 8, radius: 999, bg: K.danger, stroke: K.surface, sw: 2 });
    kids.push(ABS(d, RTL ? 8 : s - 16, 7));
  }
  return frame('icon-btn/' + name, {
    dir: 'H', w: s, h: s, radius: 999, align: 'center', justify: 'center',
    bg: o.outline ? K.surface : null, stroke: o.outline ? K.border : null
  }, kids);
}

/* kinds: outline | primary | soft | ghost | danger | primary-off */
function btn(label, o) {
  o = o || {};
  var kind = o.kind || 'outline';
  var sm = !!o.sm;
  var lg = !!o.lg;
  var h = o.h || (lg ? 48 : sm ? 34 : 40);
  var fs = o.size || (lg ? 14 : sm ? 12 : 13);
  var px = o.px != null ? o.px : (lg ? 20 : sm ? 10 : 14);
  var gap = o.gap != null ? o.gap : (sm ? 6 : 8);
  var bg = null, bgA = 1, stroke = null, strokeA = 1, fg = K.ink;
  if (kind === 'primary') { bg = K.accent; stroke = K.accent; fg = K.onAccent; }
  else if (kind === 'soft') { bg = K.accentSoft; bgA = K.accentSoftA; stroke = K.accentBorder; strokeA = K.accentBorderA; fg = K.accentInk; }
  else if (kind === 'ghost') { fg = o.color || K.ink2; }
  else if (kind === 'danger') { bg = K.surface; stroke = K.danger; fg = K.danger; }
  else if (kind === 'primary-off') { bg = K.surface2; stroke = K.border; fg = K.inkMuted; }
  else { bg = K.surface; stroke = K.borderControl; fg = K.ink; }
  if (o.color && kind !== 'ghost') fg = o.color;
  var kids = [];
  if (o.icon) kids.push(icon(o.icon, fg, 16));
  if (label) kids.push(txt(label, { size: fs, w: 700, color: fg, lh: Math.round(fs * 1.45) }));
  if (o.amount) kids.push(txt(o.amount, { size: fs, w: 700, color: fg, lh: Math.round(fs * 1.45) }));
  if (o.after) kids.push(txt(o.after, { size: fs, w: 700, color: fg, lh: Math.round(fs * 1.45) }));
  return frame('btn/' + (label || o.amount || 'action'), {
    dir: 'H', h: h, px: px, gap: gap, radius: 12, align: 'center', justify: 'center',
    w: o.w, bg: bg, bgA: bgA, stroke: stroke, strokeA: strokeA,
    opacity: o.opacity != null ? o.opacity : (o.dim ? 0.55 : null)
  }, kids);
}

function link(label, o) {
  o = o || {};
  var c = o.color || K.accentInk;
  return frame('link/' + label, { dir: 'H', px: 4, py: 4, align: 'center' }, [
    txt(label, { size: o.size || 12, w: 700, color: c, lh: 18 })
  ]);
}

/* .money — direction: ltr → number on the left, currency on its right */
function money(amount, o) {
  o = o || {};
  var size = o.size || 16;
  var color = o.color || K.ink;
  var curSize = o.curSize || Math.max(9, Math.round(size * 0.62));
  var curColor = o.curColor || (o.warn ? K.warning : K.ink2);
  var curT = txt(o.cur || L('ج.م', 'EGP'), { size: curSize, w: 700, color: curColor, lh: Math.round(curSize * 1.4) });
  var amtT = txt(amount, { size: size, w: 700, color: color, lh: o.lh || Math.round(size * 1.45), ls: -1 });
  /* visual order is always: number on the left, currency on its right */
  return frame('money', { dir: 'H', gap: o.gap == null ? 4 : o.gap, align: 'baseline' }, RTL ? [curT, amtT] : [amtT, curT]);
}

/* masked blind-close figure: lock + dots (direction: ltr in CSS) */
function mask() {
  return frame('mask', { dir: 'H', gap: 6, align: 'center' }, [
    txt('••••••', { size: 15, w: 700, color: K.ink2, lh: 22, lsPx: 2 }),
    icon('i-lock', K.inkMuted, 16)
  ]);
}

/* small count bubble used in section heads / panel heads / inboxes */
function countBubble(n, tone, o) {
  o = o || {};
  var t = toneOf(tone || 'muted');
  var size = o.size || 22;
  return frame('count/' + n, {
    dir: 'H', h: size, px: o.px != null ? o.px : 7, radius: 999, align: 'center', justify: 'center',
    bg: t.bg, bgA: t.bgA, stroke: t.stroke, strokeA: t.strokeA
  }, [
    txt(String(n), { size: o.fs || 11, w: 700, color: t.color, lh: 14 })
  ]);
}

/* ------------------------------------------------------- mixed runs ------ */

/* parts: string | node ; written in RTL reading order */
function mix(parts, o) {
  o = o || {};
  var base = { size: o.size || 11.5, color: o.color || K.ink2, w: o.w || 400, lh: o.lh || 16 };
  var kids = parts.map(function (p) {
    if (p && typeof p.appendChild === 'function') return p;
    return txt(String(p), base);
  });
  return frame('mix', { dir: 'H', gap: o.gap == null ? 3 : o.gap, align: o.align || 'baseline', w: o.width }, kids);
}

/* ==========================================================================
   COMPOSITES — shared between live-ops rail, checkout, and the sheets
   ========================================================================== */

/* section head: mark + h2 + count + hint */
function sectionHead(title, count, hint, tone, o) {
  o = o || {};
  var mark = tone === 'attn' ? K.warning : tone === 'run' ? K.success : tone === 'up' ? K.accent
    : tone === 'free' ? K.borderControl : K.inkMuted;
  return frame('section-head/' + title, { dir: 'H', gap: 8, align: 'center', pb: 10, w: o.w }, [
    frame('mark', { w: 3, h: 16, radius: 3, bg: mark }),
    txt(title, { size: 15, w: 700, color: K.ink, lh: 22 }),
    count != null ? countBubble(count, 'muted', { size: 22 }) : null,
    hint ? txt(hint, { size: 11.5, w: 400, color: K.inkMuted, lh: 16 }) : null
  ]);
}

/* note line: 13px icon + 10.5px text, wraps at o.w */
function note(text, o) {
  o = o || {};
  var c = o.warn ? K.warning : K.inkMuted;
  return frame('note', { dir: 'H', gap: 6, align: 'min', w: o.w }, [
    icon(o.icon || 'i-info', c, 13),
    txt(text, { size: o.size || 10.5, w: 400, color: c, lh: 15, width: o.w ? o.w - 19 : null })
  ]);
}

/* card head: icon + h2 + right slot */
function cardHead(iconName, title, right, o) {
  o = o || {};
  return frame('card-head/' + title, { dir: 'H', gap: 8, align: 'center', pb: 4 }, [
    icon(iconName, K.ink2, 16),
    txt(title, { size: 14, w: 700, color: K.ink, lh: 20 }),
    spacer(),
    right || null
  ]);
}

/* .card — V frame, padding 10/12, radius 16, border */
function card(name, kids, o) {
  o = o || {};
  return frame('card/' + name, {
    dir: 'V', w: o.w, px: o.px != null ? o.px : 12, py: o.py != null ? o.py : 10,
    radius: 16, bg: o.bg || K.surface, stroke: o.stroke || K.border, gap: o.gap || 0,
    clip: false
  }, kids);
}

/* .kv row — label right, value left, top rule handled by caller */
function kvRow(k, v, o) {
  o = o || {};
  var valNode = (v && typeof v.appendChild === 'function') ? v
    : txt(String(v), { size: 12.5, w: 700, color: o.vColor || K.ink, lh: 18 });
  return frame('kv', { dir: 'H', justify: 'between', align: 'center', py: o.py != null ? o.py : 7, gap: 8, w: o.w }, [
    txt(k, { size: 12.5, w: 400, color: K.ink2, lh: 18 }),
    valNode
  ]);
}

/* .hsum row (handover) — b is 14px */
function hsumRow(kids, o) {
  o = o || {};
  return frame('hsum', { dir: 'H', justify: 'between', align: 'center', gap: 8, py: 9, w: o.w }, kids);
}

/* .billline */
function billLine(title, sub, amount, o) {
  o = o || {};
  var amt = (amount && typeof amount.appendChild === 'function') ? amount
    : txt(String(amount), { size: 13, w: 700, color: K.ink, lh: 18 });
  return frame('billline', { dir: 'H', align: 'min', gap: 10, py: o.py != null ? o.py : 6, w: o.w }, [
    frame('what', { dir: 'V', w: o.w ? o.w - 60 : null }, [
      txt(title, { size: 12.5, w: 700, color: K.ink, lh: 18, width: o.w ? o.w - 60 : null }),
      txt(sub, { size: 11, w: 400, color: K.ink2, lh: 16, width: o.w ? o.w - 60 : null })
    ]),
    amt
  ]);
}

/* .totalrow — rule + row */
function totalRow(label, amountNode, o) {
  o = o || {};
  var val = (amountNode && typeof amountNode.appendChild === 'function') ? amountNode
    : txt(String(amountNode), { size: 15, w: 700, color: K.ink, lh: 22 });
  var row = frame('totalrow', { dir: 'H', justify: 'between', align: 'center', pt: o.pt != null ? o.pt : 6, pb: o.pb || 0, w: o.w }, [
    txt(label, { size: 13, w: 400, color: o.labelColor || K.ink, lh: 18 }),
    val
  ]);
  if (o.noRule) return row;
  return frame('totalrow-wrap', { dir: 'V', w: o.w }, [rule(K.border), row]);
}

/* .duebox */
function dueBox(label, small, valueNode, o) {
  o = o || {};
  return frame('duebox', {
    dir: 'H', align: 'center', gap: 10, px: 12, py: o.py != null ? o.py : 8, radius: 12, mt: o.mt != null ? o.mt : 8, w: o.w,
    bg: K.surface2, stroke: K.border
  }, [
    frame('label', { dir: 'V', w: o.w ? o.w - 24 - 20 - 110 : null }, [
      txt(label, { size: 12, w: 700, color: K.ink, lh: 16 }),
      txt(small, { size: 10.5, w: 400, color: K.inkMuted, lh: 14, width: o.w ? o.w - 160 : null })
    ]),
    valueNode
  ]);
}

/* .timer — big tabular value (28/36) */
function timerVal(val, tone, size, lh) {
  var s = size || 28;
  return txt(val, { size: s, w: 700, color: tone === 'bad' ? K.danger : tone === 'muted' ? K.ink2 : K.ink, lh: lh || Math.round(s * 1.3), ls: -2 });
}

/* .stepper — done pill + line + current pill */
function stepper(doneLabel, onLabel, o) {
  o = o || {};
  var sm = !!o.compact;
  var h = sm ? 22 : 24, px = sm ? 6 : 8, fs = sm ? 10.5 : 11, lh = sm ? 13 : 14;
  return frame('stepper', { dir: 'H', align: 'center', gap: sm ? 4 : 6 }, [
    frame('step/done', { dir: 'H', h: h, px: px, radius: 999, align: 'center', gap: 4, bg: K.successSoft, bgA: K.successSoftA }, [
      icon('i-check', K.success, 12),
      txt(doneLabel, { size: fs, w: 700, color: K.success, lh: lh })
    ]),
    frame('step-line', { w: sm ? 8 : 12, h: 1, bg: K.border }),
    frame('step/on', { dir: 'H', h: h, px: px, radius: 999, align: 'center', gap: 4, bg: K.accentSoft, bgA: K.accentSoftA }, [
      txt(onLabel, { size: fs, w: 700, color: K.accentInk, lh: lh })
    ])
  ]);
}

/* .conn pill */
function connPill(o) {
  o = o || {};
  var h = o.h || 34;
  return frame('conn', {
    dir: 'H', h: h, px: o.px != null ? o.px : 12, gap: 6, radius: 999, align: 'center',
    bg: K.successSoft, bgA: K.successSoftA, stroke: K.border
  }, [
    dot(K.success, 7),
    txt(L('متصل', 'Online'), { size: o.fs || 12, w: 700, color: K.success, lh: 16 })
  ]);
}

/* .searchbar — 220x40 pill */
function searchBar(w) {
  return frame('searchbar', {
    dir: 'H', w: w || 220, h: 40, px: 12, gap: 8, radius: 999, align: 'center',
    bg: K.surface2, stroke: K.border
  }, [
    icon('i-search', K.inkMuted, 16),
    G(txt(L('ابحث عن غرفة أو عميل', 'Search rooms or customers'), { size: 13, w: 400, color: K.inkMuted, lh: 18 })),
    frame('kbd', { dir: 'H', h: 18, px: 5, radius: 4, align: 'center', bg: K.surface, stroke: K.border }, [
      txt('⌘K', { size: 10, w: 700, color: K.ink2, lh: 12 })
    ])
  ]);
}

/* .req card (service request) */
function reqCard(o) {
  var padX = o.px != null ? o.px : 9;
  var cw = o.w ? o.w - 2 - 2 * padX : null;
  var tone = o.tone || 'warn';
  var toneColor = tone === 'acc' ? K.accentInk : tone === 'warn' ? K.warning : K.ink2;
  var btns = o.actions.map(function (a, i) {
    return btn(a.label, { kind: a.kind, sm: o.smBtns, icon: a.icon, w: a.kind === 'ghost' ? null : undefined });
  });
  var actRow;
  if (btns.length === 1) {
    var b = btns[0];
    b.layoutGrow = 1;
    actRow = frame('req-actions', { dir: 'H', gap: 6, pt: 8, w: cw }, [b]);
  } else {
    btns[0].layoutGrow = 1; btns[1].layoutGrow = 1;
    actRow = frame('req-actions', { dir: 'H', gap: 6, pt: 8, w: cw }, btns);
  }
  return frame('req/' + o.type, {
    dir: 'V', w: o.w, px: o.px != null ? o.px : 9, py: o.py != null ? o.py : 7,
    radius: 12, bg: K.surface, stroke: K.border
  }, [
    frame('req-top', { dir: 'H', align: 'center', gap: 6, pb: 4, w: o.w ? o.w - 2 - 2 * (o.px != null ? o.px : 9) : null }, [
      icon(o.icon, toneColor, 14),
      txt(o.type, { size: 11.5, w: 700, color: toneColor, lh: 16 }),
      spacer(),
      txt(o.time, { size: 10.5, w: 400, color: K.inkMuted, lh: 14 })
    ]),
    txt(o.room, { size: 13, w: 700, color: K.ink, lh: 18 }),
    txt(o.meta, { size: 11.5, w: 400, color: K.ink2, lh: 16 }),
    o.note ? frame('req-note', {
      dir: 'H', w: o.w ? o.w - 2 - 2 * (o.px != null ? o.px : 9) : null, px: 8, py: 3, radius: 8, mt: 5, bg: K.surface2
    }, [
      txt(o.note, { size: 11.5, w: 400, color: K.ink2, lh: 17, width: o.w ? o.w - 2 - 2 * (o.px != null ? o.px : 9) - 16 : null })
    ]) : null,
    actRow
  ]);
}

/* .panel — header strip + body */
function panel(o) {
  var tone = o.countTone || 'muted';
  var head = frame('panel-head', { dir: 'H', align: 'center', gap: 8, px: 12, py: 8, bg: K.surface2, w: o.w }, [
    icon(o.icon, o.iconColor || K.ink2, 16),
    txt(o.title, { size: 13, w: 700, color: K.ink, lh: 18 }),
    countBubble(o.count, tone, { size: 20, px: 6 })
  ]);
  return frame('panel/' + o.title, {
    dir: 'V', w: o.w, radius: 16, bg: K.surface, stroke: K.border, clip: true
  }, [
    head,
    rule(K.border),
    frame('panel-body', {
      dir: 'V', w: o.w, px: o.bodyPx != null ? o.bodyPx : 12,
      pt: o.bodyPt != null ? o.bodyPt : 10, pb: o.bodyPb != null ? o.bodyPb : 10, gap: 0
    }, o.body)
  ]);
}

/* .transfer row (amount + meta + action) */
function transferRow(o) {
  return frame('transfer', { dir: 'H', align: 'center', gap: 10, py: o.py != null ? o.py : 6, w: o.w }, [
    frame('info', { dir: 'V', w: o.w ? o.w - 2 - (o.btnW || 70) - 10 : null }, [
      money(o.amount, { size: 14, color: K.ink, lh: 20 }),
      txt(o.line1, { size: 11.5, w: 400, color: K.ink2, lh: 16 }),
      txt(o.line2, { size: 12, w: 400, color: K.inkMuted, lh: 20 })
    ]),
    btn(L('مراجعة', 'Review'), { sm: true, w: o.btnW || 62 })
  ]);
}

/* vertical gap inside a V stack (margin emulation) */
function vgap(h) {
  return frame('gap', { w: 1, h: h });
}

/* .pulse — 10px success dot with a 4px soft ring */
function pulseDot(soft, color) {
  return frame('pulse', {
    dir: 'H', w: 18, h: 18, radius: 999, align: 'center', justify: 'center',
    bg: soft || K.successSoft, bgA: color ? 1 : K.successSoftA
  }, [
    dot(color || K.success, 10)
  ]);
}

/* .foot-meta — 13px icon + 10.5px muted text */
function footMeta(text, iconName, o) {
  o = o || {};
  return frame('foot-meta', { dir: 'H', gap: 5, align: 'center' }, [
    icon(iconName || 'i-shield', K.inkMuted, 13),
    txt(text, { size: 10.5, w: 400, color: K.inkMuted, lh: 15, width: o.width || null })
  ]);
}

/* .empty — dashed empty-state block (full + small variants) */
function emptyBlock(o) {
  var sm = !!o.sm;
  var icoSize = sm ? 36 : 52;
  var kids = [
    frame('ico', { dir: 'H', w: icoSize, h: icoSize, radius: 999, align: 'center', justify: 'center', bg: K.accentSoft, bgA: K.accentSoftA }, [
      icon(o.icon || 'i-pulse', K.accent, sm ? 16 : 20)
    ]),
    txt(o.title, { size: sm ? 12.5 : 16, w: 700, color: K.ink, lh: sm ? 18 : 24, align: 'CENTER', width: o.w ? o.w - (sm ? 26 : 42) : null }),
    txt(o.text, { size: sm ? 11 : 12, w: 400, color: K.ink2, lh: sm ? 18 : 20, align: 'CENTER', width: o.w ? Math.min(o.w - (sm ? 26 : 42), sm ? 999 : 300) : null })
  ];
  if (o.button) kids.push(frame('row', { dir: 'H', pt: 10, justify: 'center' }, [btn(o.button, { kind: 'primary', icon: o.buttonIcon || 'i-plus' })]));
  return frame('empty' + (sm ? '/sm' : ''), {
    dir: 'V', w: o.w, px: sm ? 12 : 20, py: sm ? 18 : 34, gap: 6, radius: 16,
    align: 'center', bg: K.surface,
    stroke: sm ? K.border : K.borderControl, dash: !sm
  }, kids);
}
