/* ==========================================================================
   KAZMO "Counter" v2 — LIVE OPERATIONS (الوردية) · review round 2

   v3 attention cards: device stage artwork (console + controller / PC tower +
   keyboard) with the live counter overlaid on the device screen. Open Time
   counts elapsed time, timed sessions count what is left, overtime counts up
   in red. Rows and tiles carry device glyphs + counter captions.
   390: pills wrap in two rows (no clipping), active service requests get a
   compact actionable block, primary action keeps its weight without scaling
   type or cards up. All copy goes through L(ar, en); layouts mirror for LTR.
   ========================================================================== */

function navGroups() {
  return [
    { label: null, items: [{ icon: 'i-grid', label: L('نظرة عامة', 'Overview') }] },
    { label: L('التشغيل', 'Operations'), items: [
      { icon: 'i-pulse', label: L('الوردية', 'Shift'), active: true, badge: '2', hot: true },
      { icon: 'i-door', label: L('الغرف', 'Rooms') },
      { icon: 'i-cup', label: L('المقصف والإضافات', 'Canteen & add-ons') },
      { icon: 'i-star', label: L('التقييمات', 'Reviews') }
    ] },
    { label: L('المال', 'Money'), items: [
      { icon: 'i-clock', label: L('الورديات', 'Shifts') },
      { icon: 'i-coins', label: L('المستحقات', 'Dues') },
      { icon: 'i-chart', label: L('التقارير الشهرية', 'Monthly reports') },
      { icon: 'i-tag', label: L('قواعد التسعير', 'Pricing rules') },
      { icon: 'i-shield', label: L('سجل التدقيق', 'Audit log') }
    ] },
    { label: L('الإدارة', 'Admin'), items: [
      { icon: 'i-users', label: L('الموظفون والصلاحيات', 'Staff & permissions') },
      { icon: 'i-megaphone', label: L('التسويق', 'Marketing') },
      { icon: 'i-trophy', label: L('البطولات', 'Tournaments') },
      { icon: 'i-building', label: L('ملف الصالة', 'Venue profile') }
    ] },
    { label: L('الدعم', 'Support'), items: [
      { icon: 'i-help', label: L('مركز المساعدة', 'Help centre') },
      { icon: 'i-headset', label: L('الدعم', 'Support') },
      { icon: 'i-user', label: L('ملفي الشخصي', 'My profile') }
    ] }
  ];
}

/* ------------------------------------------------------------- data ------ */

/* Space types follow the venue model (room_space_type): closed rooms
   (standard / VIP) and the Open Area — the open hall of stations (PC, PS5,
   billiards) with no door. Open Area stations get the exact same v3 card,
   device stage and state-bound counter as rooms; their card carries an
   «Open Area» badge next to the platform line. Attention is ordered most at
   risk first: overtime (bad) → timed ending soon (acc) → open time (ok). */

function attentionData() {
  return [
    {
      device: 'console', space: 'open_area',
      room: L('Open Area 2 — PS5', 'Open Area 2 — PS5'),
      plat: L('فردي · 1 يد تحكم', 'Solo · 1 controller'),
      state: L('في وقت إضافي', 'In overtime'), tone: 'bad', stateIcon: 'i-clock',
      label: L('متأخر', 'Overtime'), value: '00:04:32', sub: L('انتهى 11:38 م', 'Ended 11:38 PM'),
      initials: L('هس', 'HS'), muted: false, name: L('هاني سمير', 'Hany Samir'),
      phone: '01234567891 · ' + L('1 لاعب', '1 player'),
      dueLabel: L('المتبقي للدفع', 'Due now'), amount: '285.00'
    },
    {
      device: 'console', space: 'room',
      room: L('غرفة 3 — PlayStation 5', 'Room 3 — PlayStation 5'),
      plat: L('جماعي · 2 يد تحكم', 'Group · 2 controllers'),
      state: L('جلسة محددة', 'Timed session'), tone: 'acc', stateIcon: 'i-clock',
      label: L('المتبقي للجلسة', 'Time left'), value: '00:18:14', sub: L('ينتهي 12:00 ص', 'Ends 12:00 AM'),
      initials: L('كس', 'KS'), muted: false, name: L('كريم السيد', 'Karim El Sayed'),
      phone: '01023456789 · ' + L('2 لاعب', '2 players'),
      dueLabel: L('المتبقي للدفع', 'Due now'), amount: '330.00'
    },
    {
      device: 'pc', space: 'open_area',
      room: L('Open Area 1 — PC', 'Open Area 1 — PC'),
      plat: L('فردي · جهاز مكتبي', 'Solo · Desktop rig'),
      state: L('وقت مفتوح', 'Open time'), tone: 'ok', stateIcon: 'i-pulse',
      label: L('الوقت المنقضي', 'Elapsed'), value: '00:42:05', sub: L('بدأت 11:00 م', 'Started 11:00 PM'),
      initials: L('يع', 'YO'), muted: true, name: L('يوسف عمرو', 'Youssef Amr'),
      phone: '01123456780 · ' + L('1 لاعب', '1 player'),
      dueLabel: L('المتبقي للدفع', 'Due now'), amount: '200.00'
    }
  ];
}

function runningData() {
  return [
    {
      device: 'console', room: L('غرفة 1 — PlayStation 5', 'Room 1 — PlayStation 5'), plat: L('فردي · 2 لاعب', 'Solo · 2 players'),
      tag: L('مدفوع', 'Paid'), tone: 'ok', tagIcon: 'i-check', initials: L('مس', 'MS'), muted: true, name: L('مصطفى سالم', 'Mostafa Salem'),
      timer: '00:42:05', timerTone: 'ok', timerLabel: L('متبقّي', 'left'), due: '0.00', dueNote: L('لا يوجد مستحق', 'Nothing due'), action: L('إدارة', 'Manage')
    },
    {
      device: 'pc', room: L('غرفة 5 — PC', 'Room 5 — PC'), plat: L('وقت مفتوح · 4 لاعبين', 'Open time · 4 players'),
      tag: L('وقت مفتوح', 'Open time'), tone: 'acc', tagIcon: 'i-pulse', initials: L('مع', 'MA'), muted: true, name: L('محمد عبد الرحمن', 'Mohamed Abdelrahman'),
      timer: '01:22:10', timerTone: 'ok', timerLabel: L('منقضي', 'elapsed'), due: '200.00', dueNote: L('عربون مدفوع', 'Deposit paid'), action: L('إدارة', 'Manage')
    },
    {
      device: 'console', space: 'open_area', room: L('Open Area 3 — PS5', 'Open Area 3 — PS5'), plat: L('فردي · 1 يد تحكم', 'Solo · 1 controller'),
      tag: L('مدفوع', 'Paid'), tone: 'ok', tagIcon: 'i-check', initials: L('أف', 'AF'), muted: true, name: L('أحمد فؤاد', 'Ahmed Fouad'),
      timer: '00:51:20', timerTone: 'ok', timerLabel: L('متبقّي', 'left'), due: '0.00', dueNote: L('لا يوجد مستحق', 'Nothing due'), action: L('إدارة', 'Manage')
    },
    {
      device: 'billiard', space: 'open_area', room: L('Open Area 5 — بلياردو', 'Open Area 5 — Billiards'), plat: L('طاولة · 4 لاعبين', 'Table · 4 players'),
      tag: L('مدفوع', 'Paid'), tone: 'ok', tagIcon: 'i-check', initials: L('نم', 'NM'), muted: true, name: L('نورهان مصطفى', 'Nourhan Mostafa'),
      timer: '00:27:48', timerTone: 'ok', timerLabel: L('متبقّي', 'left'), due: '0.00', dueNote: L('لا يوجد مستحق', 'Nothing due'), action: L('إدارة', 'Manage')
    }
  ];
}

