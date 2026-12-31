/* ==========================================================================
   Equipment artwork — device stages for the Live Ops cards (v3).

   Each stage is one self-contained SVG (rounded dark panel + device vector
   art) plus a known screen rectangle where the live counter is overlaid as
   real Figma text. Console and PC share the same TV/monitor + screen rect,
   so the counter always sits "on the device screen"; only the flanking
   hardware changes: console + controller  vs  tower + keyboard + mouse.
   Artwork is never mirrored for RTL (same rule as room_equipment_artwork.dart).
   ========================================================================== */

function hexA(hex, a) {
  var h = String(hex).replace('#', '');
  var n = parseInt(h, 16);
  return 'rgba(' + ((n >> 16) & 255) + ',' + ((n >> 8) & 255) + ',' + (n & 255) + ',' + a + ')';
}

var STAGE_TINT = {
  acc: { tint: '#6d70ff', light: '#c7d2fe', value: '#ffffff' },   /* timed session  */
  bad: { tint: '#f87171', light: '#fecaca', value: '#ffe4e6' },   /* overtime       */
  ok:  { tint: '#34d399', light: '#a7f3d0', value: '#ffffff' },   /* open time      */
  warn: { tint: '#fbbf24', light: '#fde68a', value: '#ffffff' }   /* ending soon    */
};

/* geometry shared by card builder and artwork.
   Layout is three non-overlapping zones: [inline-end flank: controller /
   keyboard+mouse] [centre: TV or monitor with the live screen rect]
   [inline-start flank: console / tower]. The counter overlay only ever sits
   inside the centre screen rect, never under the flanking hardware. */
function stageGeom(W, H) {
  var sw = 128, sh = 60;
  var sx = Math.round((W - sw) / 2), sy = 9;
  return { W: W, H: H, sx: sx, sy: sy, sw: sw, sh: sh, cx: Math.round(W / 2) };
}

