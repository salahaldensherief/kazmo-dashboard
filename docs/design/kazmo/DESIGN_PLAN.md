# KAZMO Dashboard Redesign — Complete Design & Architecture Plan

> **Status:** Phase 0 (Audit) & Phase 1 (Visual Direction + 8 Representative Mockups) complete — **awaiting Owner visual approval & Codex review before any production code changes.**
> **Branch:** `feat/kazmo-dashboard-redesign` (HEAD: `42172034`)
> **Uncommitted working tree (preserved untouched for owner review):**
> - `lib/art_core/layouts/dashboard_top_bar.dart`
> - `lib/art_core/theme/app_typography_tokens.dart`
> - `lib/features/lounges/presentation/widgets/lounges_header.dart`
> *(All three swap `'Orbitron'` → `'IBMPlexSansArabic'` for headings/wordmark — conflicts with Counter v3 Figma spec which uses `'Orbitron'` exclusively for the `KAZMO` wordmark. Preserved until owner decides.)*

---

## 1. Phase 0 — Source of Truth & Actual Figma Findings

### 1.1 Supplied Figma File
- **URL:** `https://www.figma.com/design/n2WspBU2NPFxkjJtIji3xd/Untitled?node-id=0-1`
- **Inspected via Figma MCP:**
  - Single top-level page `0:1` (`Page 1`), canvas dimensions **`7146 × 17924` px**.
  - Rendered overview screenshot downloaded and inspected (`figma_page1_overview.png`).
  - `get_metadata(nodeId: 0:1)` timed out because the page holds **26,070 nodes** (all 58 generated Counter v3 frames); `get_variable_defs` requires a selected sub-node rather than the page root.
  - **Source fidelity verified directly against the exact plugin source & 58 rendered PNG previews** in `E:\KAZMO-Design-Complete\01-figma-plugin-v3/` (`src/00-tokens.js` → `90-main.js` and `preview/*.png`).

### 1.2 Visual Authority Hierarchy
1. **Owner's Figma file (`n2WspBU2NPFxkjJtIji3xd`)** — Counter v3 plugin output (58 frames).
2. **`E:\KAZMO-Design-Complete\01-figma-plugin-v3/`** — exact source tokens, icons, device stages, components, and 58 preview PNGs.
3. **`E:\KAZMO-Design-Complete\02-html-prototype/`** + **`DESIGN.md`** — interactive HTML/CSS prototype & component specs.
4. **`E:\KAZMO-Design-Complete\DECISIONS.md`** — behavioral & operational safety invariants (blind close, disabled+reason, transfers outside cash drawer, one primary CTA, server authority).
5. **New approved screens extending the Counter v3 visual language** (Overview, Rooms, Super Admin Overview, Login, Staff, Financial Reports, and all secondary admin/support/onboarding routes).

### 1.3 Key Token Discrepancy Discovered (Needs Single Owner Decision)
Three conflicting typography/palette notes exist across the repo docs:

| Artifact | Palette | UI Font | Numeric/Mono Font | Wordmark |
| --- | --- | --- | --- | --- |
| **Figma Counter v3 Plugin (`01-figma-plugin-v3/src/00-tokens.js`)** | **Indigo** (`#4338CA` light / `#6265F1` dark) on `#F8F9FB` / `#0B0F17` | `Tajawal` (300–800) | `Tajawal` (tabular) | `Orbitron` (600/700) |
| **Earlier `DECISIONS.md` (Counter Instrument v1)** | Warm graphite (`#0C0F0D`) + Amber (`#F4B740`) | `IBMPlexSansArabic` | `IBMPlexMono` | Dropped |
| **Current `Dashboard AGENTS.md` (hybrid)** | **Indigo** (`#4338CA` / `#6265F1`) on `#F8F9FB` / `#0B0F17` | `IBMPlexSansArabic` | `IBMPlexMono` | `Orbitron` |
| **Uncommitted local diff (3 files)** | Same as above | `IBMPlexSansArabic` | `IBMPlexMono` | `IBMPlexSansArabic` |