function upcomingData() {
  return [
    {
      device: 'console', room: L('غرفة 4 — PlayStation 5', 'Room 4 — PlayStation 5'), plat: L('جماعي · 90 دقيقة', 'Group · 90 min'),
      tag: L('بعد 13 دقيقة', 'in 13 min'), tone: 'muted', tagIcon: 'i-clock', initials: L('در', 'DR'), muted: false, name: L('دينا رمزي', 'Dina Ramzy'),
      timer: L('12:15 ص', '12:15 AM'), timerTone: 'muted', timerLabel: L('يبدأ', 'starts'), due: '120.00', dueNote: L('عربون مدفوع', 'Deposit paid'), action: L('بدء الجلسة', 'Start session')
    },
    {
      device: 'billiard', space: 'open_area', room: L('Open Area 6 — بلياردو', 'Open Area 6 — Billiards'), plat: L('طاولة · 60 دقيقة', 'Table · 60 min'),
      tag: L('بعد 23 دقيقة', 'in 23 min'), tone: 'muted', tagIcon: 'i-clock', initials: L('عخ', 'AK'), muted: false, name: L('عمرو خالد', 'Amr Khaled'),
      timer: L('12:05 ص', '12:05 AM'), timerTone: 'muted', timerLabel: L('يبدأ', 'starts'), due: '60.00', dueNote: L('عربون مدفوع', 'Deposit paid'), action: L('بدء الجلسة', 'Start session')
    }
  ];
}

function freeData() {
  return [
    { device: 'pc', room: L('غرفة 6 — PC', 'Room 6 — PC'), small: L('فردي · 2 لاعب', 'Solo · 2 players') },
    { device: 'console', room: 'VIP — PlayStation 5', small: L('جماعي · 4 لاعبين', 'Group · 4 players') },
    { device: 'console', space: 'open_area', room: L('Open Area 7 — PS5', 'Open Area 7 — PS5'), small: L('فردي · 2 لاعب', 'Solo · 2 players') },
    { device: 'pc', space: 'open_area', room: L('Open Area 8 — PC', 'Open Area 8 — PC'), small: L('فردي · 2 لاعب', 'Solo · 2 players') }
  ];
}

function freeQuietData() {
  return [
    { device: 'console', room: L('غرفة 1 — PlayStation 5', 'Room 1 — PlayStation 5'), small: L('فردي · 2 لاعب', 'Solo · 2 players') },
    { device: 'pc', room: L('غرفة 2 — PC', 'Room 2 — PC'), small: L('فردي · 2 لاعب', 'Solo · 2 players') },
    { device: 'console', room: L('غرفة 3 — PlayStation 5', 'Room 3 — PlayStation 5'), small: L('جماعي · 4 لاعبين', 'Group · 4 players') },
    { device: 'console', room: L('غرفة 4 — PlayStation 5', 'Room 4 — PlayStation 5'), small: L('جماعي · 4 لاعبين', 'Group · 4 players') },
    { device: 'pc', room: L('غرفة 5 — PC', 'Room 5 — PC'), small: L('فردي · 2 لاعب', 'Solo · 2 players') },
    { device: 'pc', room: L('غرفة 6 — PC', 'Room 6 — PC'), small: L('فردي · 2 لاعب', 'Solo · 2 players') },
    { device: 'console', room: 'VIP — PlayStation 5', small: L('وقت مفتوح · 4 لاعبين', 'Open time · 4 players') },
    { device: 'pc', space: 'open_area', room: L('Open Area 1 — PC', 'Open Area 1 — PC'), small: L('فردي · 2 لاعب', 'Solo · 2 players') },
    { device: 'console', space: 'open_area', room: L('Open Area 2 — PS5', 'Open Area 2 — PS5'), small: L('فردي · 2 لاعب', 'Solo · 2 players') }
  ];
}

function serviceReqs() {
  return [
    { tone: 'warn', icon: 'i-bell', type: L('نداء عامل', 'Staff call'), time: L('11:39 م', '11:39 PM'), room: L('غرفة 3 — PlayStation 5', 'Room 3 — PlayStation 5'), meta: L('كريم السيد · 01023456789', 'Karim El Sayed · 01023456789'), note: L('طلب مناديل ورقية', 'Asked for tissues'), short: L('مناديل ورقية', 'Tissues'), actions: [{ label: L('تم التنفيذ', 'Done'), kind: 'soft', icon: 'i-check' }] },
    { tone: 'acc', icon: 'i-extend', type: L('تمديد جلسة', 'Session extension'), time: L('11:36 م', '11:36 PM'), room: L('غرفة 1 — PlayStation 5', 'Room 1 — PlayStation 5'), meta: L('مصطفى سالم · 01114567890', 'Mostafa Salem · 01114567890'), note: L('طلب تمديد الجلسة +30 دقيقة — 75.00 ج.م', 'Asked to extend +30 min — EGP 75.00'), short: L('+30 دقيقة — 75.00 ج.م', '+30 min — EGP 75.00'), actions: [{ label: L('قبول', 'Accept'), kind: 'soft', icon: 'i-check' }, { label: L('رفض', 'Decline'), kind: 'ghost' }] },
    { tone: 'warn', icon: 'i-coffee', type: L('طلب مقصف', 'Canteen order'), time: L('11:34 م', '11:34 PM'), room: L('Open Area 5 — بلياردو', 'Open Area 5 — Billiards'), meta: L('نورهان مصطفى · 01276543210', 'Nourhan Mostafa · 01276543210'), note: L('شاي 1× · مياه 1× — 45.00 ج.م', 'Tea ×1 · Water ×1 — EGP 45.00'), short: L('شاي ×1 · مياه ×1 — 45.00 ج.م', 'Tea ×1 · Water ×1 — EGP 45.00'), actions: [{ label: L('تم التجهيز', 'Ready'), kind: 'soft', icon: 'i-check' }] }
  ];
}

function transfersData() {
  return [
    { amount: '240.00', line1: L('غرفة 4 · دينا رمزي', 'Room 4 · Dina Ramzy'), line2: L('إنستاباي · منذ 4 دقائق', 'InstaPay · 4 min ago') },
    { amount: '120.00', line1: L('Open Area 6 · عمرو خالد', 'Open Area 6 · Amr Khaled'), line2: L('محفظة إلكترونية · منذ 9 دقائق', 'E-wallet · 9 min ago') }
  ];
}

/* per-breakpoint dimensions (px), straight from the CSS media queries */
function loDim(bp) {
  if (bp === '1440') return { mainW: 1180, gutter: 40, sideW: 260, railW: 328, boardCol: 852, board: 812, stationW: 400, stageH: 92, tileW: 263, cols: [300, 150, 104, 90, 90], vp: VP['1440'] };
  if (bp === '1024') return { mainW: 944, gutter: 28, sideW: 80, railW: 0, boardCol: 944, board: 888, stationW: 438, stageH: 92, tileW: 288, cols: [300, 196, 110, 94, 102], vp: VP['1024'] };
  return { mainW: 390, gutter: 16, sideW: 0, railW: 0, boardCol: 358, board: 358, stationW: 358, stageH: 88, tileW: 358, cols: null, vp: VP['390'] };
}

function brandDot(size, fs) {
  return frame('brand-dot', {
    dir: 'H', w: size, h: size, radius: 999, align: 'center', justify: 'center',
    bg: K.accentSoft, bgA: K.accentSoftA, stroke: K.accentBorder, strokeA: K.accentBorderA
  }, [
    txt('K', { font: 'wordmark', size: fs, w: 700, color: K.accentInk, lh: Math.round(fs * 1.2) })
  ]);
}

/* ------------------------------------------------------------- sidebar --- */

