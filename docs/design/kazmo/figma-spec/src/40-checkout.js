/* ==========================================================================
   KAZMO "Counter" v2 — CHECKOUT (التحصيل) · review round 2

   1440: sheet 548 at the inline-start edge over the live-ops backdrop + scrim.
         Cards are compact so bill + discount + payment ALL sit above the
         footer — the footer never covers the payment methods.
   1024: workspace page, co-top (timer chip + stepper), flow 612 + summary 340.
   390 : full-page frame (content height) with the footer in flow — nothing
         overlaps the payment methods. Compact context strip keeps the timer
         and the step indicator visible on a phone.
   Copy: the bill is an ESTIMATE until the server finalises it at collection
   (no "final" tag next to an "estimate" note any more).
   ========================================================================== */

function coBillData() {
  return [
    { title: L('غرفة 3 — PlayStation 5 · جلسة ساعتان', 'Room 3 — PlayStation 5 · 2-hour session'), sub: L('120.00 ج.م/ساعة · 10:00 م – 12:00 ص', 'EGP 120.00/hour · 10:00 PM – 12:00 AM'), amt: '240.00' },
    { title: L('إضافة: يد تحكم إضافية × 1', 'Add-on: extra controller × 1'), sub: L('أُضيفت 10:04 م', 'Added 10:04 PM'), amt: '45.00' },
    { title: L('طلب المقصف: شاي × 1 · مياه × 1', 'Canteen order: tea × 1 · water × 1'), sub: L('سُلّم 11:34 م', 'Delivered 11:34 PM'), amt: '45.00' }
  ];
}

function coSession() {
  return {
    room: L('غرفة 3 — PlayStation 5 · كريم السيد', 'Room 3 — PlayStation 5 · Karim El Sayed'),
    kicker: L('تحصيل نقدي · وردية أحمد محمود المفتوحة', 'Cash collection · Ahmed Mahmoud’s open shift'),
    ref: L('#BK-261216-0087 · 10:00 م – 12:00 ص', '#BK-261216-0087 · 10:00 PM – 12:00 AM'),
    name: L('كريم السيد', 'Karim El Sayed'),
    meta: L('01023456789 · 2 لاعب', '01023456789 · 2 players'),
    timerLabel: L('مدة الجلسة', 'Session length'),
    timerSub: L('انتهت 12:00 ص', 'Ends 12:00 AM'),
    timer: '02:00:00',
    timerShort: L('المتبقي للجلسة', 'Time left'),
    stepDone: L('إنهاء الجلسة', 'End session'),
    stepOn: L('2 التحصيل', '2 Collect'),
    stepDoneShort: L('1 إنهاء', '1 End'),
    stepOnShort: L('2 التحصيل', '2 Collect')
  };
}

function coInput(o) {
  o = o || {};
  var kids = [];
  if (o.prefix) kids.push(txt(o.prefix, { size: 11, w: 700, color: K.inkMuted, lh: 16 }));
  kids.push(spacer());
  kids.push(txt(o.value, { size: o.size || 14, w: o.placeholder ? 400 : 700, color: o.placeholder ? K.inkMuted : K.ink, lh: 20, align: 'LEFT' }));
  return frame('input', {
    dir: 'H', w: o.w, h: o.h || 38, px: 10, gap: 8, radius: 10, align: 'center',
    bg: K.surface, stroke: o.stroke || K.borderControl, strokeA: 1, dash: o.dash
  }, kids);
}

function coField(label, control, o) {
  o = o || {};
  var f = frame('field/' + label, { dir: 'V', w: o.w, gap: 4 }, [
    txt(label, { size: 11, w: 700, color: K.ink2, lh: 15 }),
    control
  ]);
  if (o.grow) f.layoutGrow = 1;
  return f;
}

