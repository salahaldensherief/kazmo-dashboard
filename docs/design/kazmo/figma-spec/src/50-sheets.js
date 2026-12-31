/* ==========================================================================
   KAZMO "Counter" v2 — SECONDARY SHEETS (over the live-ops backdrop at 1440)
   الطلبات (requests) · إغلاق الوردية (shift close) · ملخص تسليم الوردية
   (handover) · إدارة الجلسة (session manage).
   Sources: requests.html · shift-close.html · handover.html · manage.html.
   All copy goes through L(ar, en); layout follows RTL/LTR via setLang().
   ========================================================================== */

/* sheet shell: backdrop live-ops + scrim + inline-start docked panel */
function sheetOverBackdrop(name, sheetW, sheetH, sheet, opts) {
  opts = opts || {};
  var root = frame(name + ' · ' + langTag() + ' · ' + THEME_NAME, { w: 1440, h: 900, bg: K.canvas, clip: true });
  var behind = buildLiveOps('1440', { state: opts.backdropState || '' });
  root.appendChild(behind);
  behind.x = 0; behind.y = 0;
  var scrim = frame('scrim', { w: 1440, h: 900, bg: K.scrim, bgA: K.scrimA });
  root.appendChild(scrim);
  scrim.x = 0; scrim.y = 0;
  shadow(sheet, 0.22, 64, 24);
  root.appendChild(sheet);
  sheet.x = RTL ? 0 : 1440 - sheetW; sheet.y = 0;
  return root;
}

/* head used by the 460/480 sheets: kicker + h1 (+ id) + close */
function sheetTitleHead(w, kicker, title, id, iconName) {
  var t = [txt(kicker, { size: 11, w: 700, color: K.ink2, lh: 16 }), vgap(2), txt(title, { size: 18, w: 700, color: K.ink, lh: 26 })];
  if (id) t.push(txt(id, { size: 11, w: 400, color: K.inkMuted, lh: 16 }));
  return frame('sheet-head', { dir: 'H', w: w, px: 16, pt: 12, pb: 10, gap: 10, align: 'center' }, [
    G(frame('title-wrap', { dir: 'V' }, t)),
    iconBtn(iconName || 'i-x', { outline: true, iconSize: 16 })
  ]);
}

/* ==========================================================================
   REQUESTS — sheet 460 over the board (1440) / full page (390)
   ========================================================================== */

function reqFilters() {
  return [
    { label: L('الكل', 'All'), count: '5', on: true },
    { label: L('نداء عامل', 'Staff call'), count: '1', dot: 'warn' },
    { label: L('مقصف', 'Canteen'), count: '1', dot: 'warn' },
    { label: L('تمديد', 'Extension'), count: '1', dot: 'acc' },
    { label: L('تحويلات', 'Transfers'), count: '2', dot: 'run' }
  ];
}

function reqFilterPill(f, px) {
  var c = f.dot === 'warn' ? K.warning : f.dot === 'acc' ? K.accent : f.dot === 'run' ? K.success : null;
  return pill(f.label, { dot: c, count: f.count, on: !!f.on, px: px });
}

/* filters never clip: RTL fits on one row, EN wraps into 3 + 2 */
function reqFiltersBlock(w, px, py, innerW) {
  var list = reqFilters();
  if (RTL) {
    return frame('ib-filters', { dir: 'H', w: w, px: px, py: py, gap: 6, align: 'center' }, list.map(function (f) {
      return reqFilterPill(f, px);
    }));
  }
  return frame('ib-filters', { dir: 'V', w: w, px: px, py: py, gap: 6 }, [
    frame('ib-filters-r1', { dir: 'H', w: innerW, gap: 6, align: 'center' }, list.slice(0, 3).map(function (f) { return reqFilterPill(f, px); })),
    frame('ib-filters-r2', { dir: 'H', w: innerW, gap: 6, align: 'center' }, list.slice(3).map(function (f) { return reqFilterPill(f, px); }))
  ]);
}