**Recommended resolution (included as a live toggle in our Phase 1 preview gallery):**
- Lock **Color Palette** to Counter v3 **Indigo** (`#4338CA` light / `#6265F1` dark; `#7C7FF5` dark small indigo text for ≥ 4.5:1 AA contrast) on `#F8F9FB` / `#0B0F17` canvas and `#FFFFFF` / `#121826` surface.
- **Typography recommendation:** **`IBMPlexSansArabic`** (UI) + **`IBMPlexMono`** (timers, money, IDs, codes — zero jitter in RTL) + **`Orbitron`** strictly for the `KAZMO` wordmark inside the LTR brand lockup. Owner can compare `IBM Plex + Mono` vs `Tajawal` side-by-side inside `redesign-preview/index.html`.

---

## 2. Phase 0 — Root-Cause Analysis of Rejected Implementation (`D:\PlaySpotQA\admin-1221`)

Inspected actual rendered screenshots (`loungeAdminDashboard.png`, `live.png`, `loungeAdminRooms.png`, `superAdminDashboard.png`, `login.png`, `loungeAdminStaff.png`, `loungeAdminReports.png`, `sheet.png`, `mobile/loungeAdminDashboard.png`, `mobile/loungeAdminRooms.png`) against Counter v3 Figma previews:

| # | Defect Observed in Rejected Implementation | Root Cause in Code | Redesign Fix |
| --- | --- | --- | --- |
| 1 | **Flat, ungrouped sidebar with glowing active border box; missing `Pricing` and `Payouts` (Lounge Admin) and `Users`/`Categories`/`Marketing` (Super Admin)** | `lib/art_core/layouts/sidebar/sidebar_navigation_items.dart` renders a flat `Column` of items without the 4 Counter v3 groups (`Operations`, `Money`, `Admin`, `Support`). | Rebuild `KazmoSidebar` with exact 260px Counter v3 layout: KAZMO `K` mark + wordmark, embedded **Branch Switcher**, `Overview`, 4 grouped sections with overline headers + count badges, and bottom **User Profile Card** + quick locale/theme/logout controls. |
| 2 | **Clipped yellow `"مفتوحة حالياً"` pill & crowded Top Bar on every screen** | `lib/art_core/layouts/dashboard_top_bar.dart` jams 8 widgets (title, branch switcher, shift badge, lounge open toggle, audio, bell, theme, help, profile) into one row. | Rebuild `KazmoTopBar` (64px): **Page Title + Date/Branch subtitle**, **Connection Pill** (`Online` / `Local` / `Offline` → opens Offline Workspace), **Live Clock** (LTR mono), **`⌘K` Search Bar**, **Notification Bell**, **Theme Toggle**, **Help**. Move Branch Switcher & User Card into Sidebar; move Shift Strip into Live Ops / Overview. |
| 3 | **Repeated page titles on nearly every route** (`لوحة التحكم` + `أداء الصالة`, `نظرة عامة على النظام` + `نظرة عامة شاملة`, `فريق العمل والموظفين` ×2, `الغرف` ×2) | Both `DashboardTopBar` and screen body `AppAdaptivePageHeader` render a full title. | Single title ownership: `KazmoTopBar` displays route context + date; screen header contains **only** operational status/filters/summary + **one filled primary CTA**. No duplicated H1s. |
| 4 | **Bloated empty KPI cards with random rainbow icon tiles** (purple, teal, green, grey boxes around giant `0`s) | Legacy `StatCard` + ad-hoc icon badges across `analytics` and `superAdminDashboard`. Also **orphaned 4th KPI card** creating a `3 + 1` unbalanced grid on Super Admin Overview. | Replace with compact, proportional `KazmoStatCard` / `KazmoMetricCard` in balanced 4-column (1440), 2-column (1024), and 2×2 (390) grids with neutral hairline borders, subtle trend deltas, tabular mono figures, and `Ink` color for money. |
| 5 | **Room Management table overflows and clips `الإجراءات` (Actions) column** at 1440px | Fixed wide columns inside `DataTable` without responsive column priorities or compact dual-rate formatting; inline mixed Arabic/English string `سعر الساعة - فردي (Single): 70 ج.م / ساعة`. | Rebuild with `KazmoDataTable` featuring structured dual-rate chips (`70 / 100 ج.م`), equipment badge (`KazmoDeviceChip`), space tag (`VIP` / `Open Area` / `Standard`), Open Time indicator, availability toggle, and pinned trailing Actions column that never clips at 1024–1440px. Mobile 390px switches to dedicated `KazmoRoomCard` list. |
| 6 | **Empty, sparse screens presented as finished** (`Staff`, `Reports`, `Super Admin Overview` showing `"لا توجد نتائج مطابقة لـ"` trailing preposition bug) | QA fixtures ran without populated rows, AND empty states lacked guidance, proportions, and action hierarchy. | Fix empty-state microcopy (never trailing `"لـ"`), build rich `KazmoEmptyState` with next action, AND build an isolated populated preview harness with realistic Egyptian lounge data across all screens. |
| 7 | **Live Operations diverges from Counter v3** | Old flat sidebar, cramped shift strip (`أمينة الصندوق` crowding), weak service desk empty state, unaligned `متاح الآن` grid (`محطة 6` orphan), `إدارة الجلسة` + `تحصيل` buttons slightly tight, no `⌘K` search or clock. | Port Counter v3 composition 1:1 — 260px grouped sidebar, 64px top bar, clean blind-close Shift Strip (`••••••`), dynamic count pills, 2-up attention cards with `assets/kazmo/*.svg` device stages, dense `.srow` running/upcoming rows, crisp dashed `KazmoFreeTile` grid, 328px Service Desk rail (requests + transfers to review), and dedicated 1024px / 390px layouts. |
| 8 | **Mobile 390px simply shrinks desktop** | Same vertical stack of giant padded cards on `mobile/loungeAdminDashboard.png` and `mobile/loungeAdminRooms.png` with bloated top bar crowding 6 icons + huge switch. | Give 390px its own purposeful composition: compact single-row mobile top bar (title + connection pill + bell), 2×2 KPI strip, horizontal filter pills, tight action cards, sticky sheet footers, and 64px 4-tab `KazmoBottomNavigation` (`Shift` / `Requests` / `Till` / `More` sheet for cashiers; `Overview` / `Live Ops` / `Rooms` / `More` for owners). |
| 9 | **Login screen is a bare floating dark box** with zero brand presence, no theme/locale pairing, no operational context, no recovery link | `login_screen.dart` only wraps two inputs + button in a tiny centered container on solid `#0B0F17`. | Redesign as an elevated split-pane SaaS auth screen (desktop 1440px): calm brand/operations showcase panel (subtle KAZMO geometry + live venue capability highlights, zero cheesy neon) + crisp centered auth card with email/password, show/hide password, remember session note, forgot password flow, EN/AR & Light/Dark switchers, and role-safe error messaging. Mobile 390px stacks cleanly with compact brand lockup. |
| 10 | **Mixed typography & residual inline/hardcoded styling** | Uncommitted `Orbitron` removal diff, `.sp`/ScreenUtil calls still lingering (`lounges_header.dart` uses `32.sp`), `PlaySpotColors.of(context)` legacy alias alongside `AppColorTokens.of(context)`. | Consolidate 100% onto `AppColorTokens`, `AppTypographyTokens`, `AppSpacingTokens`, `AppRadiusTokens`, `AppElevationTokens`, `AppMotionTokens`, and `AppComponentTokens` with **zero ScreenUtil** on KAZMO widgets and **zero legacy `PlaySpotColors`** aliases after migration. |

---

## 3. Phase 1 — Complete Redesign Strategy