function coUnits() {
  function unit(label, on) {
    return frame('unit/' + label, {
      dir: 'H', h: 32, px: 12, radius: 8, align: 'center', justify: 'center',
      bg: on ? K.surface : null, stroke: on ? K.accentBorder : null, strokeA: on ? K.accentBorderA : 1
    }, [
      txt(label, { size: 12.5, w: 700, color: on ? K.accentInk : K.ink2, lh: 18 })
    ]);
  }
  return frame('units', { dir: 'H', h: 38, px: 2, py: 2, gap: 2, radius: 10, align: 'center', bg: K.surface2, stroke: K.border }, [
    unit(L('ج.م', 'EGP'), true),
    unit('%', false)
  ]);
}

function coMethodOption(o) {
  var on = !!o.on;
  var radio = frame('radio', {
    dir: 'H', w: 18, h: 18, radius: 999, align: 'center', justify: 'center',
    stroke: on ? K.accent : K.borderControl, sw: 1.5, dash: !on
  }, on ? [dot(K.accent, 8)] : []);
  var f = frame('moption/' + o.title, {
    dir: 'H', gap: 8, px: 10, py: 7, radius: 12, align: 'center',
    bg: on ? K.accentSoft : K.surface2, bgA: on ? K.accentSoftA : 1,
    stroke: on ? K.accent : K.border, dash: !on, opacity: on ? 1 : 0.85
  }, [
    radio,
    G(frame('moption-text', { dir: 'V' }, [
      txt(o.title, { size: 13, w: 700, color: K.ink, lh: 18 }),
      txt(o.sub, { size: 10.5, w: 400, color: K.ink2, lh: 15, width: o.w ? o.w - 20 - 18 - 8 : null })
    ]))
  ]);
  f.layoutGrow = 1;
  return f;
}

/* --------------------------------------------------------------- cards --- */

function coCardHead(iconName, title, right) {
  return frame('card-head/' + title, { dir: 'H', gap: 8, align: 'center' }, [
    icon(iconName, K.ink2, 16),
    txt(title, { size: 14, w: 700, color: K.ink, lh: 20 }),
    spacer(),
    right || null
  ]);
}

function coBillLine(b, w) {
  return frame('billline', { dir: 'H', align: 'min', gap: 10, py: 4, w: w }, [
    frame('what', { dir: 'V', w: w - 58 }, [
      txt(b.title, { size: 12.5, w: 700, color: K.ink, lh: 17, width: w - 58 }),
      txt(b.sub, { size: 10.5, w: 400, color: K.ink2, lh: 15, width: w - 58 })
    ]),
    txt(b.amt, { size: 13, w: 700, color: K.ink, lh: 18 })
  ]);
}

function coRow(label, val, o) {
  o = o || {};
  return frame('totalrow', { dir: 'H', w: o.w, justify: 'between', align: 'center', pt: o.pt || 0, pb: o.pb || 0 }, [
    txt(label, { size: o.fs || 13, w: 400, color: o.labelColor || K.ink, lh: 18 }),
    val
  ]);
}

function billCard(w) {
  var cw = w - 24;
  var kids = [
    coCardHead('i-receipt', L('الحساب', 'Bill'),
      tag(L('تقديري · يُحسب عند التحصيل', 'Estimate · finalised at collection'), 'warn', { icon: 'i-clock' }))
  ];
  coBillData().forEach(function (b, i) {
    if (i > 0) kids.push(rule(K.border));
    kids.push(coBillLine(b, cw));
  });
  kids.push(frame('totalrow-wrap', { dir: 'V', w: cw }, [
    rule(K.border),
    coRow(L('الإجمالي', 'Total'), money('330.00', { size: 14, lh: 20 }), { w: cw, pt: 5 })
  ]));
  kids.push(coRow(L('المدفوع مقدماً', 'Paid in advance'), money('0.00', { size: 14, lh: 20, color: K.ink2, curColor: K.ink2 }), { w: cw, pt: 1, fs: 12.5, labelColor: K.ink2 }));
  kids.push(dueBox(L('المتبقي للدفع', 'Remaining to pay'), L('لا يوجد خصم مطبّق · لم يُحصَّل منه شيء', 'No discount applied · nothing collected yet'), money('330.00', { size: 22, lh: 28 }), { w: cw }));
  return card(L('الحساب', 'Bill'), kids, { w: w, py: 10 });
}

