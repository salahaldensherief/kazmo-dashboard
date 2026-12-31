/* Pure renderers for all 8 representative KAZMO Dashboard screens */

function L(state, ar, en) { return state.lang === 'en' ? en : ar; }
function cur(state) { return state.lang === 'en' ? 'EGP' : 'ج.م'; }
function money(state, val, cls = '') {
  return `<span class="money ${cls}"><span>${val}</span><span class="cur">${cur(state)}</span></span>`;
}
function stageSvg(kind, stateKey, lang) {
  const dir = lang === 'en' ? 'ltr' : 'rtl';
  return `../../../../assets/kazmo/${kind}_${stateKey}_${dir}.svg`;
}

/* ── Inline Crisp SVG Charts ───────────────────────────────────────────── */
function barChartSvg(labels, s1, s2, opts = {}) {
  const W = 560, H = 190, pl = 42, pr = 12, pt = 14, pb = 28;
  const max = Math.max(...s1, ...(s2 || [0])) * 1.15 || 1;
  const iw = W - pl - pr, ih = H - pt - pb;
  const step = iw / labels.length;
  const bw = s2 ? Math.min(18, step * 0.30) : Math.min(28, step * 0.48);
  let g = '';
  for (let i = 0; i <= 3; i++) {
    const y = pt + ih - (ih * i / 3);
    const v = Math.round((max * i / 3) / 100) * 100;
    g += `<line x1="${pl}" y1="${y}" x2="${W - pr}" y2="${y}" stroke="var(--border)" stroke-dasharray="3 3" stroke-width="1"/>`;
    g += `<text x="${pl - 6}" y="${y + 4}" text-anchor="end" font-size="10" fill="var(--ink-muted)" font-family="var(--font-mono)">${v >= 1000 ? (v/1000).toFixed(1)+'k' : v}</text>`;
  }
  labels.forEach((lbl, i) => {
    const cx = pl + i * step + step / 2;
    const h1 = (s1[i] / max) * ih;
    if (s2) {
      const h2 = (s2[i] / max) * ih;
      g += `<rect x="${cx - bw - 2}" y="${pt + ih - h1}" width="${bw}" height="${h1}" rx="4" fill="var(--accent)"/>`;
      g += `<rect x="${cx + 2}" y="${pt + ih - h2}" width="${bw}" height="${h2}" rx="4" fill="var(--success)"/>`;
    } else {
      g += `<rect x="${cx - bw/2}" y="${pt + ih - h1}" width="${bw}" height="${h1}" rx="5" fill="${opts.color || 'var(--accent)'}"/>`;
    }
    g += `<text x="${cx}" y="${H - 8}" text-anchor="middle" font-size="10.5" fill="var(--ink-2)" font-family="var(--font-ui)">${lbl}</text>`;
  });
  return `<svg class="chart-box" viewBox="0 0 ${W} ${H}" preserveAspectRatio="xMidYMid meet" style="direction:ltr">${g}</svg>`;
}

function donutChartSvg(segments, centerTop, centerBot) {
  const r = 60, cx = 80, cy = 80, C = 2 * Math.PI * r;
  const total = segments.reduce((a, b) => a + b.v, 0) || 1;
  let off = 0, arcs = '';
  segments.forEach(seg => {
    const len = (seg.v / total) * C;
    arcs += `<circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="${seg.c}" stroke-width="18" stroke-dasharray="${len} ${C}" stroke-dashoffset="${-off}" transform="rotate(-90 ${cx} ${cy})"/>`;
    off += len;
  });
  return `<svg width="160" height="160" viewBox="0 0 160 160" style="flex:0 0 160px">
    <circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="var(--surface-2)" stroke-width="18"/>
    ${arcs}
    <text x="${cx}" y="${cy - 4}" text-anchor="middle" font-size="22" font-weight="700" fill="var(--ink)" font-family="var(--font-mono)">${centerTop}</text>
    <text x="${cx}" y="${cy + 14}" text-anchor="middle" font-size="11" fill="var(--ink-2)" font-family="var(--font-ui)">${centerBot}</text>
  </svg>`;
}

/* ── Application Shell (Sidebar / Rail / Bottom Nav + TopBar) ──────────── */
function renderSidebar(state, isSuper, activeId) {
  const nav = isSuper ? DATA.superNav : DATA.loungeNav;
  const user = isSuper ? DATA.superAdmin : (activeId === '02-live-ops' || activeId === '04-checkout' ? DATA.cashier : DATA.owner);
  const groupsHtml = nav.map(g => `
    <div class="nav-group">
      ${g.group ? `<div class="nav-group-label">${L(state, g.group.ar, g.group.en)}</div>` : ''}
      ${g.items.map(it => {
        const isAct = it.id === activeId || (activeId === '04-checkout' && it.id === '02-live-ops');
        return `<div class="nav-item ${isAct ? 'active' : ''}">
          ${ico(it.ico, 'ico-sm')}
          <span class="nav-lbl">${L(state, it.ar, it.en)}</span>
          ${it.badge ? `<span class="nav-badge ${it.bCls || ''}">${it.badge}</span>` : ''}
        </div>`;
      }).join('')}
    </div>
  `).join('');

  return `<aside class="sidebar">
    <div class="brand-row">
      <div class="brand-mark">K</div>
      <div class="brand-text">
        <div class="brand-wordmark">KAZMO</div>
        <div class="brand-sub">${isSuper ? L(state, 'إدارة المنصة', 'Platform Console') : L(state, 'لوحة تشغيل الصالة', 'Venue Operations')}</div>
      </div>
    </div>
    ${!isSuper ? `<div class="branch-card">
      <div class="b-ico">${ico('store', 'ico-sm')}</div>
      <div class="b-meta">
        <div class="b-name ellip">${L(state, DATA.branch.ar, DATA.branch.en)}</div>
        <div class="b-sub"><span class="dot ok"></span>${L(state, DATA.branch.metaAr, DATA.branch.metaEn)}</div>
      </div>
      ${ico('chevDown', 'ico-xs subtle')}
    </div>` : ''}
    <div class="nav-scroll">${groupsHtml}</div>
    <div class="sidebar-foot">
      <div class="user-card">
        <div class="avatar">${L(state, user.initAr, user.initEn)}</div>
        <div class="user-meta">
          <div class="user-name ellip">${L(state, user.ar, user.en)}</div>
          <div class="user-role ellip">${L(state, user.roleAr, user.roleEn)}</div>
        </div>
        ${ico('logout', 'ico-sm subtle')}
      </div>
    </div>
  </aside>`;
}

function renderRail(state, isSuper, activeId) {
  const nav = isSuper ? DATA.superNav : DATA.loungeNav;
  const flat = nav.flatMap((g, gi) => (gi > 0 ? ['sep'] : []).concat(g.items));
  return `<aside class="rail">
    <div class="brand-mark" style="margin-bottom:6px">K</div>
    ${flat.slice(0, 12).map(it => it === 'sep'
      ? '<div class="rail-sep"></div>'
      : `<div class="rail-btn ${(it.id === activeId || (activeId === '04-checkout' && it.id === '02-live-ops')) ? 'active' : ''}">
          ${ico(it.ico)}
          ${it.badge ? `<span class="rail-dot ${it.bCls || ''}">${it.badge}</span>` : ''}
        </div>`
    ).join('')}
  </aside>`;
}

function renderBottomNav(state, isSuper, activeId) {
  const items = isSuper
    ? [
        { id: '05-super-overview', ico: 'grid', ar: 'نظرة عامة', en: 'Overview' },
        { id: 'sa-lounges', ico: 'building', ar: 'الصالات', en: 'Lounges' },
        { id: 'sa-kyc', ico: 'shield', ar: 'التوثيق', en: 'KYC', badge: '7' },
        { id: 'more', ico: 'menu', ar: 'المزيد', en: 'More' },
      ]
    : (activeId === '02-live-ops' || activeId === '04-checkout')
      ? [
          { id: '02-live-ops', ico: 'pulse', ar: 'الوردية', en: 'Shift', badge: '3' },
          { id: 'requests', ico: 'cup', ar: 'الطلبات', en: 'Requests', badge: '5' },
          { id: '04-checkout', ico: 'wallet', ar: 'الصندوق', en: 'Till' },
          { id: 'more', ico: 'menu', ar: 'المزيد', en: 'More' },
        ]
      : [
          { id: '01-overview', ico: 'grid', ar: 'نظرة عامة', en: 'Overview' },
          { id: '02-live-ops', ico: 'pulse', ar: 'العمليات', en: 'Live' },
          { id: '03-rooms', ico: 'door', ar: 'الغرف', en: 'Rooms' },
          { id: 'more', ico: 'menu', ar: 'المزيد', en: 'More' },
        ];
  return `<nav class="bottom-nav">
    ${items.map(it => `<div class="bn-item ${it.id === activeId ? 'active' : ''}">
      ${ico(it.ico, 'ico-sm')}
      <span>${L(state, it.ar, it.en)}</span>
      ${it.badge ? `<span class="bn-badge">${it.badge}</span>` : ''}
    </div>`).join('')}
  </nav>`;
}