1. **Design First, Roll Out Second:** Deliver interactive, realistic, populated HTML/CSS mockups of the **8 representative screens** across **1440 Dark / 1440 Light / 1024 Tablet / 390 Mobile × Arabic RTL / English LTR** before changing any remaining Flutter screens.
2. **One Unified Instrument Language:** Every screen follows the exact Counter v3 grammar — flat canvas (`#F8F9FB` / `#0B0F17`), crisp 1px bordered surfaces (`#FFFFFF` / `#121826`), zero decorative glows, zero rainbow icon boxes, semantic soft tints only for status, **money always in `Ink`** (green/red reserved strictly for real surplus/deficit), **Western tabular numerals in LTR isolate**, and **one filled primary CTA per screen**.
3. **Operational Honesty Preserved:**
   - **Blind close:** `••••••` mask + lock note before shift close; expected cash & variance shown exclusively inside post-close Handover Summary.
   - **Transfers ≠ Cash:** Pending InstaPay / e-wallet transfers explicitly labeled outside the cash drawer.
   - **Disabled + Reason:** Controls blocked by missing shift, permissions, or unconfirmed server state stay visible, disabled, with a one-line `KazmoReasonLine`.
   - **Server truth:** Totals shown during active play are labeled `Estimated · calculated at checkout`; booking status and payment status stay strictly separate.
4. **Role-Specific Navigation (Single Source of Truth):**
   - **Lounge Admin / Owner / Cashier** (`≥ 1200px` 260px sidebar): Overview · *Operations* (Live Operations, Rooms, Canteen & Extras, Reviews) · *Money* (Shifts, Payouts, Financial Reports, Pricing Rules, Audit Log) · *Admin* (Staff & Permissions, Marketing, Tournaments, Lounge Profile & Settings) · *Support* (Knowledge Center, Support, My Profile).
   - **Super Admin** (`≥ 1200px` 260px sidebar): Platform Overview · *Network* (Lounges, Users, KYC Reviews, Categories) · *Finance & Growth* (Payouts, Marketing, Loyalty & Referrals, Tournaments) · *Platform* (Support Settings, Policies, FAQs, Support Tickets, System Settings).
   - **Offline Workspace** is accessed via the persistent top-bar **`KazmoConnectionPill`** (`Online` / `Local Mode` / `Offline`), never buried as a random button inside Live Ops.

---

## 4. Reusable Component Architecture (Consolidating Existing + Missing)

**Strict rule:** Reuse existing `lib/art_core/widgets/` and `lib/art_core/widgets/kazmo/` primitives. Do **not** create duplicate wrappers solely to rename classes.