function requestsPanels(w, phone) {
  var panelW = w;
  var bodyInner = panelW - 2 - 24;
  var reqW = bodyInner;
  var reqPadX = phone ? 12 : 12;
  var reqPadY = phone ? 12 : 10;
  var reqs = [];
  var reqList = serviceReqs();
  reqList.forEach(function (o, i) {
    if (i > 0) reqs.push(vgap(phone ? 8 : 8));
    reqs.push(reqCard({
      w: reqW, px: reqPadX, py: reqPadY, smBtns: false, tone: o.tone, icon: o.icon, type: o.type, time: o.time,
      room: o.room, meta: o.meta, note: o.note, actions: o.actions
    }));
  });
  var p1 = panel({
    w: panelW, title: L('طلبات الخدمة', 'Service requests'), icon: 'i-coffee', iconColor: K.warning,
    count: '3', countTone: 'warn', body: reqs,
    bodyPx: 12, bodyPt: phone ? 12 : 12, bodyPb: 12
  });

  var tr = transfersData();
  var t1 = transferRow({ w: bodyInner, amount: tr[0].amount, line1: tr[0].line1, line2: tr[0].line2, py: 10 });
  var t2 = transferRow({ w: bodyInner, amount: tr[1].amount, line1: tr[1].line1, line2: tr[1].line2, py: 10 });
  var p2 = panel({
    w: panelW, title: L('تحويلات بانتظار المراجعة', 'Transfers awaiting review'), icon: 'i-transfer', iconColor: K.accent,
    count: '2', countTone: 'acc', body: [t1, rule(K.border), t2],
    bodyPx: 12, bodyPt: 4, bodyPb: 10
  });

  var noteText = L(
    'يختفي الطلب من هنا بعد تنفيذه أو رفضه، ويبقى مسجّلًا في سجل الجلسة.',
    'A request leaves this list once fulfilled or declined, and stays recorded in the session log.'
  );
  return [
    p1, p2,
    frame('ib-note', { dir: 'H', w: w, px: 6, justify: 'center' }, [
      txt(noteText, { size: 11, w: 400, color: K.inkMuted, lh: 18, width: w - 12, align: 'CENTER' })
    ])
  ];
}

function buildRequests1440() {
  var W = 460;
  var head = frame('sheet-head', { dir: 'H', w: W, px: 16, pt: 12, pb: 10, gap: 10, align: 'center' }, [
    G(frame('title-wrap', { dir: 'V' }, [
      txt(L('مركز الخدمة · فرع المعادي', 'Service centre · Maadi branch'), { size: 11, w: 700, color: K.ink2, lh: 16 }),
      vgap(2),
      txt(L('الطلبات والتحويلات', 'Requests & transfers'), { size: 18, w: 700, color: K.ink, lh: 26 })
    ])),
    tag(L('5 بانتظار', '5 pending'), 'warn', { dot: true }),
    iconBtn('i-x', { outline: true, iconSize: 16 })
  ]);
  var filters = reqFiltersBlock(W, 12, 10, W - 24);
  var body = frame('ib-body', { dir: 'V', w: W, G, px: 12, pt: 12, pb: 12, gap: 10, clip: true }, requestsPanels(W - 24, false));
  var sheet = frame('ib-sheet', { dir: 'V', w: W, h: 900, bg: K.surface, clip: true }, [
    head, rule(K.border), filters, rule(K.border), body,
    ABS(frame('sheet-border', { w: 1, h: 900, bg: K.border }), RTL ? W - 1 : 0, 0)
  ]);
  return sheetOverBackdrop('Requests · 1440', W, 900, sheet, {});
}

