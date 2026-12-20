# KAZMO Dashboard Redesign — Handover

Branch: `feat/kazmo-dashboard-redesign` (branched from `ui/build` `891de497` over `origin/dev` `95d2dfec`).
No push, no PR, no deploy, no backend (`supabase/`) or mobile (`playspot_V2`) edits were made.

## 1. What Is Implemented & Verified

### Phase 0 — Rules Port, Design Bundle & Plan (`97444f34`)
- Ported Mobile engineering rules into `AGENTS.md` (preserving all Dashboard web/security/financial boundaries).
- Imported the complete KAZMO Counter v3 design bundle (58 Figma preview PNGs, `src/*.js`, HTML/CSS prototype, `DESIGN.md`, `DECISIONS.md`) into `docs/design/kazmo/`.
- Documented all 37 routes in `docs/design/kazmo/IMPLEMENTATION_PLAN.md`.

### Business Dashboard Typography (`42fab6cb`)
- Switched Dashboard typography independently of the mobile app to **`IBMPlexSansArabic`** (400–700) for UI and **`IBMPlexMono`** (400–700) for timers/codes/IDs; `Orbitron` reserved for the wordmark only.
- Bundled local font assets under `assets/fonts/IBMPlexSansArabic/` and `assets/fonts/IBMPlexMono/`, registered in `pubspec.yaml`.
- Removed hardcoded `fontFamily: 'Tajawal'` references across `lib/`.

### Phase 1 — KAZMO Counter v3 Component Library (`31d405c4`, `b252c09c`)
- Added `accentInk` (`#7C7FF5` in dark mode, ≥ 4.5:1 contrast) to `AppColorTokens`.
- Built 16 domain-agnostic components in `lib/art_core/widgets/kazmo/` (`KazmoNumText`, `KazmoMoneyText`, `KazmoTimerText`, `KazmoTag`, `KazmoPill`, `KazmoReasonLine`, `KazmoMaskedValue`, `KazmoConnectionPill`, `KazmoSectionHeader`, `KazmoSegmentedControl`, `KazmoStepper`, `KazmoDeviceChip`, `KazmoDeviceStage`, `KazmoFreeTile`, `KazmoStationRow`, `KazmoStationCard` + `kazmo.dart`).
- Visual polish after inspecting real Flutter renders: switched `KazmoMoneyText` digits to tabular `IBMPlexSansArabic` (eliminating slashed zeros) and removed duplicate dot next to gamepad icon in `Occupied` / `مشغولة` tag.
- Widget test `test/art_core/widgets/kazmo_components_test.dart`: **4/4 passed** (light/dark × AR/EN × 390/1440).

### Phase 2A — Responsive Shell & Navigation (`d469d9e3`, `02b889dc`)
- `DashboardSidebar` (≥ 1200 px, 260 px), `KazmoIconRail` (601–1199 px, 80 px), and `KazmoMobileBottomNav` (≤ 600 px, 64 px + More drawer).
- Permission-aware filtering on both rail and mobile bottom nav matching `SidebarNavigationItems`.
- Flat `canvas` background in `DashboardShellContent` (zero muddy gradient, zero `!` force-unwrap).

### Phase 2B–2E — Live Ops, Requests, Shifts & Manage/Discount (`998aea2d`, `02b889dc`, `ec5881e1`, `e056f239`, `2798c81b`, `84dc0210`, `89a10027`, `3f9e8b04`)
- `ShiftHeaderBanner`: KAZMO shift strip + no-shift banner, explicit `buildWhen`, zero `!`, `Wrap` layout preventing 360px / 1.6x text scale overflow.
- `OpenShiftDialog`, `CloseShiftDialog` (blind close with `KazmoMaskedValue`), `ShiftHandoverSummaryDialog` (server-authoritative `shift.calculatedDiscrepancy`, disabled print button with `KazmoReasonLine`).
- `BookingsCockpitStatsBar`, `BookingsCockpitTabs`, `BookingsRequestsSidebar`, `LiveRequestsFilterChip`, `LiveRequestsEmptyState`, `LiveRequestsHeader`, `RequestCard`, `LiveRequestsFeed` (removed silent `.take(15)` truncation).
- `RoomOccupancyCard` (KAZMO `KazmoTag` + Open Area badge + zero `!`), `RoomOccupancyAvailableSection` (explicit `KazmoReasonLine` when Open Time is disabled), `BookingDetailsFinancialSummary` (zero `!`, `Ink` totals, uppercase EN status label), `RoomDiscountDialog` (`KazmoSegmentedControl<bool>`, `Ink` net total), `BookingDetailsDialog` (Light/Dark + `buildWhen`).
- `BookingCard` migrated from dark-only `AppColors` to flat `AppColorTokens`.
- Updated equipment card goldens in `test/features/bookings/goldens/` after visual inspection of `equipment_ar_1440.png` and `equipment_en_1440.png`.

### Phase 2H (Started) — Super Admin
- `UsersDataTable` migrated to `AppColorTokens`, `KazmoTag`, `KazmoNumText`, explicit `listenWhen`/`buildWhen`, full Light/Dark support.

## 2. Verification Evidence (Exact Runs)
- Full suite after `02b889dc`: `flutter test` → **`+1500 ~6: All tests passed!`**
- `flutter test test/features/bookings/refunded_financial_status_test.dart` → **5/5 passed**.
- `flutter test --update-goldens test/features/bookings/room_equipment_card_test.dart` → **11/11 passed**.
- `flutter analyze --no-fatal-infos` on all modified/created files → **0 errors, 0 warnings** (pre-existing `avoid_catches_without_on_clauses` info hints untouched).

## 3. Remaining Work (Not Yet Migrated)
- Remaining legacy `AppColors` hotspots (prioritized list):
  1. `lib/features/onboarding/presentation/widgets/venue_type_step.dart` (Phase 2I)
  2. `lib/features/categories/presentation/categories/categories_screen.dart` (Phase 2H)
  3. `lib/features/support/presentation/support_tickets_screen.dart` (Phase 2H)
  4. `lib/features/marketing/presentation/widgets/promo_form_section.dart` (Phase 2G/2H)
  5. `lib/features/offline_cashier/presentation/widgets/` (Phase 2G)
  6. Remaining secondary tabs/dialogs in `bookings`, `lounges`, `pricing`, `audit`, `tournaments`, `permissions`.
- Full checkout sheet & manage session multi-tab parity against `docs/design/kazmo/figma-spec/preview/Checkout-*.png` and `Manage-*.png`.
- Final Phase 2J cleanup (`ar.json`/`en.json` parity audit, `dart format --output=none --set-exit-if-changed lib test`, full `flutter analyze --no-fatal-infos`, full `flutter test`).

## 4. Open Server Questions (Controls Stay Visible, Disabled, With Reason)
See `docs/design/kazmo/IMPLEMENTATION_PLAN.md` §3 (partial cash, finish-then-collect, no-shift collect, handover variance audit, pending transfers outside cash drawer, discount cap, handover printing).
