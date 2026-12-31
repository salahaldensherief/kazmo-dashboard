# KAZMO Dashboard — Design Decisions (hand-back #1)

**Status:** awaiting approval. Nothing in Flutter has been touched.
**Source of truth:** `Playspot_dashboard` @ `dev` (`95d2dfec`, 2026-12-07) — read-only snapshot in `.reference/dev/`.
**Design language:** *The Counter Instrument*.
**Rendered surfaces:** live operations (`الوردية`) and checkout (`التحصيل`), 1440×900, 1024×768, 390×844, Arabic RTL, Latin digits, EGP.

| File | What it is |
| --- | --- |
| `screens/styles.css` | Tokens + every component on both screens (one stylesheet, no framework) |
| `screens/live-ops.html` → `img/live-ops-{1440,1024,390}.png` | Live operations — the shift screen the cashier lives on |
| `screens/checkout.html` → `img/checkout-{1440,1024,390}.png` | Checkout — bill, manual discount, payment, footer |
| `render.js` | Playwright render (Chrome, 2× scale) |

Both screens share one scenario so they can be read together: **Room 3 — PS5, كريم السيد, in progress 10:00 م – 12:00 ص, 240.00 + 45.00 (extra controller) + 45.00 (canteen) = 330.00 ج.م due**, cashier **أحمد محمود**, shift opened 8:12 م, blind close on.

---

## 1. Navigation

**One rule: the sidebar is the product, grouped by who the user is at that moment, and an item only exists if the permission behind its route exists.**

- **≥ 1200 — labelled sidebar, 236 px**, four groups plus a single overview item: `نظرة عامة` / `التشغيل` (الوردية, الغرف, المقصف والإضافات, التقييمات) / `المال` (الورديات, المستحقات, التقارير الشهرية, **قواعد التسعير**, سجل التدقيق) / `الإدارة` (الموظفون والصلاحيات, التسويق, البطولات, ملف الصالة) / `الدعم` (مركز المساعدة, الدعم, ملفي الشخصي). Branch switcher under the brand, user + role + logout pinned at the bottom. Items are filtered by the same permission keys the router guards already use — no new permission model.
- **1024–1199 — 64 px icon rail.** Same order, same filters; the active item gets an amber bar and count badges become corner dots. Hover shows the label. The service rail (332 px) does not fit next to the board, so it collapses into **two inbox buttons above the board**: `طلبات الخدمة 3` (amber) and `تحويلات بانتظار المراجعة 2` (sky) — the two things a cashier must not miss.
- **≤ 600 — no sidebar; 64 px bottom nav, four destinations:** `الوردية` (live ops, with attention count), `الطلبات` (requests + pending transfers, badge), `الصندوق` (the till: checkout for the selected session, shift cash), `المزيد` (a sheet with the full labelled list, same permission filters). A 20-item sidebar cannot be a hamburger on a phone in a loud room.

**The two misplaced screens**

| Screen | Today | Decision | Why |
| --- | --- | --- | --- |
| **قواعد التسعير** (`/lounge-admin/pricing`) | No nav entry; reachable only through help links | **Sidebar item under `المال`**, after التقارير الشهرية, guarded by the route's own rule (`pricing.manage` / `pricing_manage` / owner / superAdmin) | A screen that changes what customers are charged is a money screen, not a help article. Putting it under المال makes it findable by the people who own it and invisible to cashiers, without changing the guard. |
| **ورشة الكاشير دون اتصال** (`/lounge-admin/offline-cashier`) | A button inside live operations | **A persistent connection pill in the top bar** — `متصل` / `التشغيل المحلي` / `غير متصل` — that opens the workspace. The button inside live ops is removed. | It is a *state*, not a destination: the cashier needs to know the connection state on every screen, and the workspace is where that state is acted on. One entry point, always visible, never buried in a toolbar. |

Super admin keeps its 11-item sidebar and follows the same rail / bottom-nav rules. No route or dialog from the 33 + ~68 inventory is removed; anything the backend cannot serve stays on screen disabled with the reason written next to it (see §8).

---

## 2. Density

- **Base 14 px**, 1.5 line-height. Cards: 12–14 px padding, 12 px gaps, 12 px radius. Bill lines 41 px. Control heights: 34 (small) / 40 (default) / 46–48 (the one money action) / 44 minimum on phone.
- **Dense where the cashier scans, airy where they decide.** The board packs room, customer, timer, amount and two buttons into one 41 px-line card; the checkout gives the bill, the discount and the payment method their own panels with visible rules.
- **One scroll region per screen.** The board never scrolls sideways; the top bar and the shift strip stay put; the checkout footer never scrolls away.
- Timers and amounts never wrap, never truncate, never animate their width (tabular figures).

---

## 3. Type scale