function buildRequests390() {
  var W = 390;
  var top = frame('ib-top', { dir: 'H', w: W, h: 55, px: 16, gap: 8, align: 'center', bg: K.surface }, [
    iconBtn(RTL ? 'i-chev-r' : 'i-chev', { outline: true, size: 36, iconSize: 16 }),
    G(frame('ttl', { dir: 'V' }, [
      txt(L('فرع المعادي · وردية أحمد محمود', "Maadi branch · Ahmed Mahmoud's shift"), { size: 10, w: 400, color: K.ink2, lh: 14 }),
      txt(L('الطلبات', 'Requests'), { size: 18, w: 700, color: K.ink, lh: 26 })
    ])),
    connPill({ h: 30, px: 10, fs: 11 })
  ]);
  /* filter pills wrap into two rows — nothing clipped at 390 */
  var list = reqFilters();
  var filtersRow = frame('ib-filters', { dir: 'V', w: 358, gap: 6 }, [
    frame('ib-filters-r1', { dir: 'H', w: 358, gap: 6, align: 'center' }, list.slice(0, 3).map(function (f) { return reqFilterPill(f, 10); })),
    frame('ib-filters-r2', { dir: 'H', w: 358, gap: 6, align: 'center' }, list.slice(3).map(function (f) { return reqFilterPill(f, 10); }))
  ]);
  var body = frame('ib-body', { dir: 'V', w: 358, gap: 10 }, requestsPanels(358, true));
  var page = frame('ib-page', { dir: 'V', w: W, h: 844, bg: K.canvas, clip: true }, [
    top, rule(K.border),
    frame('ib-wrap', { dir: 'V', w: W, G, px: 16, pt: 12, gap: 10, clip: true }, [filtersRow, body])
  ]);
  var root = frame('Requests · 390 · ' + langTag() + ' · ' + THEME_NAME, { w: 390, h: 844, bg: K.canvas, clip: true });
  root.appendChild(page); page.x = 0; page.y = 0;
  var nav = loBottomNav();
  root.appendChild(nav); nav.x = 0; nav.y = 780;
  return root;
}

/* ==========================================================================
   SHIFT CLOSE — blind close sheet 480 (1440)
   ========================================================================== */