| Family | Required Component | Existing Codebase Asset | Action |
| --- | --- | --- | --- |
| **Layout** | `KazmoDashboardShell` | `lib/art_core/layouts/dashboard_shell.dart` + `shell/dashboard_shell_content.dart` | **Rebuild** to exact 1200/601 breakpoints |
| Layout | `KazmoSidebar` | `lib/art_core/layouts/dashboard_sidebar.dart` + `sidebar/` | **Rebuild** with 4 groups, branch switcher, profile card, `Pricing` & `Payouts` & Super Admin `Users`/`Categories`/`Marketing` |
| Layout | `KazmoNavigationRail` | `lib/art_core/layouts/shell/kazmo_icon_rail.dart` | **Refine** 80px rail with hover tooltips + corner count badges |
| Layout | `KazmoBottomNavigation` | `lib/art_core/layouts/shell/kazmo_mobile_bottom_nav.dart` | **Refine** 64px 4-tab role-aware nav + `More` sheet |
| Layout | `KazmoTopBar` | `lib/art_core/layouts/dashboard_top_bar.dart` | **Rebuild** to 64px clean Counter v3 layout (no crowding/clipping) |
| Layout | `KazmoPageHeader` | `lib/art_core/widgets/app_adaptive_page_header.dart` | **Consolidate** (no duplicate H1; subtitle + actions + primary CTA only) |
| Layout | `KazmoSectionHeader` | `lib/art_core/widgets/kazmo/kazmo_section_header.dart` | **Reuse** (retire duplicate `app_section_header.dart` in Phase 11) |
| Layout | `KazmoBreadcrumb` | *Missing* | **Create** for nested detail views (Room/Lounge/Ticket/Knowledge) |
| Layout | `KazmoResponsiveGrid` | *Missing* | **Create** standard 1/2/3/4-col `LayoutBuilder` grid with uniform row heights |
| Layout | `KazmoSurface` | `lib/art_core/widgets/section_container.dart` | **Consolidate** (border/subtle/raised/dashed variants, zero nested card noise) |
| **Actions & Inputs** | `KazmoButton` | `lib/art_core/widgets/app_button.dart` | **Keep & refine** (`primary`, `soft`, `secondary`, `ghost`, `dangerLink`, `loading`, `disabledReason`) — single button API |
| Actions & Inputs | `KazmoIconButton` | *Missing* | **Create** (≥ 44/48px hit target, focus ring, accessible `Semantics` tooltip) |
| Actions & Inputs | `KazmoTextField` | `lib/art_core/widgets/app_text_field.dart` | **Refine** (label, prefix/suffix unit, inline error, LTR numeric option) |
| Actions & Inputs | `KazmoSearchField` | *Missing* | **Create** (with `⌘K` badge + built-in 350ms debounce) |
| Actions & Inputs | `KazmoDropdown` | `lib/art_core/widgets/custom_dropdown.dart` | **Refine** to Counter v3 surface/border/focus tokens |
| Actions & Inputs | `KazmoDatePicker` / `TimePicker` / `DateRangePicker` | *Missing* | **Create** themed wrappers over Flutter pickers |
| Actions & Inputs | `KazmoToggle` / `Checkbox` / `Radio` | *Missing* | **Create** unified accessible selection controls |
| Actions & Inputs | `KazmoSegmentedControl` | `lib/art_core/widgets/kazmo/kazmo_segmented_control.dart` | **Reuse** |
| Actions & Inputs | `KazmoTabs` | *Missing* | **Create** underline & pill tabs matching Manage/Checkout sheet |
| Actions & Inputs | `KazmoFilterChip` | `lib/art_core/widgets/kazmo/kazmo_pill.dart` | **Reuse** (active filled Indigo, count bubble, wraps cleanly) |
| Actions & Inputs | `KazmoMultiSelect` | *Missing* | **Create** for staff permissions, room games/activities, filters |
| Actions & Inputs | `KazmoUploadBox` | `app_image_picker.dart` / `app_multi_image_picker.dart` | **Consolidate** into dashed dropzone/upload card |
| **Data Presentation** | `KazmoStatCard` / `KazmoMetricCard` | `lib/art_core/widgets/stat_card.dart` | **Rebuild** compact Counter v3 KPI card (no rainbow boxes, tabular mono, trend chip) |
| Data Presentation | `KazmoChart` | `fl_chart` ad-hoc usages in `analytics/` | **Create** themed bar/line/area/donut wrapper with dynamic light/dark grid & tooltips |
| Data Presentation | `KazmoDataTable` / `TableHeader` / `TableRow` / `Pagination` | `lib/art_core/widgets/data_table_widget.dart` | **Rebuild** with sticky header, right-aligned mono numerics, pinned actions, zero clipping, auto card-list fallback on `≤ 600px` |
| Data Presentation | `KazmoStatusPill` | `kazmo_tag.dart` + `status_badge.dart` + `live_indicator_badge.dart` | **Consolidate** onto `KazmoTag` (retire duplicate badges in Phase 11) |
| Data Presentation | `KazmoAvatar` | `lib/art_core/widgets/app_avatar.dart` | **Refine** initials + image + role/status ring |
| Data Presentation | `KazmoMoneyText` | `lib/art_core/widgets/kazmo/kazmo_money_text.dart` | **Reuse** (`Ink` default, non-breaking LTR isolate, Western digits) |
| Data Presentation | `KazmoSummaryRow` | *Missing* | **Create** key-value receipt/bill row with tabular mono & muted caption |
| Data Presentation | `KazmoTimeline` | *Missing* | **Create** vertical audit/booking lifecycle timeline |
| Data Presentation | `KazmoProgressBar` | *Missing* | **Create** session elapsed/remaining & goal progress bar |
| Data Presentation | `KazmoActivityFeed` | *Missing* | **Create** compact timestamped audit/activity feed |
| **Operations** | `KazmoStationCard` | `lib/art_core/widgets/kazmo/kazmo_station_card.dart` | **Refine** (match Counter v3 v3-card geometry, `Open Area` badge, tight CTAs) |
| Operations | `KazmoDeviceStage` | `lib/art_core/widgets/kazmo/kazmo_device_stage.dart` + `assets/kazmo/*.svg` | **Reuse** (add billiard/VR/simulator crisp stage parity) |
| Operations | `KazmoRoomCard` | `features/rooms/` | **Create** dedicated mobile/grid room card with device badge & dual rate |
| Operations | `KazmoSessionTimer` | `lib/art_core/widgets/kazmo/kazmo_timer_text.dart` | **Reuse** (fixed-width LTR digit boxes — zero RTL jitter) |
| Operations | `KazmoBookingCard` | *Missing* | **Create** compact booking/row card for mobile history & upcoming |
| Operations | `KazmoPaymentSummary` / `KazmoCheckoutPanel` | `features/bookings/presentation/widgets/cashier_session_sheet.dart` | **Rebuild** using Counter v3 Checkout Sheet composition (stepper, bill, 10% cap discount, payment methods, blind drawer summary) |
| Operations | `KazmoShiftBanner` | `features/shifts/.../shift_header_banner.dart` | **Refine** Counter v3 open/no-shift banner with blind close mask |
| Operations | `KazmoRequestCard` | `features/requests/` | **Refine** Service Desk request & transfer review cards |
| Operations | `KazmoEquipmentCard` | `assets/equipment/*.svg` + room equipment widgets | **Reuse** (owner-approved equipment SVGs preserved) |
| Operations | `KazmoPricingCard` | `features/pricing/` | **Create** pricing rule summary card with priority/overlap status |
| **Feedback** | `KazmoDialog` | `lib/art_core/widgets/app_dialog.dart` | **Refine** centered modal (desktop), full sheet (tablet), bottom sheet (mobile) |
| Feedback | `KazmoDrawer` | `station_control_drawer.dart` | **Generalize** into reusable 480–548px end-anchored side drawer |
| Feedback | `KazmoBottomSheet` | *Missing* | **Create** sticky-footer mobile sheet |
| Feedback | `KazmoConfirmationDialog` | `AppDialog.confirm` | **Refine** exact amount/shift confirmation + danger-link trigger + coral confirm |
| Feedback | `KazmoAlert` | `kazmo_reason_line.dart` + inline containers | **Create** `info` / `warning` / `danger` / `success` banner component |
| Feedback | `KazmoToast` | *Missing* (raw `SnackBar`) | **Create** structured toast replacing raw snackbars |
| Feedback | `KazmoSkeleton` | `lib/art_core/widgets/shimmer_loading.dart` | **Refine** dimension-matched skeletons gated by `AppMotionTokens` |
| Feedback | `KazmoEmptyState` | `lib/art_core/widgets/app_empty_state_widget.dart` | **Refine** honest copy + icon + concise subtitle + optional CTA |
| Feedback | `KazmoErrorState` / `OfflineState` / `PermissionDenied` | *Missing* | **Create** consistent user-initiated retry states (no auto-retry) |