function loSidebar(h) {
  var W = 260, IN = 259;
  var brand = frame('brand', { dir: 'H', w: W, px: 20, pt: 14, pb: 10, gap: 10, align: 'center' }, [
    brandDot(30, 12),
    frame('brand-text', { dir: 'V', gap: 4 }, [
      txt('KAZMO', { font: 'wordmark', size: 19, w: 700, color: K.ink, lh: 19, lsPx: 1.1 }),
      txt(L('لوحة تشغيل الصالة', 'Venue operations console'), { size: 11, w: 500, color: K.inkMuted, lh: 16 })
    ])
  ]);
  var branch = frame('branch-wrap', { dir: 'V', w: IN, px: 12, pb: 8 }, [
    frame('branch', { dir: 'H', w: IN - 24, h: 48, px: 10, gap: 10, radius: 12, align: 'center', bg: K.surface2, stroke: K.border }, [
      icon('i-pin', K.ink2, 20),
      G(frame('branch-text', { dir: 'V' }, [
        txt(L('فرع المعادي', 'Maadi branch'), { size: 13, w: 700, color: K.ink, lh: 18 }),
        txt(L('مفتوح · 10 غرف', 'Open · 10 stations'), { size: 11, w: 400, color: K.ink2, lh: 16 })
      ])),
      icon(RTL ? 'i-chev' : 'i-chev-r', K.inkMuted, 16)
    ])
  ]);

  var navKids = [];
  navGroups().forEach(function (g) {
    if (g.label) {
      navKids.push(frame('nav-label', { dir: 'H', w: IN - 24, px: 8, pt: 7, pb: 3 }, [
        txt(g.label, { size: 10, w: 700, color: K.inkMuted, lh: 15 })
      ]));
    }
    g.items.forEach(function (it) {
      var kids = [
        icon(it.icon, it.active ? K.accentInk : K.inkMuted, 20),
        G(txt(it.label, { size: 13, w: 700, color: it.active ? K.accentInk : K.ink2, lh: 18 })),
        it.badge ? frame('badge', {
          dir: 'H', h: 20, px: 6, radius: 999, align: 'center', justify: 'center',
          bg: it.active ? K.accent : (it.hot ? K.warningSoft : K.surface2), bgA: it.hot && !it.active ? K.warningSoftA : 1
        }, [
          txt(it.badge, { size: 11, w: 700, color: it.active ? K.onAccent : (it.hot ? K.warning : K.ink2), lh: 14 })
        ]) : null
      ];
      if (it.active) kids.push(ABS(frame('active-bar', { w: 3, h: 20, radius: 3, bg: K.accent }), RTL ? (IN - 24 - 3 + 12) : 0, 7));
      navKids.push(frame('nav-item/' + it.label, {
        dir: 'H', w: IN - 24, h: 34, px: 10, gap: 10, radius: 12, align: 'center',
        bg: it.active ? K.accentSoft : null, bgA: K.accentSoftA
      }, kids));
      navKids.push(vgap(1));
    });
  });
  var nav = frame('nav', { dir: 'V', w: IN, px: 12, pt: 4, pb: 12, G, clip: true }, navKids);

  var foot = frame('side-foot', { dir: 'V', w: IN, pt: 8, pb: 8, px: 12 }, [
    frame('user', { dir: 'H', w: IN - 24, h: 52, px: 8, gap: 10, radius: 12, align: 'center' }, [
      avatar(L('أم', 'AM'), 40, false),
      G(frame('user-text', { dir: 'V' }, [
        txt(L('أحمد محمود', 'Ahmed Mahmoud'), { size: 13, w: 700, color: K.ink, lh: 18 }),
        txt(L('كاشير · وردية مسائية', 'Cashier · Evening shift'), { size: 11, w: 400, color: K.ink2, lh: 16 })
      ])),
      iconBtn('i-logout', { iconSize: 16 })
    ])
  ]);

  return frame('side', { dir: 'V', w: W, h: h, bg: K.surface, clip: true }, [
    brand, branch, nav, rule(K.border), foot,
    ABS(frame('side-border', { w: 1, h: h, bg: K.border }), RTL ? 0 : W - 1, 0)
  ]);
}

/* ---------------------------------------------------- icon rail (1024) --- */

function loIconRail(h) {
  var W = 80, IN = 79;
  var brand = frame('brand', { dir: 'V', w: IN, pt: 16, pb: 12, align: 'center' }, [brandDot(38, 13)]);
  var branch = frame('branch-wrap', { dir: 'V', w: IN, pb: 8, align: 'center' }, [
    frame('branch', { dir: 'H', w: 48, h: 48, radius: 12, align: 'center', justify: 'center', bg: K.surface2, stroke: K.border }, [
      icon('i-pin', K.ink2, 20)
    ])
  ]);
  var navKids = [];
  navGroups().forEach(function (g) {
    g.items.forEach(function (it) {
      var kids = [icon(it.icon, it.active ? K.accentInk : K.inkMuted, 20)];
      if (it.badge) {
        var b = frame('badge', {
          dir: 'H', w: 17, h: 16, radius: 999, align: 'center', justify: 'center',
          bg: it.active ? K.accent : (it.hot ? K.warning : K.surface2), stroke: K.surface, sw: 2
        }, [
          txt(it.badge, { size: 10, w: 700, color: it.active ? K.onAccent : K.warning, lh: 12 })
        ]);
        kids.push(ABS(b, RTL ? 55 - 4 - 17 : 4, 4));
      }
      if (it.active) kids.push(ABS(frame('active-bar', { w: 3, h: 24, radius: 3, bg: K.accent }), RTL ? 64 : 0, 7));
      navKids.push(frame('nav-item/' + it.label, {
        dir: 'H', w: 55, h: 38, radius: 12, align: 'center', justify: 'center',
        bg: it.active ? K.accentSoft : null, bgA: K.accentSoftA
      }, kids));
      navKids.push(vgap(1));
    });
  });
  var nav = frame('nav', { dir: 'V', w: IN, px: 12, pb: 12, G, align: 'center', clip: true }, navKids);
  var foot = frame('side-foot', {
    dir: 'H', w: IN, h: 65, pt: 10, pb: 10, align: 'center', justify: 'center', clip: true
  }, [
    avatar(L('أم', 'AM'), 40, false),
    iconBtn('i-logout', { iconSize: 16 })
  ]);
  return frame('side', { dir: 'V', w: W, h: h, bg: K.surface, clip: true }, [
    brand, branch, nav, rule(K.border), foot,
    ABS(frame('side-border', { w: 1, h: h, bg: K.border }), RTL ? 0 : W - 1, 0)
  ]);
}

/* -------------------------------------------------------------- topbar --- */

function loTopbar(bp) {
  var d = loDim(bp);
  var h = bp === '390' ? 55 : 63;
  var kids;
  if (bp === '390') {
    kids = [
      txt(L('الوردية', 'Shift'), { size: 18, w: 700, color: K.ink, lh: 26, ls: -1 }),
      spacer(),
      connPill({ h: 30, px: 10, fs: 11 }),
      iconBtn('i-bell', { outline: true, dot: true, iconSize: 16 })
    ];
  } else {
    kids = [
      frame('headline', { dir: 'H', gap: 10, align: 'baseline' }, [
        txt(L('الوردية', 'Shift'), { size: 20, w: 700, color: K.ink, lh: 30, ls: -1 }),
        txt(L('الأربعاء 16 ديسمبر · فرع المعادي', 'Wed, 16 December · Maadi branch'), { size: 12, w: 400, color: K.ink2, lh: 18 })
      ]),
      spacer(),
      connPill({ h: 34 }),
      frame('clock', { dir: 'H', px: 4 }, [txt(L('11:42 م', '11:42 PM'), { size: 14, w: 700, color: K.ink, lh: 20 })]),
      vrule(24),
      bp === '1440' ? searchBar(220) : null,
      iconBtn('i-bell', { outline: true, dot: true, iconSize: 16 })
    ];
  }
  return frame('topbar', {
    dir: 'H', w: d.mainW, h: h, px: d.gutter, gap: bp === '1024' ? 10 : 16, align: 'center', bg: K.surface
  }, kids);
}

/* ---------------------------------------------------------- shift strip --- */

function shiftMetric(k, v, sepH) {
  return frame('metric', { dir: 'H', align: 'center', gap: 0 }, [
    vrule(sepH || 44, K.border),
    frame('metric-body', { dir: 'V', pl: 14, pr: 14, gap: 2 }, [k, v])
  ]);
}