function stageSvg(kind, W, H, tintHex, flip) {
  var g = stageGeom(W, H);
  var sx = g.sx, sy = g.sy, sw = g.sw, sh = g.sh, cx = g.cx;
  var rightCx = Math.round((sx + sw + 8 + W) / 2);
  var leftCx = Math.round((sx - 8) / 2);
  var tvX = sx - 5, tvY = sy - 5, tvW = sw + 10, tvH = sh + 10;
  var deskY = H - 5;

  var defs =
    '<defs>' +
    '<linearGradient id="bg" gradientUnits="userSpaceOnUse" x1="' + (flip ? 0 : W) + '" y1="0" x2="' + (flip ? W : 0) + '" y2="' + H + '">' +
      '<stop offset="0" stop-color="' + hexA(tintHex, 0.55) + '"/>' +
      '<stop offset="0.55" stop-color="#101a2e"/>' +
      '<stop offset="1" stop-color="#070c17"/>' +
    '</linearGradient>' +
    '<radialGradient id="glow" cx="50%" cy="50%" r="50%">' +
      '<stop offset="0" stop-color="' + hexA(tintHex, 0.42) + '"/>' +
      '<stop offset="1" stop-color="' + hexA(tintHex, 0) + '"/>' +
    '</radialGradient>' +
    '<linearGradient id="scr" x1="0" y1="0" x2="0" y2="1">' +
      '<stop offset="0" stop-color="#0a1324"/>' +
      '<stop offset="1" stop-color="#121f39"/>' +
    '</linearGradient>' +
    '<linearGradient id="tv" x1="0" y1="0" x2="0" y2="1">' +
      '<stop offset="0" stop-color="#1b2740"/>' +
      '<stop offset="1" stop-color="#0c1424"/>' +
    '</linearGradient>' +
    '<linearGradient id="white" x1="0" y1="0" x2="1" y2="1">' +
      '<stop offset="0" stop-color="#f8fafc"/>' +
      '<stop offset="1" stop-color="#94a3b8"/>' +
    '</linearGradient>' +
    '<linearGradient id="tower" x1="0" y1="0" x2="1" y2="1">' +
      '<stop offset="0" stop-color="#243149"/>' +
      '<stop offset="1" stop-color="#0d1526"/>' +
    '</linearGradient>' +
    '</defs>';

  var parts = [];
  /* panel */
  parts.push('<rect x="0" y="0" width="' + W + '" height="' + H + '" rx="12" fill="url(#bg)"/>');
  parts.push('<ellipse cx="' + cx + '" cy="' + Math.round(H * 0.42) + '" rx="' + Math.round(W * 0.3) + '" ry="44" fill="url(#glow)"/>');
  /* desk line */
  parts.push('<rect x="0" y="' + (deskY + 1) + '" width="' + W + '" height="' + (H - deskY - 1) + '" fill="rgba(255,255,255,0.035)"/>');
  parts.push('<rect x="14" y="' + deskY + '" width="' + (W - 28) + '" height="1" fill="rgba(255,255,255,0.10)"/>');

  /* ---- TV / monitor (shared) ---- */
  parts.push('<rect x="' + (cx - 12) + '" y="' + (tvY + tvH - 1) + '" width="24" height="' + (deskY - tvY - tvH + 1) + '" rx="2" fill="#1e293b"/>');
  parts.push('<rect x="' + (cx - 36) + '" y="' + (deskY - 4) + '" width="72" height="4" rx="2" fill="#334155"/>');
  parts.push('<rect x="' + tvX + '" y="' + tvY + '" width="' + tvW + '" height="' + tvH + '" rx="10" fill="url(#tv)" stroke="rgba(255,255,255,0.16)" stroke-width="1"/>');
  parts.push('<rect x="' + sx + '" y="' + sy + '" width="' + sw + '" height="' + sh + '" rx="6" fill="url(#scr)" stroke="rgba(255,255,255,0.14)" stroke-width="1"/>');
  parts.push('<rect x="' + (sx + 8) + '" y="' + (sy + 5) + '" width="' + (sw - 16) + '" height="1" fill="rgba(255,255,255,0.07)"/>');
  /* power led */
  parts.push('<circle cx="' + (cx + tvW / 2 - 9) + '" cy="' + (tvY + tvH - 4) + '" r="1.6" fill="' + hexA(tintHex, 0.95) + '"/>');

  if (kind === 'pc') {
    /* tower on the inline-start flank */
    var tx = rightCx - 13, ty = 22, tw = 26, th = deskY - ty - 2;
    parts.push('<rect x="' + tx + '" y="' + ty + '" width="' + tw + '" height="' + th + '" rx="5" fill="url(#tower)" stroke="rgba(255,255,255,0.18)" stroke-width="1"/>');
    parts.push('<rect x="' + (tx + 4) + '" y="' + (ty + 6) + '" width="' + (tw - 8) + '" height="' + Math.round(th * 0.52) + '" rx="3" fill="' + hexA(tintHex, 0.18) + '" stroke="' + hexA(tintHex, 0.55) + '" stroke-width="1"/>');
    parts.push('<circle cx="' + rightCx + '" cy="' + (ty + 15) + '" r="4.6" fill="none" stroke="' + hexA(tintHex, 0.85) + '" stroke-width="1.3"/>');
    parts.push('<circle cx="' + rightCx + '" cy="' + (ty + 27) + '" r="4.6" fill="none" stroke="' + hexA(tintHex, 0.55) + '" stroke-width="1.3"/>');
    parts.push('<rect x="' + (tx + 5) + '" y="' + (ty + th - 11) + '" width="' + (tw - 10) + '" height="2" rx="1" fill="' + hexA(tintHex, 0.9) + '"/>');
    /* keyboard + mouse on the inline-end flank */
    var kx = leftCx - 30, ky = deskY - 24, kw = 58, kh = 20;
    parts.push('<rect x="' + kx + '" y="' + ky + '" width="' + kw + '" height="' + kh + '" rx="4" fill="#1c2940" stroke="rgba(255,255,255,0.20)" stroke-width="1"/>');
    for (var r = 0; r < 2; r++) {
      parts.push('<rect x="' + (kx + 6) + '" y="' + (ky + 6 + r * 6) + '" width="' + (kw - 12) + '" height="2" rx="1" fill="rgba(255,255,255,0.16)"/>');
    }
    parts.push('<rect x="' + (kx + 16) + '" y="' + (ky + 14) + '" width="26" height="2" rx="1" fill="' + hexA(tintHex, 0.55) + '"/>');
    var mx = leftCx + 36, my = deskY - 20;
    parts.push('<rect x="' + mx + '" y="' + my + '" width="12" height="18" rx="6" fill="#1c2940" stroke="rgba(255,255,255,0.20)" stroke-width="1"/>');
    parts.push('<rect x="' + (mx + 5) + '" y="' + (my + 4) + '" width="2" height="4" rx="1" fill="' + hexA(tintHex, 0.9) + '"/>');
  } else {
    /* console: slim vertical unit on the inline-start flank */
    var px = rightCx - 10, py = 20, ph = deskY - py - 2;
    parts.push('<rect x="' + (px - 4) + '" y="' + py + '" width="' + 28 + '" height="' + ph + '" rx="9" fill="url(#white)" stroke="rgba(255,255,255,0.55)" stroke-width="0.8"/>');
    parts.push('<rect x="' + (px + 7) + '" y="' + (py + 5) + '" width="6" height="' + (ph - 10) + '" rx="3" fill="#0b1220"/>');
    parts.push('<rect x="' + (px + 9) + '" y="' + (py + 12) + '" width="2" height="14" rx="1" fill="' + hexA(tintHex, 0.95) + '"/>');
    parts.push('<rect x="' + (px + 1) + '" y="' + (py + 8) + '" width="2" height="' + (ph - 16) + '" rx="1" fill="rgba(15,23,42,0.35)"/>');
    parts.push('<rect x="' + (px + 17) + '" y="' + (py + 8) + '" width="2" height="' + (ph - 16) + '" rx="1" fill="rgba(15,23,42,0.35)"/>');
    /* controller on the inline-end flank */
    var cxx = leftCx, cy = deskY - 30;
    parts.push('<path d="M' + (cxx - 22) + ' ' + (cy + 12) + ' q0-11 12-11 h20 q12 0 12 11 l3 13 q1.5 8-4.5 8.5 q-5 0.5-8.5-4 l-3.5-5.5 h-18 l-3.5 5.5 q-3.5 4.5-8.5 4 q-6-0.5-4.5-8.5 z" fill="url(#white)" stroke="rgba(255,255,255,0.55)" stroke-width="0.8"/>');
    parts.push('<rect x="' + (cxx - 7) + '" y="' + (cy + 4) + '" width="14" height="9" rx="3" fill="#0b1220"/>');
    parts.push('<circle cx="' + (cxx - 13) + '" cy="' + (cy + 19) + '" r="3.4" fill="#0b1220" stroke="rgba(255,255,255,0.35)" stroke-width="0.8"/>');
    parts.push('<circle cx="' + (cxx + 13) + '" cy="' + (cy + 19) + '" r="3.4" fill="#0b1220" stroke="rgba(255,255,255,0.35)" stroke-width="0.8"/>');
    parts.push('<circle cx="' + (cxx - 18) + '" cy="' + (cy + 11) + '" r="1.1" fill="#0b1220"/>');
    parts.push('<circle cx="' + (cxx - 15.5) + '" cy="' + (cy + 8.5) + '" r="1.1" fill="#0b1220"/>');
    parts.push('<circle cx="' + (cxx + 16) + '" cy="' + (cy + 9) + '" r="1.2" fill="' + hexA(tintHex, 0.95) + '"/>');
  }

  /* inner hairline border */
  parts.push('<rect x="0.5" y="0.5" width="' + (W - 1) + '" height="' + (H - 1) + '" rx="11.5" fill="none" stroke="rgba(255,255,255,0.10)" stroke-width="1"/>');

  return '<svg xmlns="http://www.w3.org/2000/svg" width="' + W + '" height="' + H + '" viewBox="0 0 ' + W + ' ' + H + '">' + defs + parts.join('') + '</svg>';
}