function renderTopBar(state, titleAr, titleEn, subAr, subEn) {
  if (state.vp === '390') {
    return `<header class="m-topbar">
      <div class="m-topbar-title">${L(state, titleAr, titleEn)}</div>
      <span class="conn-pill" style="height:26px;padding:0 9px;font-size:11px"><span class="dot ok"></span>${L(state, 'متصل', 'Online')}</span>
      <div class="tb-icon" style="width:34px;height:34px;flex-basis:34px">${ico('bell', 'ico-sm')}<span class="bell-dot"></span></div>
    </header>`;
  }
  const showSearch = state.vp === '1440';
  return `<header class="topbar">
    <div class="topbar-title-block">
      <h1 class="topbar-title">${L(state, titleAr, titleEn)}</h1>
      <span class="topbar-sub">${L(state, subAr, subEn)}</span>
    </div>
    <span class="conn-pill"><span class="dot ok"></span>${L(state, 'متصل', 'Online')}</span>
    <span class="tb-clock">${DATA.branch.clock}</span>
    ${showSearch ? `<div class="search-box">${ico('search', 'ico-sm')}<span>${L(state, 'ابحث عن غرفة أو عميل...', 'Search rooms or guests...')}</span><span class="kbd">⌘K</span></div>` : `<div class="tb-icon">${ico('search', 'ico-sm')}</div>`}
    <div class="tb-icon">${ico(state.theme === 'dark' ? 'sun' : 'moon', 'ico-sm')}</div>
    <div class="tb-icon">${ico('bell', 'ico-sm')}<span class="bell-dot"></span></div>
  </header>`;
}

function withShell(state, opts, contentHtml, overlayHtml = '') {
  const nav = state.vp === '1440'
    ? renderSidebar(state, opts.isSuper, opts.activeId)
    : state.vp === '1024'
      ? renderRail(state, opts.isSuper, opts.activeId)
      : '';
  return `<div class="app-shell">
    ${nav}
    <div class="main-col">
      ${renderTopBar(state, opts.titleAr, opts.titleEn, opts.subAr, opts.subEn)}
      ${contentHtml}
      ${state.vp === '390' ? renderBottomNav(state, opts.isSuper, opts.activeId) : ''}
    </div>
    ${overlayHtml}
  </div>`;
}

/* ── Shared Shift Strip (Blind Close) ──────────────────────────────────── */
function renderShiftStrip(state) {
  const mobile = state.vp === '390';
  if (mobile) {
    return `<div class="shift-strip">
      <div class="shift-id">
        <span class="dot ok"></span>
        <div>
          <div class="shift-title">${L(state, 'وردية مفتوحة', 'Shift open')}</div>
          <div class="shift-sub">${L(state, 'أحمد محمود · بدأت 8:12 م', 'Ahmed Mahmoud · Started 8:12 PM')}</div>
        </div>
      </div>
      <div class="shift-metrics-row">
        <div class="shift-metric">
          <span class="shift-m-lbl">${L(state, 'غير محصّل', 'Uncollected')}</span>
          <span class="shift-m-val">${money(state, '615.00', 'warn')}</span>
        </div>
        <div class="shift-metric">
          <span class="shift-m-lbl">${ico('lock', 'ico-xs')}${L(state, 'الصندوق المتوقع', 'Expected drawer')}</span>
          <span class="shift-m-val mono">••••••</span>
          <span class="shift-m-note">${L(state, 'إغلاق أعمى', 'Blind close')}</span>
        </div>
      </div>
      <div class="shift-actions">
        <button class="btn sm">${ico('receipt', 'ico-sm')}${L(state, 'مصروف', 'Expense')}</button>
        <button class="btn sm">${ico('lock', 'ico-sm')}${L(state, 'إغلاق الوردية', 'Close shift')}</button>
      </div>
    </div>`;
  }
  return `<div class="shift-strip">
    <div class="shift-id">
      <span class="dot ok"></span>
      <div>
        <div class="shift-title">${L(state, 'وردية مفتوحة', 'Shift open')}</div>
        <div class="shift-sub">${L(state, 'أحمد محمود · بدأت 8:12 م', 'Ahmed Mahmoud · 8:12 PM')}</div>
      </div>
    </div>
    <div class="shift-div"></div>
    <div class="shift-metric">
      <span class="shift-m-lbl">${L(state, 'غير محصّل على الجلسات', 'Uncollected on sessions')}</span>
      <span class="shift-m-val">${money(state, '615.00', 'warn')}</span>
    </div>
    <div class="shift-div"></div>
    <div class="shift-metric">
      <span class="shift-m-lbl">${ico('lock', 'ico-xs')}${L(state, 'الصندوق المتوقع', 'Expected drawer')}</span>
      <span class="shift-m-val mono">••••••</span>
      <span class="shift-m-note">${L(state, 'إغلاق أعمى · يُكشف بعد الإغلاق', 'Blind close · revealed after close')}</span>
    </div>
    <div class="shift-div"></div>
    <div class="shift-metric">
      <span class="shift-m-lbl">${L(state, 'مصروفات الوردية', 'Shift expenses')}</span>
      <span class="shift-m-val">${money(state, '0.00')}</span>
    </div>
    <div class="shift-actions">
      <button class="btn sm">${ico('receipt', 'ico-sm')}${L(state, 'تسجيل مصروف', 'Log expense')}</button>
      <button class="btn sm">${ico('lock', 'ico-sm')}${L(state, 'إغلاق الوردية', 'Close shift')}</button>
    </div>
  </div>`;
}

/* ── Screen 01: Lounge Admin Overview ──────────────────────────────────── */
function screen01Overview(state) {
  const kpis = [
    { lblAr: 'المحصل اليوم (موثق)', lblEn: 'Verified collections', val: money(state, '8,420.00'), ico: 'wallet', delta: '+14.2%', dCls: 'ok', footAr: 'مقابل 7,370 أمس', footEn: 'vs 7,370 yesterday' },
    { lblAr: 'نسبة الإشغال الآن', lblEn: 'Live occupancy', val: '<span class="num">69%</span>', ico: 'door', delta: '9/13', dCls: 'ok', footAr: '3 يحتاج انتباه', footEn: '3 need attention' },
    { lblAr: 'الجلسات النشطة', lblEn: 'Active sessions', val: '<span class="num">9</span>', ico: 'gamepad', delta: '+2', dCls: 'ok', footAr: '2 قادمة خلال ساعة', footEn: '2 upcoming in 1h' },
    { lblAr: 'تحويلات بانتظار مراجعة', lblEn: 'Transfers to review', val: '<span class="num">2</span>', ico: 'swap', delta: `360 ${cur(state)}`, dCls: '', footAr: 'خارج درج النقد', footEn: 'Outside cash drawer' },
  ];
  const chart = barChartSvg(
    state.lang === 'en' ? ['Tue','Wed','Thu','Fri','Sat','Sun','Mon'] : ['ثلاثاء','أربعاء','خميس','جمعة','سبت','أحد','إثنين'],
    [5200, 6100, 7400, 11200, 10800, 7370, 8420],
    [4800, 5600, 6800, 10500, 9900, 6900, 7950]
  );
  const body = `<div class="page-body">
    ${renderShiftStrip(state)}
    <div class="kpi-grid-4">
      ${kpis.map(k => `<div class="kpi-card">
        <div class="kpi-top"><span class="kpi-lbl">${L(state, k.lblAr, k.lblEn)}</span><span class="kpi-ico">${ico(k.ico, 'ico-sm')}</span></div>
        <div class="kpi-val">${k.val}</div>
        <div class="kpi-foot"><span>${L(state, k.footAr, k.footEn)}</span><span class="delta ${k.dCls}">${k.delta}</span></div>
      </div>`).join('')}
    </div>
    <div class="split-main">
      <div class="card">
        <div class="toolbar" style="margin-bottom:10px">
          <div class="section-hdr"><span class="section-bar"></span><h2 class="section-title">${L(state, 'الإيرادات والحجوزات (آخر 7 أيام)', 'Revenue & Collections (7 days)')}</h2></div>
          <div class="toolbar-spacer"></div>
          <div class="chart-legend">
            <span class="leg-item"><span class="leg-sw" style="background:var(--accent)"></span>${L(state, 'قيمة الحجوزات', 'Booked value')}</span>
            <span class="leg-item"><span class="leg-sw" style="background:var(--success)"></span>${L(state, 'محصل فعلي', 'Verified')}</span>
          </div>
        </div>
        ${chart}
      </div>
      <div class="card">
        <div class="toolbar" style="margin-bottom:12px">
          <div class="section-hdr"><span class="section-bar warn"></span><h2 class="section-title">${L(state, 'تنبيهات التشغيل', 'Action Queue')}</h2><span class="count-bubble">5</span></div>
          <div class="toolbar-spacer"></div>
          <button class="btn sm soft">${L(state, 'العمليات الحية', 'Open Live Ops')}</button>
        </div>
        <div class="feed-list">
          ${DATA.attention.map(a => `<div class="feed-row">
            <span class="dot ${a.state === 'bad' ? 'bad' : a.state === 'ok' ? 'ok' : 'acc'}" style="margin-top:6px"></span>
            <div style="min-width:0;flex:1">
              <div class="feed-title ellip">${L(state, a.nameAr, a.nameEn)}</div>
              <div class="feed-sub">${L(state, a.tagAr, a.tagEn)} · ${L(state, a.custAr, a.custEn)}</div>
            </div>
            <div style="text-align:end">
              ${money(state, a.due)}
              <div class="feed-time">${a.time}</div>
            </div>
          </div>`).join('')}
          ${DATA.transfers.map(t => `<div class="feed-row">
            <span class="dot warn" style="margin-top:6px"></span>
            <div style="min-width:0;flex:1">
              <div class="feed-title ellip">${L(state, 'تحويل معلّق للمراجعة', 'Pending transfer review')}</div>
              <div class="feed-sub">${L(state, t.roomAr, t.roomEn)}</div>
            </div>
            <div style="text-align:end">${money(state, t.amount)}</div>
          </div>`).join('')}
        </div>
      </div>
    </div>
    <div class="card">
      <div class="toolbar" style="margin-bottom:12px">
        <div class="section-hdr"><span class="section-bar ok"></span><h2 class="section-title">${L(state, 'أداء المحطات حسب الفئة', 'Station Occupancy by Category')}</h2></div>
        <div class="toolbar-spacer"></div>
        <button class="btn sm primary">${ico('plus', 'ico-sm')}${L(state, 'حجز جديد', 'New booking')}</button>
      </div>
      <div class="kpi-grid-4">
        ${[
          { tAr: 'PlayStation 5', tEn: 'PlayStation 5', used: '5/6', pct: 83, cls: 'ok' },
          { tAr: 'PC Esports', tEn: 'PC Esports', used: '3/4', pct: 75, cls: 'ok' },
          { tAr: 'بلياردو', tEn: 'Billiards', used: '1/2', pct: 50, cls: '' },
          { tAr: 'VR', tEn: 'VR', used: '0/1', pct: 0, cls: '' },
        ].map(c => `<div class="card tight subtle" style="display:flex;flex-direction:column;gap:8px">
          <div style="display:flex;justify-content:space-between;font-weight:700;font-size:13px"><span>${L(state, c.tAr, c.tEn)}</span><span class="num muted">${c.used}</span></div>
          <div class="progress-track"><div class="progress-fill ${c.cls}" style="width:${c.pct}%"></div></div>
        </div>`).join('')}
      </div>
    </div>
  </div>`;
  return withShell(state, {
    isSuper: false, activeId: '01-overview',
    titleAr: 'نظرة عامة', titleEn: 'Overview',
    subAr: DATA.branch.dateAr, subEn: DATA.branch.dateEn,
  }, body);
}