---

## 5. Responsive Validation Matrix

| Width | Class | Shell | Grid Columns | Sheets / Dialogs |
| --- | --- | --- | --- | --- |
| `360px` | Compact Phone | 64px Bottom Nav + `More` | 1 col (2×2 compact KPIs) | Full-width bottom sheet + sticky footer |
| `390px` | Standard Phone | 64px Bottom Nav + `More` | 1 col (2×2 compact KPIs) | Full-width bottom sheet + sticky footer |
| `768px` | Small Tablet | 80px Icon Rail + Inbox | 2 cols | 460px overlay drawer |
| `1024px` | Tablet | 80px Icon Rail + Inbox | 2 cols | Dedicated workspace or 480–548px drawer |
| `1180px` | Compact Laptop | 80px Icon Rail + Inbox | 2–3 cols | 548px side sheet |
| `1440px` | Primary Desktop | 260px Grouped Sidebar | 3–4 cols (+328px rail on Live Ops) | 548px side sheet / 800px centered modal |
| `1920px` | Wide Desktop | 260px Grouped Sidebar | Centered max-width 1560px content canvas | 548px side sheet / 860px centered modal |

---

## 6. 12-Phase Execution Roadmap

| Phase | Scope | Gate |
| --- | --- | --- |
| **Phase 0** *(Done)* | Figma, design package, rejected QA screenshots, Git & architecture audit | Documented in `DESIGN_PLAN.md` & `SCREEN_MATRIX.md` |
| **Phase 1** *(Current)* | Interactive visual mockups of 8 representative screens × 1440 D/L, 1024, 390 × AR/EN | Rendered PNGs + browsable HTML gallery |
| **Phase 2** | **Owner visual approval** (+ font & wordmark lock + open server confirmations) | Explicit sign-off recorded in `HANDOFF.md` |
| **Phase 3** | Design system tokens & complete shared `Kazmo*` component library | Unit/widget tests across AR/EN, Light/Dark, focus/states |
| **Phase 4** | Navigation & shell (`KazmoDashboardShell`, `KazmoSidebar`, `Rail`, `BottomNav`, `TopBar`) | Zero clipping/overflow 360–1920; all routes reachable |
| **Phase 5** | Live Operations & cashier workflows (board, service desk, checkout, manage, shift close, handover) | Parity with Counter v3; financial invariants tested |
| **Phase 6** | All Lounge Admin screens (Overview, Rooms, Extras, Pricing, Shifts, Reports, Staff, Reviews, Marketing, Tournaments, Payouts, Audit, Profile, Offline, Knowledge, Support) | Populated visual captures + functional tests |
| **Phase 7** | All Super Admin screens (Overview, Lounges, Users, Categories, Marketing, Payouts, KYC, Loyalty, Tournaments, Support Settings, Policies, FAQs, Tickets, System Settings) | Populated visual captures + functional tests |
| **Phase 8** | Shared auth & onboarding (Login, Profile, Lounge Onboarding, KYC Pending, Access Loading, Recovery, Permission/Error states) | Flow + responsive + RTL tests |
| **Phase 9** | All 60+ dialogs, drawers, bottom sheets, filters, context menus, loading/empty/error states | Visual + keyboard/focus + Esc/dismiss tests |
| **Phase 10** | Full responsive (`360/390/768/1024/1180/1440/1920`), RTL/LTR, text scaling, reduced motion & accessibility pass | Zero overflow, WCAG AA contrast check |
| **Phase 11** | Legacy UI cleanup (dead widgets, duplicate badges/headers/containers, ScreenUtil removal, `PlaySpotColors` alias removal) | Zero unused imports/dead components |
| **Phase 12** | Complete visual regression gallery (Before / Figma / After), `dart format`, `flutter analyze`, `flutter test`, `flutter build web`, Codex final review & Owner acceptance | All DoD criteria checked |

---

## 7. Business Logic & Safety Guardrails (Non-Negotiable)
- Zero changes to Supabase schemas, RPCs, RLS, Edge Functions, or hosted environments.
- Zero connections to Production or Hosted Staging.
- Zero edits to `D:\playspot_V2` (Mobile repository).
- Zero fake operational numbers in production code; synthetic populated data lives strictly inside `docs/design/kazmo/redesign-preview/` and isolated preview/test fixtures.
- Preserve every contract listed in `AGENTS.md`: atomic cash checkout, blind shift close, server-authoritative totals/discounts/refunds, one-device-per-room invariant, Open Time elapsed-only clock, permission boundaries, offline journal integrity, and Realtime lifecycle cleanup.
- No remote pushes, merges, or deployments without explicit owner authorization.
