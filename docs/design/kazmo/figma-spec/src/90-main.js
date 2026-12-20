/* ==========================================================================
   Entry point — loads fonts, builds every frame, selects them.
   Rows are grouped by language (AR / EN), theme (light / dark) and kind:
   live ops · checkout · edge states · sheets · before/after comparisons.
   ========================================================================== */

async function tryLoadFont(family, style) {
  try {
    await figma.loadFontAsync({ family: family, style: style });
    return true;
  } catch (e) {
    return false;
  }
}

function uniqueStyles(fam) {
  var out = [];
  for (var k in fam.styles) {
    if (out.indexOf(fam.styles[k]) < 0) out.push(fam.styles[k]);
  }
  return out;
}

async function loadCounterFonts() {
  var ok = true;
  var keys = ['sans', 'wordmark'];
  for (var i = 0; i < keys.length; i++) {
    var fam = FONTS[keys[i]];
    var styles = uniqueStyles(fam);
    for (var j = 0; j < styles.length; j++) {
      var loaded = await tryLoadFont(fam.family, styles[j]);
      if (!loaded) ok = false;
    }
  }
  return ok;
}

async function loadCounterFallback() {
  FONTS.sans = FONT_FALLBACK.sans;
  FONTS.wordmark = FONT_FALLBACK.wordmark;
  var keys = ['sans', 'wordmark'];
  for (var i = 0; i < keys.length; i++) {
    var fam = FONTS[keys[i]];
    var styles = uniqueStyles(fam);
    for (var j = 0; j < styles.length; j++) {
      await tryLoadFont(fam.family, styles[j]);
    }
  }
}

/* --------------------------------------------------- before/after frames --- */

function cmpCol(label, tone, card) {
  return frame('cmp-col', { dir: 'V', gap: 8 }, [
    tag(label, tone, { dot: true }),
    card
  ]);
}

function buildCompare(kind) {
  var W = 400, ST = 92;
  var d = { stationW: W, stageH: ST };
  var key = kind === 'pc' ? 'PC card' : kind === 'ps' ? 'PlayStation card' : 'Counter states';
  var titleAr = kind === 'pc' ? 'كارت PC — Open Area' : kind === 'ps' ? 'كارت PlayStation — غرفة' : 'حالات العدّاد';
  var titleEn = kind === 'pc' ? 'PC card — Open Area' : kind === 'ps' ? 'PlayStation card — room' : 'Counter states';
  var subAr = kind === 'pc'
    ? 'نفس المحطة ونفس البيانات (Open Area 1 — PC): الكارت القديم (v2) بجانب الكارت الجديد (v3) — جهاز PC مكتبي، والعدّاد داخل الشاشة يعرض الوقت المنقضي، وشارة «منطقة مفتوحة» على الكارت.'
    : kind === 'ps'
      ? 'نفس الغرفة ونفس البيانات (غرفة 3 — PlayStation 5): الكارت القديم (v2) بجانب الكارت الجديد (v3) — كونسول PlayStation مع الشاشة ويد التحكم، والعدّاد داخل الشاشة يعرض المتبقي للجلسة.'
      : 'العدّاد مربوط بحالة المحطة: وقت مفتوح ← الوقت المنقضي، جلسة محددة ← المتبقي للجلسة، وقت إضافي ← متأخر بالأحمر. العمود الأول قبل، والثاني بعد — والصفوف تشمل محطات Open Area.';
  var subEn = kind === 'pc'
    ? 'Same station, same data (Open Area 1 — PC): the old v2 card beside the new v3 card — a desktop PC rig, the elapsed counter on the screen, and an “Open Area” badge on the card.'
    : kind === 'ps'
      ? 'Same room, same data (Room 3 — PlayStation 5): the old v2 card beside the new v3 card — a PlayStation console with its screen and controller, and the time-left counter on the screen.'
      : 'The counter follows the station state: open time → elapsed, timed session → time left, overtime → red “Overtime”. First column before, second column after — rows include Open Area stations.';

  var head = frame('cmp-head', { dir: 'V', gap: 4 }, [
    txt(L('قبل وبعد — ' + titleAr, 'Before & after — ' + titleEn), { size: 18, w: 700, color: K.ink, lh: 26 }),
    txt(L(subAr, subEn), { size: 12, w: 400, color: K.ink2, lh: 19, width: kind === 'states' ? 1004 : 816 })
  ]);

  var kids = [head];
  if (kind === 'pc' || kind === 'ps') {
    var oldD = legacyAttentionData()[kind];
    var newD = compareNewData()[kind];
    kids.push(frame('cmp-cols', { dir: 'H', gap: 16, align: 'min' }, [
      cmpCol(L('قبل — v2', 'Before — v2'), 'muted', legacyStationCard(oldD, W)),
      cmpCol(L('بعد — v3', 'After — v3'), 'ok', stationCard(newD, d, false))
    ]));
  } else {
    var lo = legacyAttentionData();
    var nw = compareNewData();
    var oldTag = tag(L('قبل — v2', 'Before — v2'), 'muted', { dot: true });
    var newTag = tag(L('بعد — v3', 'After — v3'), 'ok', { dot: true });
    function stateRow(id, labelAr, labelEn, subAr2, subEn2, lk, nk) {
      return frame('cmp-row/' + id, { dir: 'H', gap: 16, align: 'min' }, [
        frame('cmp-label', { dir: 'V', w: 172, gap: 4 }, [
          txt(L(labelAr, labelEn), { size: 12.5, w: 700, color: K.ink, lh: 19, width: 172 }),
          txt(L(subAr2, subEn2), { size: 11, w: 400, color: K.inkMuted, lh: 17, width: 172 })
        ]),
        legacyStationCard(lo[lk], W),
        stationCard(nw[nk], d, false)
      ]);
    }
    kids.push(frame('cmp-grid', { dir: 'V', gap: 16 }, [
      frame('cmp-grid-head', { dir: 'H', gap: 16, align: 'center' }, [frame('cmp-gutter', { w: 172, h: 1 }), oldTag, newTag]),
      stateRow('open', 'وقت مفتوح — العدّاد يعرض الوقت المنقضي', 'Open time — counter shows elapsed',
        'Open Area 1 — PC: الكارت القديم كان بيعرض «متبقّي على الجلسة» لوقت مفتوح', 'Open Area 1 — PC: the old card labelled open time as “time left on session”', 'pc', 'pc'),
      stateRow('timed', 'جلسة محددة — العدّاد يعرض المتبقي للجلسة', 'Timed session — counter shows time left',
        'غرفة 3 — PlayStation 5: المتبقي يظهر على الشاشة مع وقت الانتهاء', 'Room 3 — PlayStation 5: time left sits on the screen next to the end time', 'ps', 'ps'),
      stateRow('over', 'وقت إضافي — العدّاد يعدّ للأمام ويبقى أحمر', 'Overtime — counter runs up in red',
        'Open Area 2 — PS5: «متأخر» بدل «المتبقي» بعد انتهاء الوقت المحدد', 'Open Area 2 — PS5: “Overtime” replaces “Time left” once the slot ends', 'over', 'over')
    ]));
  }

  return frame('Compare · ' + key + ' · ' + langTag() + ' · ' + THEME_NAME, {
    dir: 'V', w: kind === 'states' ? 1060 : 872, gap: 16, px: 28, py: 24, bg: K.canvas
  }, kids);
}