/* ── Screen 02: Live Operations (Counter v3 Fidelity) ──────────────────── */
function renderStationCard(state, a) {
  const tagCls = a.state === 'bad' ? 'bad' : a.state === 'ok' ? 'ok' : 'acc';
  const cardCls = a.state === 'bad' ? 'overtime' : a.state === 'ok' ? 'open-time' : '';
  return `<div class="station-card ${cardCls}">
    <div class="st-head">
      <div style="min-width:0">
        <div class="st-name ellip">${L(state, a.nameAr, a.nameEn)}</div>
        <div class="st-meta">
          ${ico(a.kind === 'pc' ? 'pc' : 'gamepad', 'ico-xs')}
          <span>${L(state, a.metaAr, a.metaEn)}</span>
          ${a.openArea ? `<span class="tag acc sq">${L(state, 'منطقة مفتوحة', 'Open Area')}</span>` : ''}
        </div>
      </div>
      <span class="tag ${tagCls}">${a.state === 'bad' ? ico('alert', 'ico-xs') : a.state === 'ok' ? ico('pulse', 'ico-xs') : ico('clock', 'ico-xs')}${L(state, a.tagAr, a.tagEn)}</span>
    </div>
    <div class="stage-box">
      <img src="${stageSvg(a.kind, a.state, state.lang)}" alt="">
      <div class="stage-overlay">
        <div class="stage-ov-lbl ${a.state}">${L(state, a.ovLblAr, a.ovLblEn)}</div>
        <div class="stage-ov-time">${a.time}</div>
        <div class="stage-ov-sub">${L(state, a.ovSubAr, a.ovSubEn)}</div>
      </div>
    </div>
    <div class="st-mid">
      <div class="st-cust">
        <div class="avatar sm">${L(state, a.initAr, a.initEn)}</div>
        <div style="min-width:0">
          <div class="st-cust-name ellip">${L(state, a.custAr, a.custEn)}</div>
          <div class="st-cust-sub num">${a.phone} · ${a.players}p</div>
        </div>
      </div>
      <div class="st-due">
        <div class="st-due-lbl">${a.est ? L(state, 'تقديري', 'Estimated') : L(state, 'المتبقي للدفع', 'Due now')}</div>
        ${money(state, a.due)}
      </div>
    </div>
    <div class="st-actions">
      <button class="btn sm">${L(state, 'إدارة الجلسة', 'Manage')}</button>
      <button class="btn sm primary">${ico('cash', 'ico-sm')}${L(state, 'تحصيل', 'Collect')} <span class="num">${a.due}</span></button>
    </div>
  </div>`;
}

function renderServiceRail(state) {
  return `<aside class="service-rail">
    <div class="toolbar">
      <div class="section-hdr"><h2 class="section-title">${L(state, 'مركز الخدمة', 'Service desk')}</h2><span class="tag warn">${L(state, '5 بانتظار', '5 waiting')}</span></div>
    </div>
    <div class="section-hdr" style="margin-top:2px">${ico('cup', 'ico-sm warn')}<span class="section-title" style="font-size:12.5px">${L(state, 'طلبات الخدمة', 'Service requests')}</span><span class="count-bubble">3</span></div>
    ${DATA.requests.map(r => `<div class="req-card">
      <div class="req-top">
        <span class="req-type ${r.cls}">${ico(r.cls ? 'clock' : 'bell', 'ico-xs')}${L(state, r.typeAr, r.typeEn)}</span>
        <span class="req-time">${r.time}</span>
      </div>
      <div>
        <div style="font-size:13px;font-weight:700">${L(state, r.roomAr, r.roomEn)}</div>
        <div style="font-size:11px;color:var(--ink-muted)">${L(state, r.custAr, r.custEn)}</div>
      </div>
      <div class="req-note">${L(state, r.noteAr, r.noteEn)}</div>
      ${r.dual
        ? `<div style="display:grid;grid-template-columns:1fr 1fr;gap:6px"><button class="btn sm soft">${ico('check', 'ico-xs')}${L(state, 'قبول', 'Accept')}</button><button class="btn sm">${L(state, 'رفض', 'Decline')}</button></div>`
        : `<button class="btn sm soft full">${ico('check', 'ico-xs')}${L(state, r.actAr, r.actEn)}</button>`}
    </div>`).join('')}
    <div class="section-hdr" style="margin-top:4px">${ico('swap', 'ico-sm')}<span class="section-title" style="font-size:12.5px">${L(state, 'تحويلات بانتظار المراجعة', 'Transfers to review')}</span><span class="count-bubble">2</span></div>
    ${DATA.transfers.map(t => `<div class="trf-row">
      <div style="min-width:0">
        ${money(state, t.amount)}
        <div style="font-size:11.5px;color:var(--ink-2)">${L(state, t.roomAr, t.roomEn)}</div>
        <div style="font-size:10.5px;color:var(--ink-muted)">${L(state, t.viaAr, t.viaEn)}</div>
      </div>
      <button class="btn sm">${L(state, 'مراجعة', 'Review')}</button>
    </div>`).join('')}
    <div class="reason-line" style="margin-top:-4px">${ico('info', 'ico-xs')}${L(state, 'التحويلات المعلقة خارج درج النقد', 'Pending transfers are outside cash drawer')}</div>
  </aside>`;
}