function buildShiftClose1440() {
  var W = 480;
  var head = sheetTitleHead(W, L('فرع المعادي · وردية أحمد محمود · بدأت 8:12 م', "Maadi branch · Ahmed Mahmoud's shift · started 8:12 PM"), L('إغلاق الوردية', 'Close shift'));
  var blind = frame('blind-card', {
    dir: 'H', w: 448, px: 14, py: 12, gap: 10, radius: 16, align: 'min',
    bg: K.surface2, stroke: K.borderControl, dash: true
  }, [
    frame('ico', { dir: 'H', w: 36, h: 36, radius: 999, align: 'center', justify: 'center', bg: K.accentSoft, bgA: K.accentSoftA }, [
      icon('i-lock', K.accent, 20)
    ]),
    G(frame('blind-text', { dir: 'V', gap: 2 }, [
      txt(L('إغلاق أعمى', 'Blind close'), { size: 13, w: 700, color: K.ink, lh: 20 }),
      txt(L(
        'لا يُعرض المتوقع في الصندوق قبل الإغلاق. عُدّ النقد في الدرج يدويًا واكتب ما وجدته فعلًا — يظهر المتوقع في ملخص التسليم بعد الإغلاق.',
        'The expected cash is hidden until the shift closes. Count the drawer by hand and enter what you actually found — the expected figure is revealed in the handover summary after closing.'
      ), { size: 11.5, w: 400, color: K.ink2, lh: 18, width: 448 - 28 - 36 - 10 })
    ]))
  ]);
  var bigInput = ring(frame('big-input', {
    dir: 'H', w: 448, h: 58, px: 14, gap: 8, radius: 12, align: 'center',
    bg: K.surface, stroke: K.accent
  }, [
    txt(L('ج.م', 'EGP'), { size: 13, w: 700, color: K.ink2, lh: 18 }),
    txt(L('اكتب ما في الدرج فعلًا', 'Enter what is actually in the drawer'), { size: 11, w: 400, color: K.inkMuted, lh: 16 }),
    spacer(),
    txt('608.00', { size: 24, w: 700, color: K.ink, lh: 32, ls: -1 })
  ]), K.accent, K.accentSoftA, 3);
  var field1 = frame('field/counted', { dir: 'V', w: 448, gap: 5 }, [
    txt(L('الكاش المعدود في الدرج', 'Cash counted in the drawer'), { size: 11, w: 700, color: K.ink2, lh: 16 }),
    bigInput
  ]);
  var notesArea = frame('notes-area', { dir: 'V', w: 448, h: 72, px: 12, py: 10, radius: 12, bg: K.surface, stroke: K.borderControl }, [
    txt(L('مثال: 7.00 ج.م فكة غير موجودة، أو فرق بسبب مشتريات…', 'e.g. 7.00 EGP of change missing, or a difference from purchases…'), { size: 13, w: 400, color: K.inkMuted, lh: 19, width: 422 })
  ]);
  var field2 = frame('field/notes', { dir: 'V', w: 448, gap: 5 }, [
    txt(L('ملاحظات على الوردية (اختياري)', 'Shift notes (optional)'), { size: 11, w: 700, color: K.ink2, lh: 16 }),
    notesArea
  ]);
  var kvRows = [
    [L('جلسات عليها مستحقات', 'Sessions with dues'), txt(L('2 جلسة', '2 sessions'), { size: 12.5, w: 700, color: K.ink, lh: 18 })],
    [L('غير محصّل على الجلسات', 'Uncollected on sessions'), money('615.00', { size: 12.5, lh: 18, color: K.warning, curColor: K.warning })],
    [L('مصروفات الوردية', 'Shift expenses'), money('0.00', { size: 12.5, lh: 18 })],
    [L('تحويلات بانتظار المراجعة', 'Transfers awaiting review'), txt(L('2 · خارج درج النقد', '2 · outside the cash drawer'), { size: 12.5, w: 700, color: K.ink, lh: 18 })]
  ];
  var cardKids = [cardHead('i-receipt', L('قبل ما تقفل', 'Before you close'))];
  kvRows.forEach(function (r, i) {
    if (i > 0) cardKids.push(rule(K.border));
    cardKids.push(kvRow(r[0], r[1], { w: 422 }));
  });
  cardKids.push(vgap(6));
  cardKids.push(note(L(
    'تُراجع التحويلات من مركز الخدمة ولا تدخل في درج النقد.',
    'Transfers are reviewed from the service centre and never enter the cash drawer.'
  ), { w: 422 }));
  var infoCard = card(L('قبل ما تقفل', 'Before you close'), cardKids, { w: 448 });

  var body = frame('close-body', { dir: 'V', w: W, G, px: 16, pt: 12, pb: 16, gap: 10, clip: true }, [
    blind, field1, field2, infoCard,
    vgap(0),
    note(L(
      'بعد الإغلاق لا يمكن تعديل الوردية. يُسجَّل الفرق بين المعدود والمتوقع باسمك في سجل التدقيق.',
      'Once closed, the shift can no longer be edited. The difference between counted and expected is recorded under your name in the audit log.'
    ), { icon: 'i-shield', w: 448 })
  ]);
  var foot = frame('sheet-foot', { dir: 'V', w: W, px: 16, pt: 10, pb: 12, gap: 8, bg: K.surface }, [
    rule(K.border),
    frame('foot-row', { dir: 'H', w: 448 }, [btn(L('إغلاق الوردية', 'Close shift'), { kind: 'primary', lg: true, icon: 'i-lock', w: 448 })]),
    frame('foot-row', { dir: 'H', w: 448, gap: 10, align: 'center' }, [
      footMeta(L('يُسجَّل الكاش المعدود 608.00 ج.م باسمك وورديتك', 'Counted cash EGP 608.00 will be recorded under your name and shift'), 'i-check'),
      spacer(),
      link(L('تراجع', 'Back'), { color: K.danger })
    ])
  ]);
  var sheet = frame('close-sheet', { dir: 'V', w: W, h: 900, bg: K.surface, clip: true }, [
    head, rule(K.border), body, foot,
    ABS(frame('sheet-border', { w: 1, h: 900, bg: K.border }), RTL ? W - 1 : 0, 0)
  ]);
  return sheetOverBackdrop('Shift Close · 1440', W, 900, sheet, {});
}

/* ==========================================================================
   HANDOVER — shift handover summary sheet 480 (1440)
   ========================================================================== */