/* ------------------------------------------------------------------ rows --- */

function buildRow(kind, theme, lang) {
  setLang(lang);
  setTheme(theme);
  var out = [];
  if (kind === 'live') {
    ['1440', '1024', '390'].forEach(function (bp) { out.push(buildLiveOps(bp, {})); });
  } else if (kind === 'full') {
    out.push(buildLiveOps('390', { full: true }));
  } else if (kind === 'checkout') {
    ['1440', '1024', '390'].forEach(function (bp) { out.push(buildCheckout(bp)); });
  } else if (kind === 'states') {
    out.push(buildLiveOps('1440', { state: 'noshift' }));
    out.push(buildLiveOps('390', { state: 'noshift' }));
    out.push(buildLiveOps('1440', { state: 'quiet' }));
    out.push(buildLiveOps('390', { state: 'quiet' }));
  } else if (kind === 'sheets') {
    out.push(buildRequests1440());
    out.push(buildRequests390());
    out.push(buildShiftClose1440());
    out.push(buildHandover1440());
    out.push(buildManage1440());
  } else if (kind === 'compare') {
    ['pc', 'ps', 'states'].forEach(function (k) { out.push(buildCompare(k)); });
  }
  return out;
}

async function main() {
  var fontsOk = await loadCounterFonts();
  if (!fontsOk) await loadCounterFallback();

  var page = figma.currentPage;
  var made = [];
  var gap = 120;
  var rows = [
    { kind: 'live', theme: 'light', lang: 'ar' },
    { kind: 'full', theme: 'light', lang: 'ar' },
    { kind: 'live', theme: 'dark', lang: 'ar' },
    { kind: 'full', theme: 'dark', lang: 'ar' },
    { kind: 'live', theme: 'light', lang: 'en' },
    { kind: 'full', theme: 'light', lang: 'en' },
    { kind: 'live', theme: 'dark', lang: 'en' },
    { kind: 'full', theme: 'dark', lang: 'en' },
    { kind: 'checkout', theme: 'light', lang: 'ar' },
    { kind: 'checkout', theme: 'dark', lang: 'ar' },
    { kind: 'checkout', theme: 'light', lang: 'en' },
    { kind: 'checkout', theme: 'dark', lang: 'en' },
    { kind: 'states', theme: 'dark', lang: 'ar' },
    { kind: 'states', theme: 'dark', lang: 'en' },
    { kind: 'sheets', theme: 'dark', lang: 'ar' },
    { kind: 'sheets', theme: 'dark', lang: 'en' },
    { kind: 'compare', theme: 'dark', lang: 'ar' },
    { kind: 'compare', theme: 'light', lang: 'ar' },
    { kind: 'compare', theme: 'dark', lang: 'en' },
    { kind: 'compare', theme: 'light', lang: 'en' }
  ];

  var y = 0;
  for (var r = 0; r < rows.length; r++) {
    var nodes = buildRow(rows[r].kind, rows[r].theme, rows[r].lang);
    var x = 0, rowH = 0;
    for (var i = 0; i < nodes.length; i++) {
      page.appendChild(nodes[i]);
      nodes[i].x = x;
      nodes[i].y = y;
      made.push(nodes[i]);
      x += nodes[i].width + gap;
      if (nodes[i].height > rowH) rowH = nodes[i].height;
    }
    y += rowH + 160;
  }

  page.selection = made;
  figma.viewport.scrollAndZoomIntoView(made);

  figma.notify(
    'KAZMO · Counter v3: تم إنشاء ' + made.length + ' شاشة (Live Ops + Checkout عربي/إنجليزي، فاتح/غامق، 1440/1024/390، مقارنات قبل/بعد، حالات ولوحات) — ' +
    (fontsOk ? 'Tajawal + Orbitron' : 'خطوط بديلة (Inter) — ثبّت Tajawal وOrbitron لإعادة التشغيل'),
    { timeout: 8000 }
  );
  figma.closePlugin();
}

main().catch(function (err) {
  var msg = err && err.message ? err.message : String(err);
  figma.notify('KAZMO plugin error: ' + msg, { timeout: 12000, error: true });
  figma.closePlugin();
});