function screen02LiveOps(state, opts = {}) {
  const showRail = state.vp === '1440';
  const showInboxBtns = state.vp === '1024';
  const board = `<div class="live-wrap">
    <div class="live-board">
      ${renderShiftStrip(state)}
      ${showInboxBtns ? `<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
        <button class="btn soft full">${ico('bell', 'ico-sm')}${L(state, 'طلبات الخدمة', 'Service requests')} <span class="count-bubble">3</span></button>
        <button class="btn full">${ico('swap', 'ico-sm')}${L(state, 'تحويلات للمراجعة', 'Transfers to review')} <span class="count-bubble">2</span></button>
      </div>` : ''}
      <div class="toolbar">
        <span class="pill active">${L(state, 'الكل', 'All')} <span class="p-cnt">13</span></span>
        <span class="pill"><span class="dot warn"></span>${L(state, 'يحتاج انتباه', 'Attention')} <span class="p-cnt">3</span></span>
        <span class="pill"><span class="dot ok"></span>${L(state, 'قيد اللعب', 'In play')} <span class="p-cnt">4</span></span>
        <span class="pill"><span class="dot acc"></span>${L(state, 'قادم', 'Upcoming')} <span class="p-cnt">2</span></span>
        <span class="pill"><span class="dot muted"></span>${L(state, 'متاح', 'Free')} <span class="p-cnt">4</span></span>
        <div class="toolbar-spacer"></div>
        ${state.vp !== '390' ? `<div class="seg"><button class="seg-btn active">${ico('grid', 'ico-xs')}${L(state, 'شبكة', 'Grid')}</button><button class="seg-btn">${ico('list', 'ico-xs')}${L(state, 'جدول', 'List')}</button></div>` : ''}
        <button class="btn primary ${state.vp === '390' ? 'full' : 'sm'}">${ico('plus', 'ico-sm')}${L(state, 'حجز جديد', 'New booking')}</button>
      </div>
      <div class="section-hdr"><span class="section-bar warn"></span><h2 class="section-title">${L(state, 'يحتاج انتباهك الآن', 'Needs attention now')}</h2><span class="count-bubble">3</span><span class="section-cap">${L(state, 'الأقرب للخطر أولاً', 'Most urgent first')}</span></div>
      <div class="attn-grid">
        ${DATA.attention.map(a => renderStationCard(state, a)).join('')}
      </div>
      <div class="section-hdr"><span class="section-bar ok"></span><h2 class="section-title">${L(state, 'قيد اللعب', 'In play')}</h2><span class="count-bubble">3</span></div>
      <div class="srow-list">
        ${DATA.inPlay.map(r => `<div class="srow">
          <div style="display:flex;align-items:center;gap:10px;min-width:0">
            <span class="kpi-ico">${ico(r.ico, 'ico-sm')}</span>
            <div style="min-width:0"><div style="font-size:13px;font-weight:700" class="ellip">${L(state, r.nameAr, r.nameEn)}</div><div style="font-size:11.5px;color:var(--ink-2)">${L(state, r.custAr, r.custEn)}</div></div>
          </div>
          <span class="tag ${r.tagCls}">${L(state, r.tagAr, r.tagEn)}</span>
          <span class="srow-timer">${r.timer}</span>
          ${money(state, r.due)}
          <div class="srow-actions" style="display:flex;gap:6px">
            <button class="btn sm">${L(state, 'إدارة', 'Manage')}</button>
            ${r.due !== '0.00' ? `<button class="btn sm soft">${L(state, 'تحصيل', 'Collect')}</button>` : ''}
          </div>
        </div>`).join('')}
      </div>
      <div class="section-hdr"><span class="section-bar" style="background:var(--border-strong)"></span><h2 class="section-title">${L(state, 'متاح الآن', 'Available now')}</h2><span class="count-bubble">4</span></div>
      <div class="free-grid">
        ${DATA.freeTiles.map(f => `<div class="free-tile">
          <div class="free-tile-ico">${ico(f.ico, 'ico-sm')}</div>
          <div style="min-width:0"><div class="free-tile-name ellip">${L(state, f.nameAr, f.nameEn)}</div><div class="free-tile-sub ellip">${L(state, f.subAr, f.subEn)}</div></div>
        </div>`).join('')}
      </div>
    </div>
    ${showRail ? renderServiceRail(state) : ''}
  </div>`;
  return withShell(state, {
    isSuper: false, activeId: opts.activeId || '02-live-ops',
    titleAr: 'العمليات الحية', titleEn: 'Live Operations',
    subAr: DATA.branch.dateAr, subEn: DATA.branch.dateEn,
  }, board, opts.overlay || '');
}

/* ── Screen 03: Room Management ────────────────────────────────────────── */
function screen03Rooms(state) {
  const isMob = state.vp === '390';
  const kpis = [
    { lAr: 'إجمالي المحطات', lEn: 'Total stations', v: '13', i: 'door', fAr: '3 مناطق لعب', fEn: '3 space types' },
    { lAr: 'متاحة للحجز', lEn: 'Available now', v: '4', i: 'check', fAr: 'جاهزة للتشغيل', fEn: 'Ready to assign' },
    { lAr: 'مشغولة حالياً', lEn: 'In session', v: '8', i: 'pulse', fAr: '62% نسبة الإشغال', fEn: '62% utilization' },
    { lAr: 'قيد الصيانة', lEn: 'Maintenance', v: '1', i: 'alert', fAr: 'محطة 7 — PC', fEn: 'Station 7 — PC' },
  ];
  const tableHtml = `<div class="table-wrap">
    <div class="tbl-scroll">
      <table class="k-table">
        <thead><tr>
          <th>${L(state, 'الغرفة / المحطة', 'Room / Station')}</th>
          <th>${L(state, 'الجهاز', 'Device')}</th>
          <th>${L(state, 'المساحة', 'Space')}</th>
          <th>${L(state, 'السعر / ساعة (فردي · جماعي)', 'Hourly Rate (Solo · Group)')}</th>
          <th>${L(state, 'الوقت المفتوح', 'Open Time')}</th>
          <th>${L(state, 'الحالة', 'Status')}</th>
          <th>${L(state, 'اونلاين', 'Online')}</th>
          <th class="act-col">${L(state, 'الإجراءات', 'Actions')}</th>
        </tr></thead>
        <tbody>
          ${DATA.rooms.map(r => `<tr>
            <td>
              <div style="font-weight:700">${L(state, r.nameAr, r.nameEn)}</div>
              <div style="font-size:11.5px;color:var(--ink-muted)">${L(state, r.subAr, r.subEn)}</div>
            </td>
            <td><span class="tag sq">${ico(r.ico, 'ico-xs')}${L(state, r.deviceAr, r.deviceEn)}</span></td>
            <td><span class="tag ${r.spaceCls}">${L(state, r.spaceAr, r.spaceEn)}</span></td>
            <td>
              <div style="display:flex;align-items:center;gap:6px;white-space:nowrap">
                ${money(state, r.solo)} <span class="subtle">/</span> ${money(state, r.group)}
              </div>
              ${r.ctrl !== '0' ? `<div class="bill-sub">+${r.ctrl} ${cur(state)} ${L(state, 'دراع إضافي', 'extra ctrl')}</div>` : ''}
            </td>
            <td><span class="tag ${r.openTime ? 'ok' : ''} sq">${r.openTime ? L(state, 'مفعّل', 'Enabled') : L(state, 'معطّل', 'Off')}</span></td>
            <td><span class="tag ${r.statusCls}"><span class="dot ${r.statusCls}"></span>${L(state, r.statusAr, r.statusEn)}</span></td>
            <td><span class="toggle ${r.online ? 'on' : ''}"></span></td>
            <td class="act-col">
              <button class="btn sm ghost">${ico('edit', 'ico-sm')}</button>
              <button class="btn sm ghost">${ico('more', 'ico-sm')}</button>
            </td>
          </tr>`).join('')}
        </tbody>
      </table>
    </div>
    <div class="pag-bar">
      <span>${L(state, 'عرض 1–6 من 13 محطة', 'Showing 1–6 of 13 stations')}</span>
      <div style="display:flex;gap:6px"><button class="btn sm">${L(state, 'السابق', 'Previous')}</button><button class="btn sm soft">${L(state, 'التالي', 'Next')}</button></div>
    </div>
  </div>`;

  const mobCards = `<div class="m-card-list">
    ${DATA.rooms.map(r => `<div class="m-record">
      <div class="m-rec-head">
        <div>
          <div style="font-size:14px;font-weight:700">${L(state, r.nameAr, r.nameEn)}</div>
          <div style="font-size:11.5px;color:var(--ink-2)">${L(state, r.subAr, r.subEn)}</div>
        </div>
        <span class="tag ${r.statusCls}"><span class="dot ${r.statusCls}"></span>${L(state, r.statusAr, r.statusEn)}</span>
      </div>
      <div style="display:flex;gap:6px;flex-wrap:wrap">
        <span class="tag sq">${ico(r.ico, 'ico-xs')}${L(state, r.deviceAr, r.deviceEn)}</span>
        <span class="tag ${r.spaceCls} sq">${L(state, r.spaceAr, r.spaceEn)}</span>
        <span class="tag ${r.openTime ? 'ok' : ''} sq">${r.openTime ? L(state, 'وقت مفتوح', 'Open time') : L(state, 'محدد فقط', 'Fixed only')}</span>
      </div>
      <div class="m-rec-grid">
        <div class="m-rec-kv"><span class="m-rec-k">${L(state, 'فردي / جماعي', 'Solo / Group')}</span><span class="m-rec-v">${money(state, r.solo)} / ${money(state, r.group)}</span></div>
        <div class="m-rec-kv"><span class="m-rec-k">${L(state, 'حجز أونلاين', 'Online booking')}</span><span class="m-rec-v"><span class="toggle ${r.online ? 'on' : ''}"></span></span></div>
      </div>
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">
        <button class="btn sm">${ico('tag', 'ico-xs')}${L(state, 'التسعير', 'Pricing')}</button>
        <button class="btn sm soft">${ico('edit', 'ico-xs')}${L(state, 'تعديل', 'Edit')}</button>
      </div>
    </div>`).join('')}
  </div>`;

  const body = `<div class="page-body">
    <div class="kpi-grid-4">
      ${kpis.map(k => `<div class="kpi-card">
        <div class="kpi-top"><span class="kpi-lbl">${L(state, k.lAr, k.lEn)}</span><span class="kpi-ico">${ico(k.i, 'ico-sm')}</span></div>
        <div class="kpi-val num">${k.v}</div>
        <div class="kpi-foot"><span>${L(state, k.fAr, k.fEn)}</span></div>
      </div>`).join('')}
    </div>
    <div class="toolbar">
      <span class="pill active">${L(state, 'الكل', 'All')} <span class="p-cnt">13</span></span>
      <span class="pill">${L(state, 'منطقة مفتوحة', 'Open Area')} <span class="p-cnt">6</span></span>
      <span class="pill">${L(state, 'غرفة قياسية', 'Standard')} <span class="p-cnt">5</span></span>
      <span class="pill">${L(state, 'VIP', 'VIP')} <span class="p-cnt">2</span></span>
      <div class="toolbar-spacer"></div>
      <button class="btn primary ${isMob ? 'full' : 'sm'}">${ico('plus', 'ico-sm')}${L(state, 'إضافة غرفة جديدة', 'Add new room')}</button>
    </div>
    ${isMob ? mobCards : tableHtml}
  </div>`;
  return withShell(state, {
    isSuper: false, activeId: '03-rooms',
    titleAr: 'الغرف والمحطات', titleEn: 'Rooms & Stations',
    subAr: L(state, 'إدارة الأجهزة والأسعار والتوفر الفوري', 'Devices, pricing tiers, and live availability'),
    subEn: 'Devices, pricing tiers, and live availability',
  }, body);
}