- **Arabic UI: IBM Plex Sans Arabic** 400 / 500 / 600 / 700. **Every numeral that matters: IBM Plex Mono** 400–700 — timers, money, booking ids, phone numbers, counts — with `tnum`, LTR isolate, and negative tracking (−0.02 to −0.035 em). Tajawal and Orbitron from the current app are dropped for the dashboard: Tajawal's Latin figures are proportional (timers jitter) and Orbitron is a display face.
- Sizes (px): countdown **31** (29 tablet/phone, 27 in the 3-up grid) · amount due **25** (23 phone) · screen title 23 (21 / 19) · card title 15.5 · section title 13.5 · body 13 · meta 11.5–12 · micro 10.5 · nav 13.
- Arabic never gets letter-spacing. Money is always `330.00 ج.م` — Latin digits, two decimals, currency as a small suffix inside one non-breaking isolate, so bidi can never reorder it.

---

## 4. Colour roles

Surfaces are **warm graphite, never pure black**: canvas `#0c0f0d`, surface `#131714`, surface-2 `#191e1a`, surface-3 `#202721`, inset `#090c0a`. Ink `#f3f0e5` / `#b9bdb2` / `#8c9389`.

| Role | Colour | Means | Never means |
| --- | --- | --- | --- |
| **Amber** | `#f4b740` | *The next right action*: primary button, money due, needs attention, active nav | success, decoration |
| **Jade** | `#62d6a7` | paid, live, healthy, open shift | a call to action |
| **Coral** | `#ff6e5e` | overtime, deficit, danger, destructive | emphasis |
| **Sky** | `#82b9ff` | open-time sessions, transfers, awaiting review | money due |

Rules: **one filled button per screen** (amber, or coral for a confirm-destructive inside a dialog); destructive actions are never filled buttons next to a primary — cancel is a coral *text link* in the checkout footer; colour is never the only carrier of meaning (every tag has text + icon + colour); blind cash is **masked, not coloured** (`🔒 ••••••` + "إغلاق أعمى · يُكشف بعد الإغلاق").

---

## 5. Components to build (Flutter)

Replacing or wrapping the existing widgets; names are proposals for Block 1.

1. **AppShell** — `Sidebar` (labelled) / `IconRail` / `BottomNav` from one `NavigationItem` list + permission filter; `TopBar` with title, branch, clock, **ConnectionPill**, search, notifications, avatar. Replaces `DashboardSidebar` / `DashboardTopBar` / `DashboardContent`.
2. **ShiftStrip** — replaces `ShiftHeaderBanner`: open/closed state, cashier + start, uncollected amount, **masked expected cash when `financialsVisible == false`**, `تسجيل مصروف`, `إغلاق الوردية`. No active shift → mandatory-danger banner for cashiers (`فتح وردية جديدة`).
3. **StationCard** (attention / overtime / open-time / running / upcoming / free), **StationRow** (tablet & phone running list), **FreeTile**, **UpcomingCard**. Fed by `LiveSessionsOperationsGroups` unchanged.
4. **ServiceRail** — `RequestCard` (callStaff, canteen, extendSession with accept/reject) and `TransferRow`; the same widgets render inside the phone `الطلبات` destination and the tablet inbox sheet.
5. **CheckoutSheet** = `ContextBar` (customer + live timer) + `SheetTabs` + `BillPanel` + `DiscountPanel` + `PaymentPanel` + `SheetFooter`; the same four panels render in **CheckoutWorkspace** at 1024 and 390. Replaces the money half of `BookingDetailsDialog`; `بيانات الحجز`, `الإيصال والتحويل`, `سجل العملية` carry the rest of the dialog.
6. **MoneyText / TimerText / Tag / StatusBadge / SectionHeader / CountBadge / EmptyState / LockNote** — primitives, one implementation each.
7. **ConfirmDialog** — states the exact amount and the shift it lands on; typed reason for rejections (`سبب الرفض`), `تأكيد` is coral, never amber.
8. **DisabledControl + reason line** — a control the server or the permission cannot serve stays visible, disabled, with the reason in one line next to it.
9. **ShiftCloseSheet** — counted cash + notes only (never expected), then `HandoverSummary` (matched / deficit / surplus).
10. **DataTable** — shift history, reports, audit: sticky header, numeric columns right-aligned mono, phone → card list.

---

## 6. What changes at 1440 / 1024 / 390

Breakpoints are **1200 / 601**, not the repo's 1024 / 600: at 1024 a 236 px sidebar plus a 548 px sheet leaves 240 px of board, so 1024 is treated as tablet (icon rail + workspace) and the labelled sidebar starts at 1200. This is a client-side constant change only.