function loShiftbar(bp, state) {
  var d = loDim(bp);
  var quiet = state === 'quiet';
  var unpaid = quiet ? '0.00' : '615.00';
  var w = d.mainW - d.gutter * 2;

  if (bp === '390') {
    var inner = w - 2 - 32;
    var stateRow = frame('shift-state', { dir: 'H', w: inner, gap: 10, align: 'center' }, [
      pulseDot(),
      frame('shift-text', { dir: 'V' }, [
        txt(L('وردية مفتوحة', 'Shift open'), { size: 13, w: 700, color: K.ink, lh: 18 }),
        txt(L('أحمد محمود · بدأت 8:12 م', 'Ahmed Mahmoud · Started 8:12 PM'), { size: 11.5, w: 400, color: K.ink2, lh: 16 })
      ])
    ]);
    var m1 = frame('metric', { dir: 'V', w: inner }, [
      rule(K.border),
      frame('metric-row', { dir: 'H', w: inner, pt: 8, justify: 'between', align: 'center' }, [
        txt(L('غير محصّل على الجلسات', 'Uncollected on sessions'), { size: 11, w: 700, color: K.inkMuted, lh: 16 }),
        money(unpaid, { size: 16, lh: 23, color: quiet ? K.ink : K.warning, curColor: quiet ? K.ink2 : K.warning })
      ])
    ]);
    var m2 = frame('metric', { dir: 'V', w: inner }, [
      rule(K.border),
      frame('metric-row', { dir: 'H', w: inner, pt: 8, justify: 'between', align: 'center' }, [
        frame('k', { dir: 'H', gap: 4, align: 'center' }, [
          icon('i-lock', K.inkMuted, 13),
          txt(L('الصندوق المتوقع', 'Expected drawer'), { size: 11, w: 700, color: K.inkMuted, lh: 16 })
        ]),
        mask(),
        txt(L('إغلاق أعمى · يُكشف بعد الإغلاق', 'Blind close · revealed after closing'), { size: 10.5, w: 400, color: K.inkMuted, lh: 14 })
      ])
    ]);
    var actions = frame('shift-actions', { dir: 'H', w: inner, gap: 8, align: 'center' }, [
      G(btn(L('تسجيل مصروف', 'Log expense'), { icon: 'i-receipt', h: 44 })),
      G(btn(L('إغلاق الوردية', 'Close shift'), { icon: 'i-lock', h: 44 }))
    ]);
    return frame('shiftbar', {
      dir: 'V', w: w, h: 204, px: 16, py: 14, gap: 10, radius: 16, bg: K.surface, stroke: K.border
    }, [stateRow, m1, m2, actions]);
  }

  var stateEl = frame('shift-state', { dir: 'H', gap: 10, align: 'center', pr: 14 }, [
    pulseDot(),
    frame('shift-text', { dir: 'V' }, [
      txt(L('وردية مفتوحة', 'Shift open'), { size: 13, w: 700, color: K.ink, lh: 18 }),
      txt(L('أحمد محمود · بدأت 8:12 م', 'Ahmed Mahmoud · Started 8:12 PM'), { size: 11.5, w: 400, color: K.ink2, lh: 16 })
    ])
  ]);
  var m1 = shiftMetric(
    txt(L('غير محصّل على الجلسات', 'Uncollected on sessions'), { size: 11, w: 700, color: K.inkMuted, lh: 16 }),
    money(unpaid, { size: 17, lh: 24, color: quiet ? K.ink : K.warning, curColor: quiet ? K.ink2 : K.warning }),
    44
  );
  var m2 = shiftMetric(
    frame('k', { dir: 'H', gap: 4, align: 'center' }, [
      icon('i-lock', K.inkMuted, 13),
      txt(L('الصندوق المتوقع', 'Expected drawer'), { size: 11, w: 700, color: K.inkMuted, lh: 16 })
    ]),
    frame('metric-blind', { dir: 'V', gap: 2 }, [
      mask(),
      txt(L('إغلاق أعمى · يُكشف بعد الإغلاق', 'Blind close · revealed after closing'), { size: 10.5, w: 400, color: K.inkMuted, lh: 14 })
    ]),
    56
  );
  var m3 = shiftMetric(
    txt(L('مصروفات الوردية', 'Shift expenses'), { size: 11, w: 700, color: K.inkMuted, lh: 16 }),
    money('0.00', { size: 17, lh: 24 }),
    44
  );
  var actions2 = frame('shift-actions', { dir: 'H', gap: 8, align: 'center' }, [
    btn(L('تسجيل مصروف', 'Log expense'), { icon: 'i-receipt' }),
    btn(L('إغلاق الوردية', 'Close shift'), { icon: 'i-lock' })
  ]);
  return frame('shiftbar', {
    dir: 'H', w: w, h: 86, px: 16, py: 14, radius: 16, bg: K.surface, stroke: K.border, align: 'center', gap: 0
  }, [stateEl, m1, m2, m3, spacer(), actions2]);
}

function noshiftBanner(bp) {
  var d = loDim(bp);
  var w = d.mainW - d.gutter * 2;
  var ico = frame('ico', {
    dir: 'H', w: 40, h: 40, radius: 999, align: 'center', justify: 'center',
    bg: K.surface, stroke: K.danger
  }, [icon('i-alert', K.danger, 20)]);
  var texts = frame('noshift-text', { dir: 'V' }, [
    txt(L('مفيش وردية مفتوحة', 'No open shift'), { size: 14, w: 700, color: K.danger, lh: 20 }),
    txt(L('افتح وردية الأول عشان التحصيل يتسجّل باسمك وورديتك — تقدر تشوف الجلسات وتديرها عادي.', 'Open a shift first so collections are recorded under your name and shift — you can still view and manage sessions.'), {
      size: 11.5, w: 400, color: K.ink2, lh: 18, width: bp === '390' ? w - 32 - 40 - 12 : null
    })
  ]);
  if (bp === '390') {
    return frame('noshift-banner', {
      dir: 'V', w: w, px: 16, py: 12, gap: 12, radius: 16, bg: K.dangerSoft, bgA: K.dangerSoftA, stroke: K.danger
    }, [
      frame('row', { dir: 'H', w: w - 32, gap: 12, align: 'center' }, [ico, G(texts)]),
      btn(L('فتح وردية جديدة', 'Open new shift'), { kind: 'primary', icon: 'i-clock', h: 44, w: w - 32 })
    ]);
  }
  return frame('noshift-banner', {
    dir: 'H', w: w, px: 16, py: 12, gap: 12, radius: 16, align: 'center',
    bg: K.dangerSoft, bgA: K.dangerSoftA, stroke: K.danger
  }, [ico, G(texts), btn(L('فتح وردية جديدة', 'Open new shift'), { kind: 'primary', icon: 'i-clock' })]);
}

/* ------------------------------------------------------------ inboxes ---- */

function loInboxes(bp, quiet) {
  var d = loDim(bp);
  var w = (d.board - 8) / 2;
  function inbox(iconName, label, count, tone) {
    return frame('inbox/' + label, {
      dir: 'H', w: w, h: 52, px: 12, gap: 10, radius: 16, align: 'center', bg: K.surface, stroke: K.border
    }, [
      icon(iconName, quiet ? K.inkMuted : (tone === 'acc' ? K.accentInk : tone === 'warn' ? K.warning : K.ink2), 20),
      G(txt(label, { size: 13, w: 700, color: K.ink, lh: 18 })),
      countBubble(count, quiet ? 'muted' : tone, { size: 24, fs: 12, px: 0 })
    ]);
  }
  return frame('inboxes', { dir: 'H', w: d.board, gap: 8 }, [
    inbox('i-coffee', L('طلبات الخدمة', 'Service requests'), quiet ? '0' : '3', quiet ? 'muted' : 'warn'),
    inbox('i-transfer', L('تحويلات بانتظار المراجعة', 'Transfers awaiting review'), quiet ? '0' : '2', quiet ? 'muted' : 'acc')
  ]);
}

/* ---------------------------------------------------------- board head --- */

