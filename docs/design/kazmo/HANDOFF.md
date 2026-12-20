# KAZMO Dashboard Redesign — Handover

Branch: `feat/kazmo-dashboard-redesign` (branched from `ui/build` `891de497` over `origin/dev` `95d2dfec`).
No push, no PR, no deploy, no backend (`supabase/`) or mobile (`playspot_V2`) edits were made.

## 1. Completed & Verified Milestones

- **Phase 0 (`97444f34`)**: Ported Mobile engineering rules to `AGENTS.md`, imported KAZMO Counter v3 bundle into `docs/design/kazmo/`, documented all 37 routes in `IMPLEMENTATION_PLAN.md`.
- **Business Typography (`42fab6cb`)**: Switched Dashboard UI to **`IBMPlexSansArabic`** (400–700) and **`IBMPlexMono`** (400–700); `Orbitron` wordmark only; real PlaySpot/KAZMO logo (`AssetsManager.logo`) preserved.
- **Phase 1 (`31d405c4`, `b252c09c`, `6d6d84a1`)**: Built 16 reusable components in `lib/art_core/widgets/kazmo/` (`test/art_core/widgets/kazmo_components_test.dart` → **13/13 passed** across `390/1024/1440` × `AR/EN` × `Light/Dark`).
- **Phase 2A (`d469d9e3`, `02b889dc`)**: `DashboardSidebar` (260px), `KazmoIconRail` (80px, 601–1199px), `KazmoMobileBottomNav` (64px, ≤ 600px, permission-aware), flat `canvas`, `ShiftHeaderBanner` (zero overflow at 360px / 1.6x text scale).
- **Live Ops v3 & Core Sheets (`998aea2d`, `02b889dc`, `ec5881e1`, `e056f239`, `2798c81b`, `84dc0210`, `89a10027`, `3f9e8b04`, `76fbc294`, `6d6d84a1`)**:
  - Live Figma frame **`3:696`** (`1180×900`, Counter v3 Light) accessed and verified directly.
  - Wired `KazmoLiveOpsBoard` + permanent `320px` `BookingsRequestsSidebar` (`≥ 1200px`) into `BookingsPage`.
  - Filled active `KazmoPill` + filled Collect CTA on attention cards matching `3:696`.
  - Server-authoritative `shift.calculatedDiscrepancy`, disabled handover print with `KazmoReasonLine`, blind close `KazmoMaskedValue`, removed silent `.take(15)` truncation in `LiveRequestsFeed`.
  - Refreshed 4 equipment card goldens (`room_equipment_card_test.dart` → **11/11 passed**).
- **Phase 2G–2I Complete `lib/features/` `AppColorTokens` Migration (`a802f682`, `d0210f24`, `a11423f6`, `fa50e50b`, `283bf857`)**:
  - **`283bf857`** migrated the remaining **161 files** (`+1659 / -1649` lines) across `lib/features/` to `AppColorTokens.of(context).*`.
  - **0 remaining legacy UI `AppColors.*`** anywhere in `lib/features/`. Only 18 domain-specific metal/rating references remain (`bronzeTier`, `silverTier`, `goldTier`, `platinumTier` in `loyalty_stats_tab.dart`; `starRating` in `reviews/`).

## 2. Verification Evidence (Latest HEAD `283bf857`)

- **Full test suite (`flutter test`)**: **`01:50 +1500 ~6: All tests passed!`** (includes goldens and responsive/theme/locale tests).
- **Full repository analyzer (`flutter analyze --no-fatal-infos`)**: **`Errors: 0, Warnings: 0, Infos: 331`** (327 pre-existing `avoid_catches_without_on_clauses` + 1 `curly_braces_in_flow_control_structures` in `booking_json_parser.dart` + 3 `use_build_context_synchronously` in `start_session_button.dart`).
- **Focused analyzer (`canteen_items_details_box.dart`)**: **`No issues found! (ran in 1.3s)`**.
- **Translation key parity (`assets/translations/{ar,en}.json`)**: **`AR: 2077, EN: 2077` (0 diffs)**.
- **Targeted suites previously verified**: `kazmo_components_test.dart` (`+13`), `room_equipment_card_test.dart` (`+11`), `refunded_financial_status_test.dart` (`+5`).

## 3. Not Verified & Known Follow-Ups

- **Not verified:** Live authenticated Flutter Web browser runtime against a real Supabase environment, visual inspection of every non-golden route (2G–2I screens) in Light/Dark × AR/EN.
- **Formatting (`dart format --output=none --set-exit-if-changed lib test`):** Reports pre-existing formatting differences across files including newly touched files; no bulk reformat was applied to keep git diffs minimal.
- **Remaining `AppColors.*` outside `lib/features/` (19 hits across 7 files):**
  - `lib/art_core/theme/operations_tokens.dart` (4 hits — intentionally scoped dark cashier `const` tokens)
  - `lib/art_core/utils/generate_assets.dart` (4 hits — dev icon generator tool)
  - `lib/art_core/widgets/app_avatar.dart` (1 hit — `const` default param)
  - `lib/art_core/widgets/app_cached_image.dart` (4 hits — placeholder/error colors)
  - `lib/art_core/widgets/app_icon_badge.dart` (1 hit — `const` default param)
  - `lib/art_core/widgets/logo/logo_widget.dart` (3 hits — fallback color)
  - `lib/core/router/app_router.dart` (2 hits — auth-check scaffold & 404 text)
- **Inline bilingual strings (`isArabic ? '...' : '...'`)** exist in `kazmo_live_ops_board.dart`, `kazmo_mobile_bottom_nav.dart`, `room_occupancy_card.dart`, and `shift_handover_summary_dialog.dart`; migrate them into `AppStrings` + `assets/translations/{ar,en}.json` in a dedicated localization cleanup pass.
- **Open server questions** (documented in `IMPLEMENTATION_PLAN.md` §3): partial cash, finish-then-collect vs atomic, no-shift collect, handover variance audit, pending transfers outside drawer, and 10% discount cap.

## 4. Suggested Next Step

1. Visually smoke-test the running Flutter Web app (`flutter run -d chrome`) against staging/local Supabase in Light/Dark × AR/EN, focusing on `/lounge-admin/live-operations` (Figma frame `3:696`), `/lounge-admin/shifts`, `/super-admin/users`, and 404/loading states.
2. Optionally finish the 3 tiny Light Mode `core`/`art_core` follow-ups (`app_router.dart`, `app_cached_image.dart`, `logo_widget.dart`) and move inline bilingual strings from `kazmo_live_ops_board.dart` and `kazmo_mobile_bottom_nav.dart` into `assets/translations/{ar,en}.json`.