function discountCard(w) {
  var cw = w - 24;
  var amountW = Math.min(118, Math.round(cw * 0.34));
  var amountField = coField(L('مبلغ الخصم', 'Discount amount'), coInput({ prefix: L('ج.م', 'EGP'), value: '0.00', w: amountW }), { w: amountW });
  var unitField = coField(L('الوحدة', 'Unit'), coUnits());
  var reason = coField(L('سبب الخصم (مطلوب)', 'Reason (required)'), coInput({ value: L('اكتب السبب…', 'Type a reason…'), placeholder: true, w: cw - amountW - 8 - 86 - 8 }), { grow: true });
  return card(L('خصم يدوي', 'Manual discount'), [
    coCardHead('i-tag', L('خصم يدوي', 'Manual discount'), tag(L('حدّك 10% · 33.00 ج.م', 'Cap 10% · EGP 33.00'), 'warn', { icon: 'i-shield' })),
    frame('row', { dir: 'H', w: cw, gap: 8, align: 'end' }, [amountField, unitField, reason]),
    note(L('يُسجَّل الخصم باسمك في سجل التدقيق، وما يتجاوز 10% (33.00 ج.م) يحتاج موافقة مدير.', 'Discounts are logged under your name; anything above 10% (EGP 33.00) needs manager approval.'), { w: cw, warn: true, icon: 'i-alert' })
  ], { w: w, py: 10 });
}

function paymentCard(w) {
  var cw = w - 24;
  var optW = Math.floor((cw - 8) / 2);
  return card(L('طريقة التحصيل', 'Collection method'), [
    coCardHead('i-card', L('طريقة التحصيل', 'Collection method'), tag(L('وردية مفتوحة', 'Shift open'), 'ok', { icon: 'i-check' })),
    frame('method', { dir: 'H', w: cw, gap: 8 }, [
      coMethodOption({ on: true, w: optW, title: L('نقد كامل', 'Full cash'), sub: L('330.00 ج.م نقداً', 'EGP 330.00 in cash') }),
      coMethodOption({ on: false, w: optW, title: L('نقد جزئي', 'Partial cash'), sub: L('غير متاح — الخادم يقبل الكل فقط', 'Unavailable — server takes full only') })
    ]),
    vgap(6),
    note(L('نقد جزئي يتفعّل لما الخادم يقبل مبلغ أقل من المستحق؛ حاليًا بيقبل المبلغ الكامل فقط.', 'Partial cash unlocks once the server accepts less than the due amount; for now it only takes the full amount.'), { icon: 'i-lock', w: cw }),
    vgap(8),
    rule(K.border),
    frame('between', { dir: 'H', w: cw, pt: 6, justify: 'between', align: 'center' }, [
      txt(L('طريقة الدفع على الحجز', 'Payment method on booking'), { size: 12, w: 400, color: K.ink2, lh: 18 }),
      txt(L('نقدي', 'Cash'), { size: 13, w: 700, color: K.ink, lh: 18 })
    ]),
    frame('between', { dir: 'H', w: cw, pt: 4, justify: 'between', align: 'center', gap: 8 }, [
      txt(L('تُسجَّل على', 'Recorded on'), { size: 12, w: 400, color: K.ink2, lh: 18 }),
      txt(L('وردية أحمد محمود · مفتوحة 8:12 م', 'Ahmed Mahmoud’s shift · open since 8:12 PM'), { size: 13, w: 700, color: K.ink, lh: 18, width: cw - 104 })
    ])
  ], { w: w, py: 10 });
}