function loBoardHead(bp, quiet) {
  var d = loDim(bp);
  var nAttn = quiet ? 0 : attentionData().length;
  var nRun = quiet ? 0 : runningData().length;
  var nUp = quiet ? 0 : upcomingData().length;
  var nFree = quiet ? freeQuietData().length : freeData().length;
  var nAll = nAttn + nRun + nUp + nFree;
  var pillsData = [
    [L('الكل', 'All'), String(nAll), K.success, true],
    [L('يحتاج انتباه', 'Needs attention'), String(nAttn), K.warning],
    [L('قيد اللعب', 'In play'), String(nRun), K.success],
    [L('قادم', 'Upcoming'), String(nUp), K.accent],
    [L('متاح', 'Available'), String(nFree), K.inkMuted]
  ];
  if (bp === '390') {
    /* wrap into two rows — nothing clipped at 390 */
    var row1 = frame('pills/row1', { dir: 'H', w: d.board, gap: 6, align: 'center' }, [
      pill(pillsData[0][0], { dot: pillsData[0][2] || K.inkMuted, count: pillsData[0][1], on: true, px: 10 }),
      pill(pillsData[1][0], { dot: pillsData[1][2], count: pillsData[1][1], px: 10 })
    ]);
    var row2 = frame('pills/row2', { dir: 'H', w: d.board, gap: 6, align: 'center' }, [
      pill(pillsData[2][0], { dot: pillsData[2][2], count: pillsData[2][1], px: 10 }),
      pill(pillsData[3][0], { dot: pillsData[3][2], count: pillsData[3][1], px: 10 }),
      pill(pillsData[4][0], { dot: pillsData[4][2], count: pillsData[4][1], px: 10 })
    ]);
    return frame('board-head', { dir: 'V', w: d.board, pt: 12, pb: 10, gap: 8 }, [
      row1, row2,
      btn(L('حجز جديد', 'New booking'), { kind: 'primary', icon: 'i-plus', h: 44, w: d.board })
    ]);
  }
  var pills = frame('pills', { dir: 'H', gap: 6, align: 'center' }, pillsData.map(function (p) {
    return pill(p[0], { dot: p[2] || K.inkMuted, count: p[1], on: !!p[3] });
  }));
  return frame('board-head', {
    dir: 'H', w: d.board, h: 66, pt: 14, pb: 12, gap: 8, align: 'center'
  }, [
    pills,
    spacer(),
    seg([{ icon: 'i-grid2', label: L('شبكة', 'Grid') }, { icon: 'i-list', label: L('جدول', 'List') }], 0),
    btn(L('حجز جديد', 'New booking'), { kind: 'primary', icon: 'i-plus' })
  ]);
}

/* ------------------------------------------------- v3 attention card ---- */

/* Figma's layoutGrow only accepts 0 or 1 (no flex-grow ratios), so the
   Collect / Manage pair gets explicit widths split by the wanted ratio. */
function actionWidths(inner, ratio) {
  var ghostW = Math.round((inner - 8) / (ratio + 1));
  return { ghost: ghostW, pay: inner - 8 - ghostW };
}

function stationCard(o, d, locked) {
  var w = d.stationW;
  var inner = w - 2 - 28;
  var aw = actionWidths(inner, 1.45);
  var payBtn = btn(L('تحصيل', 'Collect'), { kind: locked ? 'primary-off' : 'primary', icon: locked ? 'i-lock' : 'i-cash', amount: o.amount, w: aw.pay });
  var ghost = btn(L('إدارة الجلسة', 'Manage session'), { kind: 'ghost', w: aw.ghost });

  var kids = [
    frame('st-top', { dir: 'H', w: inner, gap: 8, align: 'min' }, [
      G(frame('st-title', { dir: 'V', gap: 2 }, [
        txt(o.room, { size: 16, w: 700, color: K.ink, lh: 24, width: inner - 120 }),
        frame('plat', { dir: 'H', gap: 5, align: 'center' }, [
          icon(o.device === 'pc' ? 'i-desktop' : o.device === 'billiard' ? 'i-billiard' : 'i-gamepad', K.inkMuted, 13),
          txt(o.plat, { size: 11.5, w: 400, color: K.ink2, lh: 17 }),
          o.space === 'open_area' ? tag(L('منطقة مفتوحة', 'Open Area'), 'acc', { size: 10, h: 20 }) : null
        ])
      ])),
      tag(o.state, o.tone, { icon: o.stateIcon })
    ]),
    deviceStage({
      kind: o.device, w: inner, h: d.stageH, tint: o.tone,
      label: o.label, value: o.value, sub: o.sub
    }),
    frame('who-amount', { dir: 'H', w: inner, justify: 'between', align: 'center', gap: 8 }, [
      frame('who', { dir: 'H', gap: 8, align: 'center' }, [
        avatar(o.initials, 32, o.muted),
        frame('who-text', { dir: 'V' }, [
          txt(o.name, { size: 13, w: 700, color: K.ink, lh: 18 }),
          txt(o.phone, { size: 11.5, w: 400, color: K.inkMuted, lh: 16 })
        ])
      ]),
      frame('amount', { dir: 'V', gap: 1, align: RTL ? 'min' : 'max' }, [
        txt(o.dueLabel, { size: 10.5, w: 700, color: K.inkMuted, lh: 14 }),
        money(o.amount, { size: 22, lh: 28 })
      ])
    ]),
    frame('actions', { dir: 'H', w: inner, gap: 8 }, [ghost, payBtn])
  ];
  if (locked) {
    kids.push(frame('reason-line', { dir: 'H', gap: 5, align: 'center', pt: 2 }, [
      icon('i-lock', K.inkMuted, 12),
      txt(L('التحصيل محتاج وردية مفتوحة', 'Collecting needs an open shift'), { size: 10.5, w: 400, color: K.inkMuted, lh: 15 })
    ]));
  }
  return frame('station/' + o.room, {
    dir: 'V', w: w, px: 14, py: 12, gap: 10, radius: 16,
    bg: K.surface, stroke: K.border, clip: true
  }, kids);
}

function loAttention(bp, state) {
  var d = loDim(bp);
  var locked = state === 'noshift';
  var list = attentionData();
  var cards = list.map(function (o) { return stationCard(o, d, locked); });
  var grid;
  if (bp === '390') {
    grid = frame('grid2', { dir: 'V', w: d.board, gap: 12 }, cards);
  } else {
    /* two cards per row — works for 2 or 3+ (overtime card included) */
    var rows = [];
    for (var i = 0; i < cards.length; i += 2) {
      rows.push(frame('grid2-row', { dir: 'H', w: d.board, gap: 12 }, cards.slice(i, i + 2)));
    }
    grid = frame('grid2', { dir: 'V', w: d.board, gap: 12 }, rows);
  }
  return frame('section/attn', { dir: 'V', w: d.board }, [
    sectionHead(L('يحتاج انتباهك الآن', 'Needs attention now'), String(list.length), L('الأقرب للخطر أولًا', 'Most at risk first'), 'attn'),
    grid
  ]);
}

/* --------------------------------------- legacy v2 card (for compare) --- */

function legacyStationCard(o, w) {
  var inner = w - 2 - 28;
  var aw = actionWidths(inner, 1.35);
  var payBtn = btn(L('تحصيل', 'Collect'), { kind: 'primary', icon: 'i-cash', amount: o.amount, w: aw.pay });
  var ghost = btn(L('إدارة الجلسة', 'Manage session'), { kind: 'ghost', w: aw.ghost });
  return frame('legacy-card/' + o.room, {
    dir: 'V', w: w, px: 14, py: 14, gap: 10, radius: 16, bg: K.surface, stroke: K.border, clip: true
  }, [
    frame('st-top', { dir: 'H', w: inner, gap: 8, align: 'min' }, [
      G(frame('st-title', { dir: 'V', gap: 1 }, [
        txt(o.room, { size: 16, w: 700, color: K.ink, lh: 24 }),
        txt(o.plat, { size: 11.5, w: 400, color: K.ink2, lh: 17 })
      ])),
      tag(o.tag, o.tone, { icon: o.tagIcon })
    ]),
    frame('who', { dir: 'H', w: inner, gap: 8, align: 'center' }, [
      avatar(o.initials, 32, o.muted),
      G(frame('who-text', { dir: 'V' }, [
        txt(o.name, { size: 13, w: 700, color: K.ink, lh: 18 }),
        txt(o.phone, { size: 11.5, w: 400, color: K.inkMuted, lh: 16 })
      ]))
    ]),
    frame('between', { dir: 'H', w: inner, justify: 'between', align: 'center' }, [
      frame('timer-label', { dir: 'V' }, [
        txt(o.over, { size: 11, w: 700, color: o.overTone === 'bad' ? K.danger : K.inkMuted, lh: 16 }),
        txt(o.cap, { size: 12, w: 400, color: K.ink2, lh: 20 })
      ]),
      timerVal(o.timer, o.timerTone, 28, 36)
    ]),
    frame('amount', { dir: 'H', w: inner, justify: 'between', align: 'baseline' }, [
      txt(L('المتبقي للدفع', 'Due now'), { size: 11, w: 700, color: K.inkMuted, lh: 16 }),
      money(o.amount, { size: 24, lh: 32 })
    ]),
    frame('actions', { dir: 'H', w: inner, gap: 8 }, [ghost, payBtn]),
    ABS(frame('edge', { w: 3, h: 257, bg: K.danger }), RTL ? w - 3 : 0, 0)
  ]);
}