function buildHandover1440() {
  var W = 480;
  var head = sheetTitleHead(W, L('فرع المعادي · الأربعاء 16 ديسمبر · أحمد محمود', 'Maadi branch · Wednesday 16 December · Ahmed Mahmoud'), L('ملخص تسليم الوردية', 'Shift handover summary'));

  var tagsRow = frame('row', { dir: 'H', w: 448, gap: 8, align: 'center' }, [
    tag(L('تم إغلاق الوردية 11:46 م', 'Shift closed 11:46 PM'), 'ok', { icon: 'i-check' }),
    tag(L('إغلاق أعمى · كُشف بعد الإغلاق', 'Blind close · revealed after closing'), 'muted', { icon: 'i-lock' })
  ]);

  var hero = frame('hero-diff', {
    dir: 'V', w: 448, px: 14, py: 14, gap: 4, radius: 16,
    bg: K.dangerSoft, bgA: K.dangerSoftA, stroke: K.danger
  }, [
    txt(L('ملخص الدرج', 'Drawer summary'), { size: 11, w: 700, color: K.ink2, lh: 16 }),
    frame('between', { dir: 'H', w: 420, justify: 'between', align: 'center' }, [
      txt(L('المتوقع في الدرج (من الخادم)', 'Expected in drawer (from server)'), { size: 12, w: 400, color: K.ink2, lh: 20 }),
      money('615.00', { size: 16, lh: 24 })
    ]),
    frame('between', { dir: 'H', w: 420, justify: 'between', align: 'center' }, [
      txt(L('الكاش المعدود في الدرج', 'Cash counted in drawer'), { size: 12, w: 400, color: K.ink2, lh: 20 }),
      money('608.00', { size: 16, lh: 24 })
    ]),
    vgap(4),
    rule(K.danger),
    frame('between', { dir: 'H', w: 420, pt: 8, justify: 'between', align: 'center' }, [
      frame('diff-label', { dir: 'H', gap: 4, align: 'center' }, [
        txt(L('الفرق ·', 'Difference ·'), { size: 12, w: 400, color: K.ink2, lh: 20 }),
        txt(L('عجز', 'Short'), { size: 12, w: 700, color: K.danger, lh: 20 })
      ]),
      money('7.00', { size: 34, lh: 42, color: K.danger, curColor: K.danger })
    ])
  ]);

  function hsumRowNode(left, right, first) {
    var row = hsumRow([left, right], { w: 422 });
    return first ? row : frame('hsum-wrap', { dir: 'V', w: 422 }, [rule(K.border), row]);
  }
  var cashCard = card(L('تحصيلات الوردية النقدية', 'Cash collections this shift'), [
    cardHead('i-cash', L('تحصيلات الوردية النقدية', 'Cash collections this shift'), tag(L('2 جلسة', '2 sessions'), 'ok', { icon: 'i-check' })),
    hsumRowNode(frame('col', { dir: 'V' }, [
      txt(L('غرفة 3 — PS5 · كريم السيد', 'Room 3 — PS5 · Karim El Sayed'), { size: 12.5, w: 700, color: K.ink, lh: 18 }),
      txt(L('11:44 م · نقد كامل', '11:44 PM · Full cash'), { size: 12, w: 400, color: K.inkMuted, lh: 20 })
    ]), money('330.00', { size: 14, lh: 20 }), true),
    hsumRowNode(frame('col', { dir: 'V' }, [
      txt(L('Open Area 2 — PS5 · هاني سمير', 'Open Area 2 — PS5 · Hany Samir'), { size: 12.5, w: 700, color: K.ink, lh: 18 }),
      txt(L('11:43 م · نقد كامل', '11:43 PM · Full cash'), { size: 12, w: 400, color: K.inkMuted, lh: 20 })
    ]), money('285.00', { size: 14, lh: 20 }), false),
    hsumRowNode(txt(L('الإجمالي المحصّل نقدًا', 'Total collected in cash'), { size: 12.5, w: 400, color: K.ink2, lh: 18 }), money('615.00', { size: 14, lh: 20 }), false),
    hsumRowNode(txt(L('مصروفات الوردية', 'Shift expenses'), { size: 12.5, w: 400, color: K.ink2, lh: 18 }), money('0.00', { size: 14, lh: 20 }), false)
  ], { w: 448 });

  var pendKids = [
    cardHead('i-transfer', L('معلّق وغير داخل في درج النقد', 'Pending — outside the cash drawer'), tag(L('5 عناصر', '5 items'), 'warn')),
    kvRow(L('طلبات خدمة معلّقة', 'Pending service requests'), txt('3', { size: 12.5, w: 700, color: K.ink, lh: 18 }), { w: 422 }),
    rule(K.border),
    kvRow(L('تحويلات بانتظار المراجعة', 'Transfers awaiting review'), frame('val', { dir: 'H', gap: 4, align: 'baseline' }, [
      txt('2 ·', { size: 12.5, w: 700, color: K.ink, lh: 18 }),
      money('360.00', { size: 12.5, lh: 18 })
    ]), { w: 422 }),
    vgap(6),
    note(L(
      'تُعالَج الطلبات والتحويلات المعلّقة من مركز الخدمة أو المدير — وليس من الدرج.',
      'Pending requests and transfers are handled from the service centre or by the manager — not from the drawer.'
    ), { w: 422 })
  ];
  var pendCard = card(L('معلّق وغير داخل في درج النقد', 'Pending — outside the cash drawer'), pendKids, { w: 448 });

  var body = frame('close-body', { dir: 'V', w: W, G, px: 16, pt: 12, pb: 16, gap: 10, clip: true }, [
    tagsRow, hero, cashCard, pendCard,
    note(L(
      'سُجّل فرق العجز باسمك في سجل التدقيق مع ملخص الوردية. أبلغ المدير المسؤول قبل تسليم الدرج — لا يُصحَّح العجز تلقائيًا.',
      'The shortage was recorded under your name in the audit log with the handover summary. Tell the duty manager before handing over the drawer — a shortage is never corrected on its own.'
    ), { icon: 'i-shield', w: 448 }),
    note(L(
      'الوردية مغلقة: لا يمكن التحصيل أو قبول الطلبات حتى تُفتح وردية جديدة.',
      'The shift is closed: you cannot collect payments or accept requests until a new shift is opened.'
    ), { icon: 'i-lock', w: 448 })
  ]);

  var foot = frame('sheet-foot', { dir: 'V', w: W, px: 16, pt: 10, pb: 12, gap: 8, bg: K.surface }, [
    rule(K.border),
    frame('foot-row', { dir: 'H', w: 448, gap: 10, align: 'center' }, [
      G(btn(L('طباعة ملخص التسليم', 'Print handover summary'), { kind: 'primary', lg: true, icon: 'i-print' })),
      btn(L('الوردية', 'Shift'), { lg: true, icon: 'i-pulse' })
    ]),
    frame('foot-row', { dir: 'H', w: 448, gap: 10, align: 'center' }, [
      footMeta(L('الملخص محفوظ في سجل الورديات باسم أحمد محمود', 'Summary saved to shift history under Ahmed Mahmoud'), 'i-check')
    ])
  ]);
  var sheet = frame('close-sheet', { dir: 'V', w: W, h: 900, bg: K.surface, clip: true }, [
    head, rule(K.border), body, foot,
    ABS(frame('sheet-border', { w: 1, h: 900, bg: K.border }), RTL ? W - 1 : 0, 0)
  ]);
  return sheetOverBackdrop('Handover · 1440', W, 900, sheet, { backdropState: 'noshift' });
}