function coFlow(w) {
  return frame('co-flow', { dir: 'V', w: w, gap: 10 }, [
    billCard(w), discountCard(w), paymentCard(w)
  ]);
}

/* ------------------------------------------------------ sheet chrome ----- */

function sheetHead() {
  var s = coSession();
  return frame('sheet-head', { dir: 'H', w: 548, px: 16, pt: 10, pb: 8, gap: 10, align: 'min' }, [
    G(frame('title-wrap', { dir: 'V', gap: 1 }, [
      txt(s.kicker, { size: 11, w: 700, color: K.ink2, lh: 16 }),
      txt(s.room, { size: 17, w: 700, color: K.ink, lh: 24 }),
      txt(s.ref, { size: 10.5, w: 400, color: K.inkMuted, lh: 15 })
    ])),
    iconBtn('i-x', { outline: true, iconSize: 16 })
  ]);
}

function ctxRow() {
  var s = coSession();
  var who = frame('who', { dir: 'H', gap: 8, align: 'center' }, [
    avatar(L('كس', 'KS'), 32, false),
    frame('who-text', { dir: 'V' }, [
      txt(s.name, { size: 13, w: 700, color: K.ink, lh: 18 }),
      txt(s.meta, { size: 11.5, w: 400, color: K.inkMuted, lh: 16 })
    ])
  ]);
  var timer = frame('timer', { dir: 'H', gap: 6, align: 'baseline' }, [
    frame('col', { dir: 'V' }, [
      txt(s.timerLabel, { size: 10.5, w: 700, color: K.inkMuted, lh: 15 }),
      txt(s.timerSub, { size: 11.5, w: 400, color: K.ink2, lh: 18 })
    ]),
    txt(s.timer, { size: 19, w: 700, color: K.ink, lh: 25, ls: -2 })
  ]);
  return frame('ctx', { dir: 'H', w: 548, px: 16, py: 8, gap: 10, align: 'center', bg: K.surface2 }, [
    who, vrule(30), timer, spacer(), stepper(s.stepDone, s.stepOn)
  ]);
}

function tabNode(label, on) {
  return frame('tab/' + label, { dir: 'V', h: 40, px: 12, pt: 11, gap: 9, align: 'center' }, [
    txt(label, { size: 12.5, w: 700, color: on ? K.accentInk : K.ink2, lh: 18 }),
    S(frame('tab-line', { w: 10, h: 2, bg: on ? K.accent : K.surface }))
  ]);
}

function tabsRow() {
  return frame('tabs', { dir: 'H', w: 548, h: 40, px: 12, gap: 2, bg: K.surface }, [
    tabNode(L('الحساب', 'Bill'), true),
    tabNode(L('بيانات الحجز', 'Booking details'), false),
    tabNode(L('الإيصال والتحويل', 'Receipt & transfer'), false),
    tabNode(L('سجل العملية', 'Activity log'), false)
  ]);
}

function confirmBtn(lg, grow, w) {
  var b = btn(L('تأكيد تحصيل', 'Confirm collection'), { kind: 'primary', lg: lg, h: lg ? 44 : 40, icon: 'i-cash', amount: '330.00', after: L('ج.م', 'EGP'), w: w });
  if (grow) b.layoutGrow = 1;
  return b;
}

function sheetFoot(w, phone) {
  var inner = w - 32;
  var row1 = frame('foot-row', { dir: 'H', w: inner, gap: 10, align: 'center' }, [
    iconBtn('i-print', { outline: true, iconSize: 16, size: 40 }),
    confirmBtn(true, true)
  ]);
  var row2 = frame('foot-row', { dir: 'H', w: inner, gap: 10, align: 'center' }, [
    link(L('إلغاء الحجز', 'Cancel booking'), { color: K.danger }),
    spacer(),
    footMeta(L('المبلغ النهائي يحسبه الخادم · يُسجَّل باسمك وورديتك', 'Final amount is computed by the server · recorded under your name and shift'), 'i-shield', { width: phone ? inner - 122 : null })
  ]);
  return frame('sheet-foot', { dir: 'V', w: w, px: 16, pt: 8, pb: 10, gap: 4, bg: K.surface }, [
    rule(K.border), row1, row2
  ]);
}