/* ── Screen 04: Booking Details & Checkout ─────────────────────────────── */
function checkoutPanels(state) {
  return `<div class="sheet-panel">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:8px">
      <div class="section-hdr">${ico('receipt', 'ico-sm')}<span class="section-title" style="font-size:13px">${L(state, 'تفاصيل الحساب', 'Bill summary')}</span></div>
      <span class="tag warn">${ico('clock', 'ico-xs')}${L(state, 'تقديري · يُحسب عند التحصيل', 'Estimated · final at checkout')}</span>
    </div>
    <div class="bill-row"><div><div style="font-weight:600">${L(state, 'غرفة 3 — PlayStation 5 · ساعتان', 'Room 3 — PlayStation 5 · 2 hours')}</div><div class="bill-sub">${L(state, '120.00 ج.م/س · 10:00 م – 12:00 ص', '120.00 EGP/h · 10:00 PM – 12:00 AM')}</div></div>${money(state, '240.00')}</div>
    <div class="bill-row"><div><div style="font-weight:600">${L(state, 'إضافة: يد تحكم إضافية ×1', 'Add-on: Extra controller ×1')}</div><div class="bill-sub">${L(state, 'أضيفت 10:04 م', 'Added 10:04 PM')}</div></div>${money(state, '45.00')}</div>
    <div class="bill-row"><div><div style="font-weight:600">${L(state, 'مقصف: شاي ×1 · مياه ×1', 'Canteen: Tea ×1 · Water ×1')}</div><div class="bill-sub">${L(state, 'سُلّم 11:34 م', 'Delivered 11:34 PM')}</div></div>${money(state, '45.00')}</div>
    <div style="height:1px;background:var(--border)"></div>
    <div class="bill-row"><span class="muted">${L(state, 'الإجمالي الفرعي', 'Subtotal')}</span>${money(state, '330.00')}</div>
    <div class="bill-row"><span class="muted">${L(state, 'المدفوع مقدماً', 'Paid upfront')}</span>${money(state, '0.00')}</div>
    <div class="due-box">
      <div><div style="font-size:12px;font-weight:700">${L(state, 'المتبقي للدفع', 'Balance due')}</div><div class="bill-sub">${L(state, 'لا يوجد خصم مطبّق', 'No discount applied')}</div></div>
      ${money(state, '330.00')}
    </div>
  </div>
  <div class="sheet-panel">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap">
      <div class="section-hdr">${ico('tag', 'ico-sm')}<span class="section-title" style="font-size:13px">${L(state, 'خصم يدوي', 'Manual discount')}</span></div>
      <span class="tag warn sq">${ico('shield', 'ico-xs')}${L(state, 'حد الكاشير 10% · 33.00 ج.م', 'Cashier cap 10% · 33.00 EGP')}</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr auto;gap:8px">
      <div class="input-box"><span class="muted">${cur(state)}</span><span class="num" style="font-weight:700">0.00</span></div>
      <div class="seg"><button class="seg-btn active">${cur(state)}</button><button class="seg-btn">%</button></div>
    </div>
    <div class="input-box"><span class="subtle">${L(state, 'سبب الخصم (إلزامي لسجل التدقيق)...', 'Discount reason (required for audit log)...')}</span></div>
  </div>
  <div class="sheet-panel">
    <div style="display:flex;align-items:center;justify-content:space-between">
      <div class="section-hdr">${ico('wallet', 'ico-sm')}<span class="section-title" style="font-size:13px">${L(state, 'طريقة التحصيل', 'Collection method')}</span></div>
      <span class="tag ok sq">${ico('check', 'ico-xs')}${L(state, 'وردية مفتوحة', 'Shift open')}</span>
    </div>
    <div class="pay-opts">
      <div class="pay-opt selected">
        <span class="radio-dot"></span>
        <div><div style="font-size:12.5px;font-weight:700">${L(state, 'نقد كامل', 'Full cash')}</div><div class="bill-sub">${L(state, '330.00 ج.م نقداً', '330.00 EGP in cash')}</div></div>
      </div>
      <div class="pay-opt disabled">
        <span class="radio-dot"></span>
        <div><div style="font-size:12.5px;font-weight:700">${L(state, 'نقد جزئي', 'Partial cash')}</div><div class="bill-sub">${L(state, 'غير متاح حالياً', 'Unavailable')}</div></div>
      </div>
    </div>
    <div class="reason-line">${ico('lock', 'ico-xs')}${L(state, 'النقد الجزئي معطّل حتى يُعتمد عقد التسوية الجزئية من الخادم.', 'Partial cash disabled until server partial-settlement contract is confirmed.')}</div>
    <div class="bill-row" style="padding-top:4px;border-top:1px solid var(--border)"><span class="muted">${L(state, 'تُسجّل الحركة على', 'Posted to shift')}</span><span style="font-weight:600;font-size:12px">${L(state, 'وردية أحمد محمود · 8:12 م', 'Ahmed Mahmoud · 8:12 PM')}</span></div>
  </div>`;
}

function screen04Checkout(state) {
  const headAndCtx = `<div class="sheet-head">
    <div>
      <div class="sheet-eyebrow">${L(state, 'تحصيل نقدي · وردية أحمد محمود المفتوحة', 'Cash checkout · Ahmed Mahmoud active shift')}</div>
      <div class="sheet-title">${L(state, 'غرفة 3 — PlayStation 5 · كريم السيد', 'Room 3 — PlayStation 5 · Karim El Sayed')}</div>
      <div class="sheet-code">#BK-261221-0087 · 10:00 PM – 12:00 AM</div>
    </div>
    <button class="tb-icon">${ico('x', 'ico-sm')}</button>
  </div>
  <div class="sheet-ctx">
    <div style="display:flex;align-items:center;gap:8px">
      <div class="avatar sm">${L(state, 'كس', 'KS')}</div>
      <div><div style="font-size:12.5px;font-weight:700">${L(state, 'كريم السيد', 'Karim El Sayed')}</div><div class="bill-sub num">01023456789 · 2p</div></div>
    </div>
    <div class="stepper">
      <span class="step-chip done">${ico('check', 'ico-xs')}${L(state, 'إنهاء الجلسة', 'End session')}</span>
      <span class="subtle">→</span>
      <span class="step-chip now">${L(state, '2 التحصيل', '2 Collect')}</span>
    </div>
  </div>
  <div class="tabs-bar">
    <span class="tab-item active">${L(state, 'الحساب والتحصيل', 'Bill & Collect')}</span>
    <span class="tab-item">${L(state, 'بيانات الحجز', 'Booking')}</span>
    <span class="tab-item">${L(state, 'الإيصال والتحويل', 'Receipt')}</span>
    <span class="tab-item">${L(state, 'سجل العملية', 'Audit log')}</span>
  </div>`;

  const footer = `<div class="sheet-foot">
    <div style="display:flex;gap:8px">
      <button class="btn primary lg full">${ico('cash', 'ico-sm')}${L(state, 'تأكيد تحصيل 330.00 ج.م', 'Confirm collect 330.00 EGP')}</button>
      <button class="btn lg" style="flex:0 0 46px;padding:0">${ico('printer', 'ico-sm')}</button>
    </div>
    <div class="foot-row">
      <span class="reason-line">${ico('shield', 'ico-xs')}${L(state, 'المبلغ النهائي يحسبه الخادم', 'Server calculates final total')}</span>
      <button class="btn sm danger-link">${L(state, 'إلغاء الحجز', 'Cancel booking')}</button>
    </div>
  </div>`;

  if (state.vp === '1440') {
    const sheetOverlay = `<div class="sheet-backdrop">
      <div class="checkout-sheet">${headAndCtx}<div class="sheet-body">${checkoutPanels(state)}</div>${footer}</div>
    </div>`;
    return screen02LiveOps(state, { activeId: '04-checkout', overlay: sheetOverlay });
  }
  if (state.vp === '1024') {
    const body = `<div class="page-body">
      <div class="card" style="padding:0;overflow:hidden">${headAndCtx}</div>
      <div class="co-workspace">
        <div style="display:flex;flex-direction:column;gap:12px">${checkoutPanels(state)}</div>
        <div class="card" style="display:flex;flex-direction:column;gap:12px">
          <div class="section-title">${L(state, 'ملخص التحصيل النهائي', 'Final collection summary')}</div>
          <div class="due-box"><span>${L(state, 'المستحق', 'Due')}</span>${money(state, '330.00')}</div>
          <div class="reason-line">${ico('lock', 'ico-xs')}${L(state, 'الصندوق المتوقع مخفي (إغلاق أعمى)', 'Expected drawer hidden (blind close)')}</div>
          <button class="btn primary lg full">${ico('cash', 'ico-sm')}${L(state, 'تأكيد التحصيل', 'Confirm collect')}</button>
          <button class="btn sm full">${ico('printer', 'ico-sm')}${L(state, 'طباعة الإيصال', 'Print receipt')}</button>
          <button class="btn sm danger-link full">${L(state, 'إلغاء الحجز', 'Cancel booking')}</button>
        </div>
      </div>
    </div>`;
    return withShell(state, { isSuper: false, activeId: '04-checkout', titleAr: 'التحصيل وإدارة الحجز', titleEn: 'Booking & Checkout', subAr: '#BK-261221-0087', subEn: '#BK-261221-0087' }, body);
  }
  const mBody = `<div style="display:flex;flex-direction:column;flex:1">
    <div style="background:var(--surface);border-bottom:1px solid var(--border)">${headAndCtx}</div>
    <div class="page-body">${checkoutPanels(state)}</div>
    ${footer}
  </div>`;
  return withShell(state, { isSuper: false, activeId: '04-checkout', titleAr: 'التحصيل', titleEn: 'Checkout', subAr: '#BK-261221-0087', subEn: '#BK-261221-0087' }, mBody);
}