/* legacy data used by the before/after comparison frames (v2 card) */
function legacyAttentionData() {
  return {
    pc: {
      room: L('Open Area 1 — PC', 'Open Area 1 — PC'), plat: L('فردي · PC', 'Solo · PC'), tag: L('وقت مفتوح', 'Open time'), tone: 'acc', tagIcon: 'i-pulse',
      initials: L('يع', 'YO'), muted: true, name: L('يوسف عمرو', 'Youssef Amr'), phone: '01123456780 · ' + L('1 لاعب', '1 player'),
      over: L('متبقّي على الجلسة', 'Time left on session'), overTone: 'muted', cap: L('بدأت 11:00 م', 'Started 11:00 PM'), timer: '00:42:05', timerTone: 'ok', amount: '200.00'
    },
    ps: {
      room: L('غرفة 3 — PS5', 'Room 3 — PS5'), plat: L('جماعي · PlayStation 5', 'Group · PlayStation 5'), tag: L('غير مدفوع', 'Unpaid'), tone: 'warn', tagIcon: 'i-alert',
      initials: L('كس', 'KS'), muted: false, name: L('كريم السيد', 'Karim El Sayed'), phone: '01023456789 · ' + L('2 لاعب', '2 players'),
      over: L('متبقّي على الجلسة', 'Time left on session'), overTone: 'muted', cap: L('ينتهي 12:00 ص', 'Ends 12:00 AM'), timer: '00:18:14', timerTone: 'ok', amount: '330.00'
    },
    over: {
      room: L('Open Area 2 — PS5', 'Open Area 2 — PS5'), plat: L('فردي · PlayStation 5', 'Solo · PlayStation 5'), tag: L('تجاوز الوقت', 'Overtime'), tone: 'bad', tagIcon: 'i-clock',
      initials: L('هس', 'HS'), muted: false, name: L('هاني سمير', 'Hany Samir'), phone: L('1 لاعب · انتهى 11:38 م', '1 player · Ended 11:38 PM'),
      over: L('في وقت إضافي', 'In overtime'), overTone: 'bad', cap: L('انتهى 11:38 م', 'Ended 11:38 PM'), timer: '00:04:32', timerTone: 'bad', amount: '285.00'
    }
  };
}

/* new-card data for the comparison frames (v3 card) */
function compareNewData() {
  return {
    pc: {
      device: 'pc', space: 'open_area', room: L('Open Area 1 — PC', 'Open Area 1 — PC'), plat: L('فردي · جهاز مكتبي', 'Solo · Desktop rig'),
      state: L('وقت مفتوح', 'Open time'), tone: 'ok', stateIcon: 'i-pulse',
      label: L('الوقت المنقضي', 'Elapsed'), value: '00:42:05', sub: L('بدأت 11:00 م', 'Started 11:00 PM'),
      initials: L('يع', 'YO'), muted: true, name: L('يوسف عمرو', 'Youssef Amr'), phone: '01123456780 · ' + L('1 لاعب', '1 player'),
      dueLabel: L('المتبقي للدفع', 'Due now'), amount: '200.00'
    },
    ps: {
      device: 'console', space: 'room', room: L('غرفة 3 — PlayStation 5', 'Room 3 — PlayStation 5'), plat: L('جماعي · 2 يد تحكم', 'Group · 2 controllers'),
      state: L('جلسة محددة', 'Timed session'), tone: 'acc', stateIcon: 'i-clock',
      label: L('المتبقي للجلسة', 'Time left'), value: '00:18:14', sub: L('ينتهي 12:00 ص', 'Ends 12:00 AM'),
      initials: L('كس', 'KS'), muted: false, name: L('كريم السيد', 'Karim El Sayed'), phone: '01023456789 · ' + L('2 لاعب', '2 players'),
      dueLabel: L('المتبقي للدفع', 'Due now'), amount: '330.00'
    },
    over: {
      device: 'console', space: 'open_area', room: L('Open Area 2 — PS5', 'Open Area 2 — PS5'), plat: L('فردي · 1 يد تحكم', 'Solo · 1 controller'),
      state: L('في وقت إضافي', 'In overtime'), tone: 'bad', stateIcon: 'i-clock',
      label: L('متأخر', 'Overtime'), value: '00:04:32', sub: L('انتهى 11:38 م', 'Ended 11:38 PM'),
      initials: L('هس', 'HS'), muted: false, name: L('هاني سمير', 'Hany Samir'), phone: '01234567891 · ' + L('1 لاعب', '1 player'),
      dueLabel: L('المتبقي للدفع', 'Due now'), amount: '285.00'
    }
  };
}

/* ------------------------------------------------------------- srows ----- */

function srow(o, w, d, bp) {
  if (bp === '390') {
    var innerP = w - 2 - 28;
    return frame('srow/' + o.room, {
      dir: 'V', w: w, px: 14, py: 12, gap: 8, bg: o.upcoming ? K.surface3 : null
    }, [
      frame('row-1', { dir: 'H', w: innerP, gap: 8, align: 'center' }, [
        G(frame('roomline', { dir: 'H', gap: 8, align: 'center' }, [
          deviceChip(o.device, o.tone),
          frame('room-text', { dir: 'V' }, [
            txt(o.room, { size: 14, w: 700, color: K.ink, lh: 20 }),
            txt(o.plat, { size: 11.5, w: 400, color: K.ink2, lh: 17 })
          ])
        ])),
        frame('timer-col', { dir: 'V', gap: 0, align: RTL ? 'min' : 'max' }, [
          timerVal(o.timer, o.upcoming ? 'muted' : o.timerTone, 22, 28),
          txt(o.timerLabel, { size: 10, w: 400, color: K.inkMuted, lh: 14 })
        ])
      ]),
      frame('row-2', { dir: 'H', w: innerP, justify: 'between', align: 'center' }, [
        frame('who', { dir: 'H', gap: 8, align: 'center' }, [
          avatar(o.initials, 26, o.muted),
          frame('who-col', { dir: 'V' }, [
            txt(o.name, { size: 13, w: 700, color: K.ink, lh: 18 }),
            tag(o.tag, o.tone, { icon: o.tagIcon, size: 10, h: 20 })
          ])
        ]),
        frame('due', { dir: 'V', gap: 0, align: RTL ? 'min' : 'max' }, [
          money(o.due, { size: 16, lh: 22 }),
          txt(o.dueNote, { size: 10.5, w: 400, color: K.inkMuted, lh: 15 })
        ])
      ]),
      btn(o.action, { sm: true, h: 44, w: innerP })
    ]);
  }
  var c = d.cols;
  return frame('srow/' + o.room, {
    dir: 'H', w: w, h: 64, px: 14, py: 10, gap: 12, align: 'center', bg: o.upcoming ? K.surface3 : null
  }, [
    frame('roomline', { dir: 'H', w: c[0], gap: 8, align: 'center' }, [
      deviceChip(o.device, o.tone),
      G(frame('room-text', { dir: 'V' }, [
        txt(o.room, { size: 14, w: 700, color: K.ink, lh: 20 }),
        txt(o.plat, { size: 11.5, w: 400, color: K.ink2, lh: 17 })
      ])),
      tag(o.tag, o.tone, { icon: o.tagIcon })
    ]),
    frame('wsmeta', { dir: 'H', w: c[1], gap: 8, align: 'center' }, [
      avatar(o.initials, 26, o.muted),
      txt(o.name, { size: 13, w: 700, color: K.ink, lh: 18, width: c[1] - 34 })
    ]),
    frame('timer-col', { dir: 'V', w: c[2], gap: 0, align: 'min' }, [
      timerVal(o.timer, o.upcoming ? 'muted' : o.timerTone, 22, 28),
      txt(o.timerLabel, { size: 10, w: 400, color: K.inkMuted, lh: 14 })
    ]),
    frame('due', { dir: 'V', w: c[3], gap: 0, align: 'min' }, [
      money(o.due, { size: 16, lh: 22 }),
      txt(o.dueNote, { size: 10.5, w: 400, color: K.inkMuted, lh: 15 })
    ]),
    frame('rowact', { dir: 'H', w: c[4], justify: 'start' }, [btn(o.action, { sm: true })])
  ]);
}