/* ------------------------------------------------------- summary (1024) -- */

function sline(k, vNode) {
  return frame('sline', { dir: 'H', w: 310, justify: 'between', align: 'center' }, [
    txt(k, { size: 12, w: 400, color: K.ink2, lh: 18 }),
    vNode
  ]);
}

function summaryCard() {
  return frame('summary', {
    dir: 'V', w: 340, px: 14, py: 14, gap: 10, radius: 16, bg: K.surface, stroke: K.border
  }, [
    txt(L('المتبقي للتحصيل', 'Remaining to collect'), { size: 12, w: 400, color: K.ink2, lh: 20 }),
    money('330.00', { size: 30, lh: 38 }),
    sline(L('الإجمالي', 'Total'), money('330.00', { size: 13, lh: 18 })),
    sline(L('المدفوع مقدماً', 'Paid in advance'), money('0.00', { size: 13, lh: 18 })),
    sline(L('طريقة التحصيل', 'Collection method'), txt(L('نقد كامل', 'Full cash'), { size: 13, w: 700, color: K.ink, lh: 18 })),
    sline(L('تُسجَّل على', 'Recorded on'), txt(L('وردية أحمد محمود', 'Ahmed Mahmoud’s shift'), { size: 13, w: 700, color: K.ink, lh: 18 })),
    confirmBtn(true, false, 310),
    note(L('المبلغ النهائي يحسبه الخادم · يُسجَّل باسمك وورديتك.', 'Final amount is computed by the server · recorded under your name and shift.'), { icon: 'i-shield', w: 310 }),
    link(L('إلغاء الحجز', 'Cancel booking'), { color: K.danger })
  ]);
}

/* ---------------------------------------------------- timer chip + top --- */

function timerChip() {
  var s = coSession();
  return frame('timer-chip', {
    dir: 'H', h: 34, px: 10, gap: 6, radius: 999, align: 'center', bg: K.surface2, stroke: K.border
  }, [
    icon('i-clock', K.ink2, 14),
    txt(s.timerShort, { size: 11, w: 700, color: K.ink2, lh: 15 }),
    txt(s.timer, { size: 14, w: 700, color: K.ink, lh: 18, ls: -1 })
  ]);
}

function coTop(bp) {
  var s = coSession();
  var back = RTL ? 'i-chev-r' : 'i-chev';
  if (bp === '390') {
    return frame('co-top', { dir: 'H', w: 390, h: 55, px: 16, gap: 8, align: 'center', bg: K.surface }, [
      iconBtn(back, { outline: true, size: 36, iconSize: 16 }),
      G(frame('ttl', { dir: 'V' }, [
        txt(s.kicker, { size: 10, w: 400, color: K.ink2, lh: 14 }),
        txt(s.room, { size: 14.5, w: 700, color: K.ink, lh: 21 })
      ])),
      connPill({ h: 30, px: 10, fs: 11 })
    ]);
  }
  return frame('co-top', { dir: 'H', w: 1024, h: 63, px: 28, gap: 12, align: 'center', bg: K.surface }, [
    iconBtn(back, { outline: true, iconSize: 16 }),
    frame('ttl', { dir: 'V' }, [
      txt(s.kicker, { size: 11, w: 400, color: K.ink2, lh: 16 }),
      txt(s.room, { size: 18, w: 700, color: K.ink, lh: 26 })
    ]),
    spacer(),
    timerChip(),
    stepper(s.stepDone, s.stepOn),
    connPill({ h: 34 })
  ]);
}