| | **1440** — laptop, primary | **1024** — tablet, often touch | **390** — phone, one hand |
| --- | --- | --- | --- |
| Shell | 236 px labelled sidebar | 64 px icon rail, corner badges | No sidebar, 64 px bottom nav |
| Live ops | Board + 332 px service rail; attention 2-up, running 3-up | Board only; attention 2-up; running as rows; two inbox buttons replace the rail | One column; 44 px buttons; filters scroll sideways; bottom nav |
| Shift strip | One row: id · uncollected · masked drawer · actions | Wraps: id row, then metrics + actions | Three rows: id, metrics, full-width action buttons |
| Checkout | 548 px sheet over the dimmed board; footer pinned inside the sheet | Own workspace: panels + 340 px sticky summary card with the confirm | One column; summary card folds into a sticky bottom bar |
| Dialogs | Centred modal 800–900 | Full-height side sheet | Bottom sheet with sticky footer |
| Tables | Full table | Scroll + pinned first columns | Card list |

At every width the order of information is the same: **room → state → time → money → action**.

---

## 7. When two of my ideas conflict

**Pick the option that makes the wrong action harder.** Applied: discount unit shown twice (segment + field prefix) instead of trusting a toggle; expected cash masked instead of dimmed; cancel demoted to a text link + confirm dialog; one filled amber button per screen; disabled controls stay visible with the reason rather than being hidden; the confirm button names the amount (`تأكيد تحصيل 330.00 ج.م`) and the shift the money lands on.

---

## 8. Server truth, and what the UI would need

The UI never computes the final amount. The bill shows the lines, labels the total **estimated** (`المعروض تقديري حتى يؤكده الخادم`), and the confirm calls `confirmCashPayment(bookingId, shiftId: activeShift.id)` → `checkout_booking_cash_atomic`. Blind close: when `financialsVisible == false` the expected cash is not rendered at all (`calculatedExpectedCash` is not used for display).

Written gaps — answers needed before the related block:

1. **Partial cash.** `paymentStatus: partial` and `balanceDueMinor` exist, and `checkout_booking_cash_atomic` takes `p_amount_minor`, so `نقد جزئي` is drawn as an option. The SQL for that RPC is **not in `supabase/migrations`** (only the client call is). Confirm that `p_amount_minor < due` is accepted and leaves a balance; if not, the option ships disabled with that reason.
2. **Finish-then-collect.** For an in-progress fixed session the dialog asks for `finish_and_bill_session` before `تأكيد الدفع نقداً`. Confirm whether `checkout_booking_cash_atomic` also closes the session, or the sheet must call finish first — the confirm button label depends on it.
3. **Discount cap is client-side only.** `isCashier && percent > 10` is a snackbar in the dialog. The UI shows the cap (`حدّك 10% · 33.00 ج.م`); **the RPC must enforce it** or a cashier can bypass the UI. No field tells the client the cap or the cap amount — it is derived from the displayed total.
4. **Locked amounts.** When `financialAmountsConfirmed == false` the sheet must show a locked state instead of numbers (built in Block 3, not in this render).
5. **Client bug found, no backend change needed.** `BookingDetailsDialog._isPercentage` is `final bool _isPercentage = false` and is never toggled, so the % discount path is unreachable today. The redesign replaces the toggle with the unit segment + prefix.
6. **Receipts.** Cash bookings have no receipt URL; printing uses the platform print dialog — there is no server print job and none is drawn.

---

## 9. Why this language and not another

Because the person using this screen is a part-time cashier at 1 a.m. with a queue at the counter and a phone in the other hand, the dashboard is built as an instrument panel rather than a page: a warm-graphite surface that is easy on the eyes under lounge lighting, a single amber that always means "this is the next action or the money you owe" so the eye finds the one button that matters without reading, jade and coral kept for the states the cashier must react to (paid or live versus overtime or deficit), and a monospaced numeral face for every timer and amount so the digits do not jitter as they count down and 330.00 can never be misread as 33.00. It borrows nothing from the customer app because the customer app is trying to sell a session while this is trying to close one: here the largest type is the countdown and the amount due, the next is the room, and everything that could move money without being understood — the expected cash in the drawer, a discount unit, a destructive cancel — is masked, labelled twice, or demoted to a text link. It should feel like the till at a good restaurant: quiet, warm, legible in one glance, and hard to use wrongly.

---

## 10. After approval — proposed blocks, one PR each

1. **B1 — Shell & navigation**: tokens, `AppShell`, sidebar / rail / bottom nav, top bar + connection pill, pricing entry, offline entry; no behaviour change.
2. **B2 — Live operations**: shift strip, station cards/rows, service rail, inbox buttons.
3. **B3 — Checkout**: sheet + workspace, bill, discount, payment, footer, locked and disabled states.
4. **B4 — Shifts**: close sheet, handover summary, history table.
5. **B5 — Secondary screens**: requests/canteen, rooms/extras, pricing, offline workspace, reports/audit, tables.

**To proceed I need:** approval of this record and the two screens, plus answers to gaps 1–2 (partial cash, finish-then-collect).