function rowsBox(items, d, bp, upcoming) {
  var kids = [];
  items.forEach(function (o, i) {
    if (i > 0) kids.push(rule(K.border));
    o.upcoming = upcoming;
    kids.push(srow(o, d.board - 2, d, bp));
  });
  return frame(upcoming ? 'rows/upcoming' : 'rows/running', {
    dir: 'V', w: d.board, radius: 16, bg: K.surface, stroke: K.border, clip: true
  }, kids);
}

/* ------------------------------------------- active requests (390) ------ */

function loActiveReqs390() {
  var d = loDim('390');
  var reqs = serviceReqs();
  var rows = [];
  reqs.forEach(function (o, i) {
    if (i > 0) rows.push(rule(K.border));
    var toneColor = o.tone === 'acc' ? K.accentInk : o.tone === 'warn' ? K.warning : K.ink2;
    var act = o.actions[0];
    rows.push(frame('req-compact/' + o.type, { dir: 'H', w: d.board - 2 - 24, gap: 8, py: 8, align: 'center' }, [
      icon(o.icon, toneColor, 16),
      frame('req-compact-text', { dir: 'V', gap: 1, w: d.board - 2 - 24 - 16 - 8 - 104 - 8 }, [
        frame('req-compact-top', { dir: 'H', gap: 6, align: 'center' }, [
          txt(o.type, { size: 12, w: 700, color: toneColor, lh: 16 }),
          txt('· ' + o.time, { size: 10.5, w: 400, color: K.inkMuted, lh: 14 })
        ]),
        txt(o.room, { size: 11, w: 400, color: K.ink2, lh: 15 }),
        txt(o.short || o.note, { size: 10.5, w: 400, color: K.inkMuted, lh: 15 })
      ]),
      btn(act.label, { kind: 'soft', icon: act.icon, sm: true, h: 32, px: 9 })
    ]));
  });
  return frame('active-reqs', {
    dir: 'V', w: d.board, radius: 16, bg: K.surface, stroke: K.border, clip: true
  }, [
    frame('active-head', { dir: 'H', w: d.board, px: 12, py: 9, gap: 8, align: 'center', bg: K.surface2 }, [
      icon('i-coffee', K.warning, 16),
      txt(L('طلبات نشطة', 'Active requests'), { size: 13, w: 700, color: K.ink, lh: 18 }),
      countBubble('3', 'warn', { size: 20, px: 6 }),
      spacer(),
      link(L('عرض الكل', 'View all'), { size: 11.5 })
    ]),
    rule(K.border),
    frame('active-body', { dir: 'V', w: d.board, px: 12, py: 2 }, rows)
  ]);
}

/* ------------------------------------------------------------- tiles ----- */

function freeTile(o, w, d, bp) {
  return frame('tile/' + o.room, {
    dir: 'H', w: w, h: 66, px: 12, py: 12, gap: 10, radius: 16, align: 'center',
    bg: K.surface, stroke: K.borderControl, dash: true
  }, [
    deviceChip(o.device, 'muted'),
    G(frame('tile-text', { dir: 'V' }, [
      txt(o.room, { size: 14, w: 700, color: K.ink, lh: 20 }),
      txt(o.small, { size: 11, w: 400, color: K.inkMuted, lh: 16 })
    ])),
    btn(L('حجز', 'Book'), { sm: true })
  ]);
}

function grid3(list, d, bp) {
  if (bp === '390') {
    return frame('grid3', { dir: 'V', w: d.board, gap: 12 }, list.map(function (o) { return freeTile(o, d.board, d, bp); }));
  }
  var rows = [];
  for (var i = 0; i < list.length; i += 3) {
    rows.push(frame('grid3-row', { dir: 'H', w: d.board, gap: 12 }, list.slice(i, i + 3).map(function (o) {
      return freeTile(o, d.tileW, d, bp);
    })));
  }
  return frame('grid3', { dir: 'V', w: d.board, gap: 12 }, rows);
}

function loFree(bp, quiet) {
  var d = loDim(bp);
  if (quiet) {
    var qList = freeQuietData();
    return frame('section/free', { dir: 'V', w: d.board }, [
      sectionHead(L('متاح الآن', 'Available now'), String(qList.length), L('كل الأماكن فاضية', 'Every station is free'), 'free'),
      grid3(qList, d, bp)
    ]);
  }
  var fList = freeData();
  return frame('section/free', { dir: 'V', w: d.board }, [
    sectionHead(L('متاح الآن', 'Available now'), String(fList.length), null, 'free'),
    grid3(fList, d, bp)
  ]);
}

function quietEmpty(bp) {
  var d = loDim(bp);
  return frame('section/empty', { dir: 'V', w: d.board }, [
    emptyBlock({
      w: d.board, icon: 'i-pulse', title: L('مفيش شغل دلوقتي', 'Nothing on right now'),
      text: L('مفيش جلسات شغالة ولا حجوزات قادمة — الصالة فاضية والوردية مفتوحة.', 'No running sessions or upcoming bookings — the floor is empty and the shift is open.'),
      button: L('حجز جديد', 'New booking'), buttonIcon: 'i-plus'
    })
  ]);
}

/* -------------------------------------------------------------- rail ----- */

function railHead(tagNode) {
  return frame('rail-head', { dir: 'H', w: 328, h: 55, px: 16, gap: 8, align: 'center' }, [
    txt(L('مركز الخدمة', 'Service desk'), { size: 15, w: 700, color: K.ink, lh: 22 }),
    tagNode,
    spacer(),
    iconBtn('i-bell', { outline: true, iconSize: 16 })
  ]);
}

function railShell(h, head, panels) {
  return frame('rail', { dir: 'V', w: 328, h: h, bg: K.surface, clip: true }, [
    head, rule(K.border),
    frame('rail-scroll', { dir: 'V', w: 328, px: 12, pt: 8, pb: 8, gap: 10, G, clip: true }, panels),
    ABS(frame('rail-border', { w: 1, h: h, bg: K.border }), RTL ? 327 : 0, 0)
  ]);
}

function loRail(h) {
  var panelW = 303;
  var reqW = panelW - 2 - 24;
  var bodyInner = reqW - 2 - 18;
  var reqs = serviceReqs();
  var transfers = transfersData();

  var p1body = [];
  reqs.forEach(function (o, i) {
    if (i > 0) p1body.push(vgap(7));
    p1body.push(reqCard({
      w: reqW, px: 9, py: 7, smBtns: true, tone: o.tone, icon: o.icon, type: o.type, time: o.time,
      room: o.room, meta: o.meta, note: o.note, actions: o.actions
    }));
  });
  var panel1 = panel({
    w: panelW, title: L('طلبات الخدمة', 'Service requests'), icon: 'i-coffee', iconColor: K.warning,
    count: '3', countTone: 'warn', body: p1body
  });

  var tKids = [
    transferRow({ w: bodyInner, amount: transfers[0].amount, line1: transfers[0].line1, line2: transfers[0].line2, py: 2 }),
    rule(K.border),
    transferRow({ w: bodyInner, amount: transfers[1].amount, line1: transfers[1].line1, line2: transfers[1].line2, py: 6 }),
    frame('link-wrap', { dir: 'H', w: bodyInner, pt: 8 }, [link(L('عرض كل التحويلات', 'View all transfers'))])
  ];
  var panel2 = panel({
    w: panelW, title: L('تحويلات بانتظار المراجعة', 'Transfers to review'), icon: 'i-transfer', iconColor: K.accentInk,
    count: '2', countTone: 'acc', body: tKids
  });

  return railShell(h, railHead(tag(L('5 بانتظار', '5 waiting'), 'warn', { dot: true })), [panel1, panel2]);
}