/* 390 context strip: who · timer · step indicator (all visible on a phone) */
function ctxStrip390() {
  var s = coSession();
  return frame('ctx-strip', { dir: 'H', w: 390, px: 16, py: 8, gap: 10, align: 'center', bg: K.surface2 }, [
    G(frame('who', { dir: 'V' }, [
      txt(s.name, { size: 13, w: 700, color: K.ink, lh: 18 }),
      txt(L('2 لاعب · 01023456789', '2 players · 01023456789'), { size: 10.5, w: 400, color: K.inkMuted, lh: 15 })
    ])),
    frame('timer', { dir: 'V', align: RTL ? 'min' : 'max' }, [
      txt(s.timerShort, { size: 9.5, w: 700, color: K.inkMuted, lh: 13 }),
      txt(s.timer, { size: 17, w: 700, color: K.ink, lh: 22, ls: -1 })
    ]),
    vrule(28),
    stepper(s.stepDoneShort, s.stepOnShort, { compact: true })
  ]);
}

/* ------------------------------------------------------------- builders -- */

function buildCheckout1440() {
  var root = frame('Checkout · 1440 · ' + langTag() + ' · ' + THEME_NAME, { w: 1440, h: 900, bg: K.canvas, clip: true });
  var behind = buildLiveOps('1440', {});
  root.appendChild(behind);
  behind.x = 0; behind.y = 0;
  var scrim = frame('scrim', { w: 1440, h: 900, bg: K.scrim, bgA: K.scrimA });
  root.appendChild(scrim);
  scrim.x = 0; scrim.y = 0;

  var sheet = frame('co-sheet', { dir: 'V', w: 548, h: 900, bg: K.surface, clip: true }, [
    sheetHead(), rule(K.border),
    ctxRow(), rule(K.border),
    tabsRow(), rule(K.border),
    frame('co-body', { dir: 'V', w: 548, G, px: 16, pt: 10, pb: 12, clip: true }, [coFlow(515)]),
    sheetFoot(548, false),
    ABS(frame('sheet-border', { w: 1, h: 900, bg: K.border }), RTL ? 547 : 0, 0)
  ]);
  shadow(sheet, 0.22, 64, 24);
  root.appendChild(sheet);
  sheet.x = RTL ? 0 : 1440 - 548; sheet.y = 0;
  return root;
}

function buildCheckout1024() {
  var root = frame('Checkout · 1024 · ' + langTag() + ' · ' + THEME_NAME, { w: 1024, h: 768, bg: K.canvas, clip: true });
  var page = frame('co-page', { dir: 'V', w: 1024, h: 768, bg: K.canvas }, [
    coTop('1024'), rule(K.border),
    frame('co-wrap', { dir: 'V', w: 1024, G, px: 28, pt: 16, pb: 24, clip: true }, [
      frame('co-grid', { dir: 'H', w: 968, gap: 16, align: 'min' }, [coFlow(612), summaryCard()])
    ])
  ]);
  root.appendChild(page);
  page.x = 0; page.y = 0;
  return root;
}

function buildCheckout390() {
  /* full-page scroll: the footer sits in normal flow AFTER the payment
     methods, so it can never cover them. Height hugs the content (no fixed
     page height, no empty gap). */
  var root = frame('Checkout · 390 · ' + langTag() + ' · ' + THEME_NAME, { dir: 'V', w: 390, bg: K.canvas }, [
    frame('co-page', { dir: 'V', w: 390, bg: K.canvas }, [
      coTop('390'), rule(K.border),
      ctxStrip390(), rule(K.border),
      frame('co-wrap', { dir: 'V', w: 390, px: 16, pt: 10, pb: 12, gap: 10 }, [coFlow(358)]),
      sheetFoot(390, true)
    ])
  ]);
  return root;
}

function buildCheckout(bp) {
  if (bp === '1440') return buildCheckout1440();
  if (bp === '1024') return buildCheckout1024();
  return buildCheckout390();
}