/* ==========================================================================
   MANAGE — session management sheet 480 (1440)
   ========================================================================== */

function actRow(iconName, title, sub) {
  return frame('act-row/' + title, { dir: 'H', w: 422, gap: 10, py: 6, align: 'center' }, [
    frame('ico', { dir: 'H', w: 34, h: 34, radius: 12, align: 'center', justify: 'center', bg: K.surface2, stroke: K.border }, [
      icon(iconName, K.ink2, 16)
    ]),
    G(frame('act-text', { dir: 'V' }, [
      txt(title, { size: 13, w: 700, color: K.ink, lh: 18 }),
      txt(sub, { size: 11, w: 400, color: K.ink2, lh: 16 })
    ])),
    icon(RTL ? 'i-chev-r' : 'i-chev', K.inkMuted, 16)
  ]);
}

function buildManage1440() {
  var W = 480;
  var head = sheetTitleHead(W, L('إدارة الجلسة · غرفة 3 — PS5 · وردية أحمد محمود', "Manage session · Room 3 — PS5 · Ahmed Mahmoud's shift"), L('كريم السيد', 'Karim El Sayed'), L('#BK-261216-0087 · 10:00 م – 12:00 ص', '#BK-261216-0087 · 10:00 PM – 12:00 AM'));
  var ctx = frame('ctx', { dir: 'H', w: W, px: 16, py: 6, gap: 10, align: 'center', bg: K.surface2 }, [
    avatar(L('كس', 'KS'), 32, false),
    G(frame('who-text', { dir: 'V' }, [
      txt(L('كريم السيد', 'Karim El Sayed'), { size: 13, w: 700, color: K.ink, lh: 18 }),
      txt(L('01023456789 · 2 لاعب', '01023456789 · 2 players'), { size: 12, w: 400, color: K.inkMuted, lh: 20 })
    ])),
    tag(L('غير مدفوع', 'Unpaid'), 'warn', { icon: 'i-alert' }),
    vrule(32),
    frame('timer', { dir: 'H', gap: 6, align: 'baseline' }, [
      frame('col', { dir: 'V' }, [
        txt(L('متبقّي', 'Left'), { size: 11, w: 700, color: K.inkMuted, lh: 16 }),
        txt(L('ينتهي 12:00 ص', 'Ends 12:00 AM'), { size: 12, w: 400, color: K.ink2, lh: 20 })
      ]),
      timerVal('00:18:14', 'ok')
    ])
  ]);
  var tabs = frame('tabs', { dir: 'H', w: W, h: 40, px: 12, gap: 2, bg: K.surface }, [
    tabNode(L('الجلسة', 'Session'), true),
    tabNode(L('بيانات الحجز', 'Booking details'), false),
    tabNode(L('الإيصال والتحويل', 'Receipt & transfer'), false),
    tabNode(L('سجل العملية', 'Activity log'), false)
  ]);

  var meter = frame('meter', { dir: 'H', w: 422, h: 6, radius: 999, bg: K.surface2, stroke: K.border }, [
    frame('meter-fill', { w: 357, h: 4, radius: 999, bg: K.success })
  ]);
  var factsCard = card(L('الجلسة الحالية', 'Current session'), [
    cardHead('i-clock', L('الجلسة الحالية', 'Current session'), tag(L('وقت محدد', 'Timed'), 'muted')),
    kvRow(L('النوع', 'Type'), txt(L('جماعي · 2 لاعب', 'Group · 2 players'), { size: 12.5, w: 700, color: K.ink, lh: 18 }), { w: 422, py: 5 }),
    rule(K.border),
    kvRow(L('المدة', 'Duration'), frame('duration', { dir: 'V', gap: 1, align: RTL ? 'min' : 'max' }, [
      txt(L('10:00 م ← 12:00 ص', '10:00 PM → 12:00 AM'), { size: 12.5, w: 700, color: K.ink, lh: 18 }),
      txt(L('فات 1:42 من 2:00 · فاضل 18 دقيقة', '1:42 of 2:00 elapsed · 18 min left'), { size: 11, w: 400, color: K.inkMuted, lh: 15 })
    ]), { w: 422, py: 5 }),
    rule(K.border),
    kvRow(L('سعر الساعة', 'Hourly rate'), money('120.00', { size: 12.5, lh: 18 }), { w: 422, py: 5 }),
    vgap(4),
    meter
  ], { w: 448, py: 8 });

  var actionsCard = card(L('إجراءات الجلسة', 'Session actions'), [
    cardHead('i-grid2', L('إجراءات الجلسة', 'Session actions')),
    actRow('i-extend', L('تمديد الجلسة', 'Extend session'), L('+30 دقيقة · 60.00 ج.م — يتسجّل على الحساب', '+30 minutes · EGP 60.00 — added to the bill')),
    rule(K.border),
    actRow('i-coffee', L('إضافة طلب مقصف', 'Add canteen order'), L('شاي، مياه، سناكس… يُضاف على الحساب', 'Tea, water, snacks… added to the bill')),
    rule(K.border),
    actRow('i-transfer', L('تغيير الغرفة', 'Move to another room'), L('انقل الجلسة إلى غرفة أخرى متاحة', 'Move the session to another free room'))
  ], { w: 448, py: 8 });

  var extrasCard = card(L('الإضافات والطلبات', 'Extras & orders'), [
    cardHead('i-cup', L('الإضافات والطلبات', 'Extras & orders'), tag(L('2 عنصر', '2 items'), 'muted')),
    billLine(L('يد تحكم إضافية × 1', 'Extra controller × 1'), L('أُضيفت 10:04 م', 'Added 10:04 PM'), money('45.00', { size: 13, lh: 18 }), { w: 422, py: 4 }),
    rule(K.border),
    billLine(L('طلب المقصف: شاي × 1 · مياه × 1', 'Canteen order: tea × 1 · water × 1'), L('سُلّم 11:34 م', 'Delivered 11:34 PM'), money('45.00', { size: 13, lh: 18 }), { w: 422, py: 4 }),
    totalRow(L('إجمالي الإضافات', 'Extras total'), money('90.00', { size: 15, lh: 22 }), { w: 422 }),
    vgap(4),
    dueBox(L('المبلغ الحالي', 'Current amount'), L('تقديري حتى تُنهى الجلسة', 'Estimate until the session ends'), money('330.00', { size: 25, lh: 32 }), { w: 422, mt: 4, py: 6 })
  ], { w: 448, py: 8 });

  var body = frame('close-body', { dir: 'V', w: W, G, px: 16, pt: 10, pb: 6, gap: 8, clip: true }, [
    factsCard, actionsCard, extrasCard
  ]);

  var foot = frame('sheet-foot', { dir: 'V', w: W, px: 16, pt: 8, pb: 10, gap: 6, bg: K.surface }, [
    rule(K.border),
    frame('foot-row', { dir: 'H', w: 448, gap: 10, align: 'center' }, [
      G(btn(L('إنهاء الجلسة والفاتورة', 'End session & bill'), { kind: 'primary', lg: true, icon: 'i-receipt' })),
      btn(L('تحصيل', 'Collect'), { lg: true, icon: 'i-cash', opacity: 0.5 })
    ]),
    frame('reason-line', { dir: 'H', w: 448, gap: 5, align: 'center' }, [
      icon('i-lock', K.inkMuted, 12),
      txt(L('يتاح التحصيل بعد إنهاء الجلسة — الفاتورة لا تزال تقديرية (330.00 ج.م)', 'Collecting opens once the session ends — the bill is still an estimate (EGP 330.00)'), { size: 10.5, w: 400, color: K.inkMuted, lh: 15, width: 448 - 17 })
    ]),
    frame('foot-row', { dir: 'H', w: 448, gap: 10, align: 'center' }, [
      link(L('إلغاء الحجز', 'Cancel booking'), { color: K.danger }),
      spacer(),
      footMeta(L('الإلغاء وحده لا يعني استرداد العربون', 'Cancelling alone does not refund the deposit'))
    ])
  ]);
  var sheet = frame('close-sheet', { dir: 'V', w: W, h: 900, bg: K.surface, clip: true }, [
    head, rule(K.border), ctx, rule(K.border), tabs, rule(K.border), body, foot,
    ABS(frame('sheet-border', { w: 1, h: 900, bg: K.border }), RTL ? W - 1 : 0, 0)
  ]);
  return sheetOverBackdrop('Manage · 1440', W, 900, sheet, {});
}