/* the device stage as a free frame: artwork + overlaid counter block */
function deviceStage(o) {
  /* o: { kind:'console'|'pc', w, h, tint:'acc'|'bad'|'ok', label, value, sub, locked } */
  var st = STAGE_TINT[o.tint] || STAGE_TINT.acc;
  var g = stageGeom(o.w, o.h);
  var svg = stageSvg(o.kind, o.w, o.h, st.tint, !RTL);
  var art = figma.createNodeFromSvg(svg);
  art.name = 'art/' + o.kind;
  art.fills = [];
  art.clipsContent = false;
  art.resize(o.w, o.h);

  var labelColor = st.light;
  var valueColor = o.tint === 'bad' ? st.value : '#ffffff';
  var over = frame('screen-overlay', { dir: 'V', w: g.sw - 14, h: g.sh - 8, gap: 0, align: 'center', justify: 'center' }, [
    txt(o.label, { size: 9.5, w: 700, color: labelColor, lh: 13, align: 'CENTER' }),
    txt(o.value, { size: 20, w: 700, color: valueColor, lh: 26, ls: -3, align: 'CENTER' }),
    txt(o.sub, { size: 9, w: 400, color: '#ffffff', alpha: 0.62, lh: 12, align: 'CENTER' })
  ]);
  /* the overlay is positioned inside the TV screen rect */
  over.x = g.sx + 7;
  over.y = g.sy + 4;

  var stage = frame('stage/' + o.kind, { w: o.w, h: o.h, radius: 12, clip: true });
  stage.appendChild(art);
  art.x = 0; art.y = 0;
  stage.appendChild(over);
  return stage;
}

/* tiny device glyph chip (rows / tiles) */
function deviceChip(kind, tone) {
  var map = { console: 'i-gamepad', pc: 'i-desktop', billiard: 'i-billiard', vr: 'i-vr', room: 'i-door' };
  var ico = map[kind] || 'i-door';
  var col = tone === 'acc' ? K.accentInk : tone === 'ok' ? K.success : tone === 'warn' ? K.warning : K.ink2;
  return frame('device/' + kind, {
    dir: 'H', w: 28, h: 28, radius: 8, align: 'center', justify: 'center',
    bg: K.surface2, stroke: K.border
  }, [icon(ico, col, 15)]);
}