/* ── Screen 05: Super Admin Platform Overview ──────────────────────────── */
function screen05SuperOverview(state) {
  const kpis = [
    { lAr: 'إجمالي الصالات', lEn: 'Total lounges', v: '<span class="num">45</span>', i: 'building', d: '+4', dCls: 'ok', fAr: '38 نشطة · 4 مراجعة · 3 موقوفة', fEn: '38 active · 4 review · 3 paused' },
    { lAr: 'المستخدمون النشطون', lEn: 'Active users', v: '<span class="num">18,420</span>', i: 'users', d: '+11.8%', dCls: 'ok', fAr: 'آخر 30 يوم', fEn: 'Last 30 days' },
    { lAr: 'حجوزات الشهر', lEn: 'Monthly bookings', v: '<span class="num">6,184</span>', i: 'calendar', d: '+8.4%', dCls: 'ok', fAr: 'معدل إتمام 91%', fEn: '91% completion rate' },
    { lAr: 'قيمة الحجوزات (GMV)', lEn: 'Platform GMV', v: money(state, '842,600'), i: 'wallet', d: '10% Fee', dCls: '', fAr: 'عمولة غير محصّلة بعد', fEn: 'Commission accrued' },
  ];
  const chart = barChartSvg(
    state.lang === 'en' ? ['Jul','Aug','Sep','Oct','Nov','Dec'] : ['يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'],
    [410000, 495000, 560000, 640000, 778000, 842600]
  );
  const donut = donutChartSvg([
    { v: 38, c: 'var(--success)' },
    { v: 4, c: 'var(--warning-dot)' },
    { v: 3, c: 'var(--danger)' },
  ], '45', L(state, 'صالة', 'Lounges'));

  const body = `<div class="page-body">
    <div class="toolbar">
      <div class="seg">
        <button class="seg-btn">${L(state, 'اليوم', 'Day')}</button>
        <button class="seg-btn">${L(state, 'أسبوع', 'Week')}</button>
        <button class="seg-btn active">${L(state, 'شهر', 'Month')}</button>
        <button class="seg-btn">${L(state, 'سنة', 'Year')}</button>
      </div>
      <div class="toolbar-spacer"></div>
      <button class="btn sm">${ico('download', 'ico-sm')}${L(state, 'تصدير ملخص', 'Export summary')}</button>
      <button class="btn sm primary">${ico('plus', 'ico-sm')}${L(state, 'إضافة صالة', 'Add lounge')}</button>
    </div>
    <div class="kpi-grid-4">
      ${kpis.map(k => `<div class="kpi-card">
        <div class="kpi-top"><span class="kpi-lbl">${L(state, k.lAr, k.lEn)}</span><span class="kpi-ico">${ico(k.i, 'ico-sm')}</span></div>
        <div class="kpi-val">${k.v}</div>
        <div class="kpi-foot"><span>${L(state, k.fAr, k.fEn)}</span><span class="delta ${k.dCls}">${k.d}</span></div>
      </div>`).join('')}
    </div>
    <div class="split-main">
      <div class="card">
        <div class="toolbar" style="margin-bottom:10px">
          <div class="section-hdr"><span class="section-bar"></span><h2 class="section-title">${L(state, 'نمو قيمة الحجوزات على المنصة', 'Platform GMV Trend')}</h2></div>
        </div>
        ${chart}
      </div>
      <div class="card" style="display:flex;flex-direction:column;gap:12px">
        <div class="section-hdr"><span class="section-bar warn"></span><h2 class="section-title">${L(state, 'حالة الصالات وطلبات التوثيق', 'Lounge Status & KYC')}</h2></div>
        <div style="display:flex;align-items:center;gap:18px;flex-wrap:wrap;justify-content:center">
          ${donut}
          <div style="display:flex;flex-direction:column;gap:8px;min-width:130px">
            <div style="display:flex;justify-content:space-between;gap:12px;font-size:12.5px"><span><span class="dot ok"></span> ${L(state, 'نشط وموثّق', 'Active')}</span><strong class="num">38</strong></div>
            <div style="display:flex;justify-content:space-between;gap:12px;font-size:12.5px"><span><span class="dot warn"></span> ${L(state, 'مراجعة KYC', 'KYC review')}</span><strong class="num">4</strong></div>
            <div style="display:flex;justify-content:space-between;gap:12px;font-size:12.5px"><span><span class="dot bad"></span> ${L(state, 'موقوف مؤقتاً', 'Suspended')}</span><strong class="num">3</strong></div>
          </div>
        </div>
      </div>
    </div>
    <div class="split-main">
      <div class="card" style="padding:0;overflow:hidden">
        <div class="toolbar" style="padding:14px 16px;border-bottom:1px solid var(--border)">
          <div class="section-hdr"><span class="section-bar ok"></span><h2 class="section-title">${L(state, 'أعلى الصالات أداءً', 'Top Performing Lounges')}</h2></div>
        </div>
        <div class="tbl-scroll">
          <table class="k-table">
            <thead><tr><th>${L(state, 'الصالة', 'Lounge')}</th><th>${L(state, 'المحطات', 'Stations')}</th><th class="num-col">${L(state, 'GMV', 'GMV')}</th><th class="num-col">${L(state, 'العمولة', 'Fee')}</th><th>${L(state, 'الحالة', 'Status')}</th></tr></thead>
            <tbody>
              ${DATA.superLounges.map(l => `<tr>
                <td><div style="font-weight:700">${L(state, l.nameAr, l.nameEn)}</div><div class="bill-sub">${L(state, l.cityAr, l.cityEn)}</div></td>
                <td class="num">${l.stations}</td>
                <td class="num-col">${money(state, l.gmv)}</td>
                <td class="num-col">${money(state, l.comm)}</td>
                <td><span class="tag ${l.cls}">${L(state, l.statusAr, l.statusEn)}</span></td>
              </tr>`).join('')}
            </tbody>
          </table>
        </div>
      </div>
      <div class="card">
        <div class="toolbar" style="margin-bottom:12px">
          <div class="section-hdr"><span class="section-bar warn"></span><h2 class="section-title">${L(state, 'مراجعات KYC المعلقة', 'Pending KYC Reviews')}</h2><span class="count-bubble">7</span></div>
          <div class="toolbar-spacer"></div>
          <button class="btn sm soft">${L(state, 'عرض الكل', 'View all')}</button>
        </div>
        <div class="feed-list">
          ${DATA.kycQueue.map(k => `<div class="feed-row" style="align-items:center">
            <div style="min-width:0;flex:1">
              <div class="feed-title ellip">${L(state, k.nameAr, k.nameEn)}</div>
              <div class="feed-sub">${L(state, k.metaAr, k.metaEn)}</div>
            </div>
            <span class="tag ${k.cls} sq num">${k.docs}</span>
            <button class="btn sm">${L(state, 'فحص', 'Inspect')}</button>
          </div>`).join('')}
        </div>
      </div>
    </div>
  </div>`;
  return withShell(state, {
    isSuper: true, activeId: '05-super-overview',
    titleAr: 'نظرة عامة على المنصة', titleEn: 'Platform Overview',
    subAr: L(state, 'ديسمبر 2026 · مراقبة الشبكة والتوثيق والإيرادات', 'Dec 2026 · Network health, KYC & revenue'),
    subEn: 'Dec 2026 · Network health, KYC & revenue',
  }, body);
}