function loRailQuiet(h) {
  var panelW = 303;
  var inner = panelW - 2 - 24;
  var panel1 = panel({
    w: panelW, title: L('طلبات الخدمة', 'Service requests'), icon: 'i-coffee', iconColor: K.inkMuted, count: '0', countTone: 'muted',
    body: [emptyBlock({ sm: true, w: inner, icon: 'i-coffee', title: L('مفيش طلبات خدمة', 'No service requests'), text: L('لما حد يطلب مقصف أو مناديل أو عامل هيظهر هنا فورًا.', 'Canteen, tissues or staff calls show up here instantly.') })]
  });
  var panel2 = panel({
    w: panelW, title: L('تحويلات بانتظار المراجعة', 'Transfers to review'), icon: 'i-transfer', iconColor: K.inkMuted, count: '0', countTone: 'muted',
    body: [emptyBlock({ sm: true, w: inner, icon: 'i-transfer', title: L('مفيش تحويلات للمراجعة', 'No transfers to review'), text: L('أي تحويل جديد محتاج مراجعة هيوصلك هنا على طول.', 'Any new transfer that needs review lands here right away.') })]
  });
  return railShell(h, railHead(tag(L('مفيش جديد', 'Nothing new'), 'muted')), [panel1, panel2]);
}

/* ----------------------------------------------------------- bottom nav -- */

function loBottomNav() {
  function item(label, iconName, on, badge) {
    var col = on ? K.accentInk : K.inkMuted;
    var kids = [icon(iconName, col, 20), txt(label, { size: 10.5, w: 700, color: col, lh: 15 })];
    if (badge) {
      var b = frame('badge', { dir: 'H', w: 18, h: 18, radius: 999, align: 'center', justify: 'center', bg: K.warning }, [
        txt(badge, { size: 10, w: 700, color: K.badgeInk, lh: 12 })
      ]);
      kids.push(ABS(b, 94 / 2 - 14, 6));
    }
    return frame('tab/' + label, { dir: 'V', w: 94, h: 63, gap: 2, align: 'center', justify: 'center' }, kids);
  }
  return frame('bottomnav', { dir: 'V', w: 390, h: 64, bg: K.surface }, [
    rule(K.border),
    frame('bottomnav-row', { dir: 'H', w: 390, px: 6, h: 63, align: 'center' }, [
      item(L('الوردية', 'Shift'), 'i-pulse', true, '2'),
      item(L('الطلبات', 'Requests'), 'i-coffee', false, '3'),
      item(L('الصندوق', 'Drawer'), 'i-cash', false, null),
      item(L('المزيد', 'More'), 'i-more', false, null)
    ])
  ]);
}

/* -------------------------------------------------------- board column --- */

function loBoardCol(bp, state) {
  var d = loDim(bp);
  var quiet = state === 'quiet';
  var kids = [];
  if (bp === '1024') {
    kids.push(frame('inboxes-wrap', { dir: 'V', w: d.board, pt: 16 }, [loInboxes(bp, quiet)]));
  }
  kids.push(loBoardHead(bp, quiet));
  var scrollKids = [];
  if (quiet) {
    scrollKids.push(quietEmpty(bp));
    scrollKids.push(loFree(bp, true));
  } else {
    scrollKids.push(loAttention(bp, state));
    if (bp === '390') scrollKids.push(loActiveReqs390());
    scrollKids.push(frame('section/run', { dir: 'V', w: d.board }, [
      sectionHead(L('قيد اللعب', 'In play'), String(runningData().length), L('مدفوع أو وقت مفتوح — لا يحتاج إجراءً الآن', 'Paid or open time — no action needed now'), 'run'),
      rowsBox(runningData(), d, bp, false)
    ]));
    scrollKids.push(frame('section/up', { dir: 'V', w: d.board }, [
      sectionHead(L('قادم', 'Upcoming'), String(upcomingData().length), L('حجوزات مؤكدة، لم تبدأ بعد', 'Confirmed bookings, not started yet'), 'up'),
      rowsBox(upcomingData(), d, bp, true)
    ]));
    scrollKids.push(loFree(bp, false));
  }
  var scroll = frame('board-scroll', { dir: 'V', w: d.board, pt: 4, pb: 28, gap: 22 }, scrollKids);
  kids.push(scroll);
  if (bp === '390') return frame('board-col', { dir: 'V', w: d.board, clip: true }, kids);
  if (bp === '1024') return frame('board-col', { dir: 'V', w: d.boardCol, px: 28, clip: true }, kids);
  return frame('board-col', { dir: 'V', w: d.boardCol, pl: RTL ? 40 : 0, pr: RTL ? 0 : 40, clip: true }, kids);
}

/* -------------------------------------------------------------- main ----- */

function loContent(bp, state, full) {
  var d = loDim(bp);
  var quiet = state === 'quiet';
  var top = state === 'noshift' ? noshiftBanner(bp) : loShiftbar(bp, state);

  if (bp === '390') {
    return frame('content', {
      dir: 'V', w: d.mainW, G, pt: 12, px: 16, gap: 0, align: 'center', clip: !full
    }, [top, loBoardCol(bp, state)]);
  }

  var boardCol = loBoardCol(bp, state);
  var rowKids = [boardCol];
  if (bp === '1440') {
    var railH = d.vp.h - 64 - 16 - 86;
    rowKids.push(quiet ? loRailQuiet(railH) : loRail(railH));
  }
  var contentRow = frame('content-row', { dir: 'H', w: d.mainW, gap: 0 }, rowKids);
  return frame('content', {
    dir: 'V', w: d.mainW, G, pt: 16, gap: 0, align: 'center', clip: true
  }, [top, contentRow]);
}

/* full-height 390 capture (entire scroll, no fixed viewport, no bottom nav)
   — used in previews so the below-the-fold blocks (active requests, in play,
   upcoming, free) can be reviewed next to the 844 viewport frame. */
function buildLiveOps390Full(state) {
  var name = 'Live Ops · 390 · full' + (state ? ' · ' + state : '') + ' · ' + langTag() + ' · ' + THEME_NAME;
  return frame(name, { dir: 'V', w: 390, bg: K.canvas }, [
    frame('main', { dir: 'V', w: 390, bg: K.canvas }, [
      loTopbar('390'), rule(K.border), loContent('390', state, true)
    ])
  ]);
}

function buildLiveOps(bp, opts) {
  opts = opts || {};
  var state = opts.state || '';
  if (bp === '390' && opts.full) return buildLiveOps390Full(state);
  var d = loDim(bp);
  var vp = d.vp;
  var name = 'Live Ops · ' + bp + (state ? ' · ' + state : '') + ' · ' + langTag() + ' · ' + THEME_NAME;
  var root = frame(name, { w: vp.w, h: vp.h, bg: K.canvas, clip: true });

  var main = frame('main', { dir: 'V', w: d.mainW, h: vp.h, bg: K.canvas, clip: true }, [
    loTopbar(bp), rule(K.border), loContent(bp, state)
  ]);
  root.appendChild(main);
  main.x = 0; main.y = 0;

  if (bp === '1440') {
    var side = loSidebar(vp.h);
    root.appendChild(side);
    if (RTL) { side.x = vp.w - 260; main.x = 0; } else { side.x = 0; main.x = 260; }
    side.y = 0;
  } else if (bp === '1024') {
    var rail = loIconRail(vp.h);
    root.appendChild(rail);
    if (RTL) { rail.x = vp.w - 80; main.x = 0; } else { rail.x = 0; main.x = 80; }
    rail.y = 0;
  } else {
    var nav = loBottomNav();
    root.appendChild(nav);
    nav.x = 0; nav.y = vp.h - 64;
  }
  return root;
}