/* ── Screen 06: Login (Split-Pane SaaS Auth) ───────────────────────────── */
function screen06Login(state) {
  return `<div class="auth-split">
    <section class="auth-brand-pane">
      <div class="auth-grid-bg"></div>
      <div class="brand-row" style="padding:0;position:relative;z-index:1">
        <div class="brand-mark" style="width:40px;height:40px;font-size:19px">K</div>
        <div class="brand-text">
          <div class="brand-wordmark" style="color:#f8fafc;font-size:19px">KAZMO</div>
          <div class="brand-sub" style="color:#94a3b8">${L(state, 'نظام إدارة صالات الألعاب', 'Gaming Lounge Operating System')}</div>
        </div>
      </div>
      <div style="position:relative;z-index:1;max-width:440px">
        <h1 style="font-size:32px;font-weight:700;line-height:1.25;margin:0 0 12px;color:#f8fafc">${L(state, 'تحكّم كامل في كل محطة، وردية، وفاتورة.', 'Complete control over every station, shift, and bill.')}</h1>
        <p style="font-size:14.5px;color:#94a3b8;margin:0 0 24px">${L(state, 'مصمم للكاشير السريع في أوقات الذروة ولمالك الصالة الذي يحتاج أرقاماً موثّقة لا تخميناً.', 'Built for fast peak-hour cashiers and owners who rely on server-verified numbers.')}</p>
        <div class="auth-pillars">
          <div class="auth-pillar"><span class="kpi-ico" style="background:rgba(98,101,241,0.16);border-color:rgba(129,140,248,0.35);color:#a5b4fc">${ico('pulse', 'ico-sm')}</span><div><div style="font-weight:700;font-size:13px">${L(state, 'عمليات حية ومؤقتات ثابتة', 'Live station board & zero-jitter timers')}</div><div style="font-size:12px;color:#94a3b8">${L(state, 'متابعة PlayStation وPC والبلياردو من شاشة واحدة', 'Track PS5, PC, and Billiards in one view')}</div></div></div>
          <div class="auth-pillar"><span class="kpi-ico" style="background:rgba(52,211,153,0.14);border-color:rgba(52,211,153,0.3);color:#6ee7b7">${ico('lock', 'ico-sm')}</span><div><div style="font-weight:700;font-size:13px">${L(state, 'إغلاق وردية أعمى ومحاسبة دقيقة', 'Blind shift close & verified ledgers')}</div><div style="font-size:12px;color:#94a3b8">${L(state, 'فصل صريح بين النقد والتحويلات المعلقة', 'Clear separation between cash and pending transfers')}</div></div></div>
        </div>
      </div>
      <div style="position:relative;z-index:1;display:flex;justify-content:space-between;font-size:12px;color:#64748b">
        <span>© 2026 KAZMO</span>
        <span class="mono">Cairo · EGP</span>
      </div>
    </section>
    <section class="auth-form-pane">
      <div class="auth-top-tools">
        <span style="display:inline-flex;align-items:center;gap:6px"><button class="btn sm">${ico('globe', 'ico-xs')}${L(state, 'English', 'العربية')}</button></span>
        <button class="tb-icon" style="width:32px;height:32px;flex-basis:32px">${ico(state.theme === 'dark' ? 'sun' : 'moon', 'ico-xs')}</button>
      </div>
      ${state.vp === '390' ? `<div class="brand-row" style="margin-bottom:18px;padding:0">
        <div class="brand-mark">K</div>
        <div class="brand-text"><div class="brand-wordmark">KAZMO</div><div class="brand-sub">${L(state, 'لوحة تشغيل الصالة', 'Venue Operations')}</div></div>
      </div>` : ''}
      <div class="auth-card">
        <div>
          <h2 style="font-size:21px;font-weight:700;margin:0 0 4px">${L(state, 'تسجيل الدخول إلى لوحة التحكم', 'Sign in to dashboard')}</h2>
          <p style="font-size:13px;color:var(--ink-2);margin:0">${L(state, 'أدخل بيانات حسابك للوصول إلى صلاحيات الفرع أو المنصة.', 'Enter your credentials to access your branch or platform.')}</p>
        </div>
        <div style="display:flex;flex-direction:column;gap:6px">
          <label style="font-size:12.5px;font-weight:600">${L(state, 'البريد الإلكتروني', 'Email address')}</label>
          <div class="input-box lg">${ico('mail', 'ico-sm subtle')}<span class="num" style="color:var(--ink)">owner@kazmo-maadi.eg</span></div>
        </div>
        <div style="display:flex;flex-direction:column;gap:6px">
          <div style="display:flex;justify-content:space-between;align-items:center">
            <label style="font-size:12.5px;font-weight:600">${L(state, 'كلمة المرور', 'Password')}</label>
            <span style="font-size:12px;font-weight:600;color:var(--accent-ink);cursor:pointer">${L(state, 'نسيت كلمة المرور؟', 'Forgot password?')}</span>
          </div>
          <div class="input-box lg">${ico('lock', 'ico-sm subtle')}<span class="num" style="flex:1">••••••••••</span>${ico('eye', 'ico-sm subtle')}</div>
        </div>
        <button class="btn primary lg full">${L(state, 'دخول إلى اللوحة', 'Sign in')}</button>
        <div class="alert-banner" style="padding:9px 11px;font-size:11.5px">
          ${ico('shield', 'ico-sm')}
          <span>${L(state, 'تُتحقق الصلاحيات ونطاق الفرع تلقائياً من الخادم عند الدخول.', 'Permissions and branch scope are verified server-side on sign-in.')}</span>
        </div>
      </div>
    </section>
  </div>`;
}

/* ── Screen 07: Staff Management ───────────────────────────────────────── */
function screen07Staff(state) {
  const isMob = state.vp === '390';
  const kpis = [
    { lAr: 'إجمالي الفريق', lEn: 'Total staff', v: '5', i: 'users', fAr: '1 مدير · 2 كاشير', fEn: '1 manager · 2 cashiers' },
    { lAr: 'مناوبون الآن', lEn: 'On shift now', v: '2', i: 'pulse', fAr: 'وردية مسائية نشطة', fEn: 'Evening shift active' },
    { lAr: 'أدوار مخصصة', lEn: 'Custom overrides', v: '3', i: 'shield', fAr: 'محددة من المالك فقط', fEn: 'Owner-controlled' },
    { lAr: 'دعوات معلّقة', lEn: 'Pending invites', v: '0', i: 'mail', fAr: 'كل الحسابات مفعّلة', fEn: 'All accounts active' },
  ];
  const tableHtml = `<div class="table-wrap"><div class="tbl-scroll"><table class="k-table">
    <thead><tr>
      <th>${L(state, 'الموظف', 'Staff member')}</th>
      <th>${L(state, 'الدور', 'Role')}</th>
      <th>${L(state, 'حالة الوردية', 'Shift status')}</th>
      <th>${L(state, 'أبرز الصلاحيات', 'Key permissions')}</th>
      <th>${L(state, 'آخر نشاط', 'Last active')}</th>
      <th class="act-col">${L(state, 'الإجراءات', 'Actions')}</th>
    </tr></thead>
    <tbody>
      ${DATA.staff.map(s => `<tr>
        <td>
          <div style="display:flex;align-items:center;gap:10px">
            <div class="avatar sm">${L(state, s.initAr, s.initEn)}</div>
            <div><div style="font-weight:700">${L(state, s.nameAr, s.nameEn)}</div><div class="bill-sub num">${s.email}</div></div>
          </div>
        </td>
        <td><span class="tag ${s.roleCls || ''}">${L(state, s.roleAr, s.roleEn)}</span></td>
        <td><span class="tag ${s.shiftCls || ''}"><span class="dot ${s.shiftCls || 'muted'}"></span>${L(state, s.shiftAr, s.shiftEn)}</span></td>
        <td><div style="display:flex;gap:4px;flex-wrap:wrap">${(state.lang === 'en' ? s.permsEn : s.permsAr).map(p => `<span class="tag sq">${p}</span>`).join('')}</div></td>
        <td class="muted">${L(state, s.activeAr, s.active)}</td>
        <td class="act-col"><button class="btn sm">${ico('shield', 'ico-xs')}${L(state, 'الصلاحيات', 'Permissions')}</button></td>
      </tr>`).join('')}
    </tbody>
  </table></div></div>`;

  const mobCards = `<div class="m-card-list">
    ${DATA.staff.map(s => `<div class="m-record">
      <div class="m-rec-head">
        <div style="display:flex;gap:10px;align-items:center">
          <div class="avatar sm">${L(state, s.initAr, s.initEn)}</div>
          <div><div style="font-weight:700;font-size:13.5px">${L(state, s.nameAr, s.nameEn)}</div><div class="bill-sub num">${s.email}</div></div>
        </div>
        <span class="tag ${s.roleCls || ''}">${L(state, s.roleAr, s.roleEn)}</span>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center">
        <span class="tag ${s.shiftCls || ''} sq"><span class="dot ${s.shiftCls || 'muted'}"></span>${L(state, s.shiftAr, s.shiftEn)}</span>
        <span class="bill-sub">${L(state, s.activeAr, s.active)}</span>
      </div>
      <div style="display:flex;gap:4px;flex-wrap:wrap">${(state.lang === 'en' ? s.permsEn : s.permsAr).map(p => `<span class="tag sq">${p}</span>`).join('')}</div>
      <button class="btn sm soft full">${ico('shield', 'ico-xs')}${L(state, 'إدارة الصلاحيات', 'Manage permissions')}</button>
    </div>`).join('')}
  </div>`;

  const body = `<div class="page-body">
    <div class="kpi-grid-4">
      ${kpis.map(k => `<div class="kpi-card">
        <div class="kpi-top"><span class="kpi-lbl">${L(state, k.lAr, k.lEn)}</span><span class="kpi-ico">${ico(k.i, 'ico-sm')}</span></div>
        <div class="kpi-val num">${k.v}</div>
        <div class="kpi-foot"><span>${L(state, k.fAr, k.fEn)}</span></div>
      </div>`).join('')}
    </div>
    <div class="alert-banner">
      ${ico('lock', 'ico-sm')}
      <span>${L(state, 'صلاحيات الموظفين الحساسة (الخصومات، الاسترداد، رؤية الصندوق) يتحكم فيها مالك الصالة وتُسجّل في سجل التدقيق.', 'Sensitive permissions (discounts, refunds, drawer visibility) are owner-controlled and audited on the server.')}</span>
    </div>
    <div class="toolbar">
      <div class="search-box" style="width:${isMob ? '100%' : '260px'}">${ico('search', 'ico-sm')}<span>${L(state, 'ابحث بالاسم أو البريد...', 'Search name or email...')}</span></div>
      <span class="pill active">${L(state, 'الكل', 'All')} <span class="p-cnt">5</span></span>
      <span class="pill">${L(state, 'كاشير', 'Cashier')} <span class="p-cnt">2</span></span>
      <span class="pill">${L(state, 'مناوبون', 'On shift')} <span class="p-cnt">2</span></span>
      <div class="toolbar-spacer"></div>
      <button class="btn primary ${isMob ? 'full' : 'sm'}">${ico('plus', 'ico-sm')}${L(state, 'إضافة موظف جديد', 'Add staff member')}</button>
    </div>
    ${isMob ? mobCards : tableHtml}
  </div>`;
  return withShell(state, {
    isSuper: false, activeId: '07-staff',
    titleAr: 'الموظفون والصلاحيات', titleEn: 'Staff & Permissions',
    subAr: L(state, 'إدارة فريق العمل وحدود الصلاحيات لكل فرع', 'Manage team roles and per-employee permissions'),
    subEn: 'Manage team roles and per-employee permissions',
  }, body);
}

/* ── Screen 08: Financial Reports ──────────────────────────────────────── */
function screen08Reports(state) {
  const isMob = state.vp === '390';
  const kpis = [
    { lAr: 'إجمالي قيمة الحجوزات', lEn: 'Gross booked value', v: money(state, '184,920.00'), i: 'receipt', d: '+12.4%', dCls: 'ok', fAr: 'قيمة عقود (ليس نقداً)', fEn: 'Booked (not cash)' },
    { lAr: 'المحصّل الفعلي (موثق)', lEn: 'Verified collections', v: money(state, '169,480.00'), i: 'wallet', d: '91.6%', dCls: 'ok', fAr: 'نقد + تحويلات مؤكدة', fEn: 'Cash + verified' },
    { lAr: 'مبالغ مستردة', lEn: 'Refunds issued', v: money(state, '2,140.00'), i: 'swap', d: '1.2%', dCls: '', fAr: 'حركات استرداد موثّقة', fEn: 'Recorded reversals' },
    { lAr: 'تحويلات معلّقة', lEn: 'Pending transfers', v: money(state, '1,860.00'), i: 'clock', d: '7 tx', dCls: '', fAr: 'خارج درج النقد', fEn: 'Outside cash drawer' },
  ];
  const chart = barChartSvg(
    state.lang === 'en' ? ['W1','W2','W3','W4'] : ['أسبوع 1','أسبوع 2','أسبوع 3','أسبوع 4'],
    [39200, 44800, 48100, 52820],
    [36400, 41200, 44100, 47780]
  );
  const donut = donutChartSvg([
    { v: 64, c: 'var(--accent)' },
    { v: 26, c: 'var(--success)' },
    { v: 10, c: 'var(--warning-dot)' },
  ], '169k', cur(state));

  const tableHtml = `<div class="table-wrap">
    <div class="toolbar" style="padding:12px 16px;border-bottom:1px solid var(--border)">
      <div class="section-hdr"><span class="section-bar"></span><h2 class="section-title">${L(state, 'دفتر المعاملات والحجوزات', 'Transaction & Booking Ledger')}</h2><span class="count-bubble">142</span></div>
      <div class="toolbar-spacer"></div>
      <span class="tag sq">${L(state, 'حالة الحجز منفصلة عن الدفع', 'Booking & payment status separated')}</span>
    </div>
    <div class="tbl-scroll">
      <table class="k-table">
        <thead><tr>
          <th>${L(state, 'رقم الحجز', 'Booking ID')}</th>
          <th>${L(state, 'الغرفة والعميل', 'Room & Guest')}</th>
          <th>${L(state, 'الطريقة', 'Method')}</th>
          <th>${L(state, 'حالة الحجز', 'Booking')}</th>
          <th>${L(state, 'حالة الدفع', 'Payment')}</th>
          <th class="num-col">${L(state, 'المبلغ', 'Amount')}</th>
        </tr></thead>
        <tbody>
          ${DATA.transactions.map(t => `<tr>
            <td><div class="mono" style="font-weight:700;font-size:12px">${t.id}</div><div class="bill-sub num">${t.date}</div></td>
            <td><div style="font-weight:700">${L(state, t.roomAr, t.roomEn)}</div><div class="bill-sub">${L(state, t.custAr, t.custEn)}</div></td>
            <td>${L(state, t.methodAr, t.methodEn)}</td>
            <td><span class="tag ${t.bookCls} sq">${L(state, t.bookAr, t.bookEn)}</span></td>
            <td><span class="tag ${t.payCls}"><span class="dot ${t.payCls}"></span>${L(state, t.payAr, t.payEn)}</span></td>
            <td class="num-col">${money(state, t.amount)}</td>
          </tr>`).join('')}
        </tbody>
      </table>
    </div>
  </div>`;

  const mobCards = `<div class="m-card-list">
    ${DATA.transactions.map(t => `<div class="m-record">
      <div class="m-rec-head">
        <div><div class="mono" style="font-weight:700;font-size:12px">${t.id}</div><div style="font-size:13px;font-weight:700">${L(state, t.roomAr, t.roomEn)}</div></div>
        ${money(state, t.amount)}
      </div>
      <div style="display:flex;justify-content:space-between;font-size:11.5px;color:var(--ink-2)"><span>${L(state, t.custAr, t.custEn)}</span><span>${L(state, t.methodAr, t.methodEn)}</span></div>
      <div style="display:flex;gap:6px"><span class="tag ${t.bookCls} sq">${L(state, t.bookAr, t.bookEn)}</span><span class="tag ${t.payCls} sq">${L(state, t.payAr, t.payEn)}</span></div>
    </div>`).join('')}
  </div>`;

  const body = `<div class="page-body">
    <div class="toolbar">
      <button class="btn sm">${ico('calendar', 'ico-xs')}${L(state, 'ديسمبر 2026', 'December 2026')}${ico('chevDown', 'ico-xs subtle')}</button>
      <span class="pill active">${L(state, 'الكل', 'All')}</span>
      <span class="pill">${L(state, 'نقدي', 'Cash')}</span>
      <span class="pill">${L(state, 'تحويلات', 'Transfers')}</span>
      <span class="pill">${L(state, 'مسترد', 'Refunded')}</span>
      <div class="toolbar-spacer"></div>
      <button class="btn sm">${ico('printer', 'ico-xs')}${L(state, 'طباعة', 'Print')}</button>
      <button class="btn sm primary">${ico('download', 'ico-xs')}${L(state, 'تصدير CSV', 'Export CSV')}</button>
    </div>
    <div class="kpi-grid-4">
      ${kpis.map(k => `<div class="kpi-card">
        <div class="kpi-top"><span class="kpi-lbl">${L(state, k.lAr, k.lEn)}</span><span class="kpi-ico">${ico(k.i, 'ico-sm')}</span></div>
        <div class="kpi-val">${k.v}</div>
        <div class="kpi-foot"><span>${L(state, k.fAr, k.fEn)}</span><span class="delta ${k.dCls}">${k.d}</span></div>
      </div>`).join('')}
    </div>
    <div class="split-main">
      <div class="card">
        <div class="toolbar" style="margin-bottom:10px">
          <div class="section-hdr"><span class="section-bar"></span><h2 class="section-title">${L(state, 'المقارنة الأسبوعية (قيمة الحجوزات vs المحصل)', 'Weekly Booked vs Verified')}</h2></div>
        </div>
        ${chart}
      </div>
      <div class="card" style="display:flex;flex-direction:column;gap:12px">
        <div class="section-hdr"><span class="section-bar ok"></span><h2 class="section-title">${L(state, 'توزيع طرق التحصيل', 'Payment Method Mix')}</h2></div>
        <div style="display:flex;align-items:center;gap:18px;flex-wrap:wrap;justify-content:center">
          ${donut}
          <div style="display:flex;flex-direction:column;gap:8px;min-width:130px;font-size:12.5px">
            <div style="display:flex;justify-content:space-between;gap:12px"><span><span class="dot acc"></span> ${L(state, 'نقدي بالدرج', 'Cash')}</span><strong class="num">64%</strong></div>
            <div style="display:flex;justify-content:space-between;gap:12px"><span><span class="dot ok"></span> ${L(state, 'إنستاباي', 'InstaPay')}</span><strong class="num">26%</strong></div>
            <div style="display:flex;justify-content:space-between;gap:12px"><span><span class="dot warn"></span> ${L(state, 'محافظ إلكترونية', 'E-wallet')}</span><strong class="num">10%</strong></div>
          </div>
        </div>
      </div>
    </div>
    ${isMob ? mobCards : tableHtml}
  </div>`;
  return withShell(state, {
    isSuper: false, activeId: '08-reports',
    titleAr: 'التقارير المالية', titleEn: 'Financial Reports',
    subAr: L(state, 'ديسمبر 2026 · أرقام موثّقة من الخادم فقط', 'Dec 2026 · Server-verified figures only'),
    subEn: 'Dec 2026 · Server-verified figures only',
  }, body);
}

const SCREEN_REGISTRY = [
  { id: '01-overview', label: '01 · Lounge Overview', render: screen01Overview },
  { id: '02-live-ops', label: '02 · Live Operations', render: screen02LiveOps },
  { id: '03-rooms', label: '03 · Room Management', render: screen03Rooms },
  { id: '04-checkout', label: '04 · Booking & Checkout', render: screen04Checkout },
  { id: '05-super-overview', label: '05 · Super Admin Overview', render: screen05SuperOverview },
  { id: '06-login', label: '06 · Login', render: screen06Login },
  { id: '07-staff', label: '07 · Staff Management', render: screen07Staff },
  { id: '08-reports', label: '08 · Financial Reports', render: screen08Reports },
];
