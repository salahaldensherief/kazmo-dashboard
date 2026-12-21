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
- **Light Mode `core`/`art_core` & Localization Cleanup (latest commit)**:
  - Migrated `lib/core/router/app_router.dart`, `lib/art_core/widgets/app_cached_image.dart`, and `lib/art_core/widgets/logo/logo_widget.dart` to `AppColorTokens.of(context).*`.
  - Extracted all inline bilingual strings (`isArabic ? ... : ...`) from `kazmo_live_ops_board.dart`, `kazmo_mobile_bottom_nav.dart`, `room_occupancy_card.dart`, and `shift_handover_summary_dialog.dart` into `AppStrings` + `assets/translations/{ar,en}.json` (**32 new keys**, total **2109 / 2109** with **0 diffs**).

## 2. Verification Evidence

- **Full test suite (`flutter test` at `283bf857`)**: **`01:50 +1500 ~6: All tests passed!`** (includes goldens and responsive/theme/locale tests).
- **Targeted tests (after Light Mode & localization cleanup)**: `kazmo_components_test.dart` + `room_equipment_card_test.dart` + `test/features/shifts/` → **`00:08 +77: All tests passed!`**.
- **Full repository analyzer (`flutter analyze --no-fatal-infos` at `283bf857`)**: **`Errors: 0, Warnings: 0, Infos: 331`** (327 pre-existing `avoid_catches_without_on_clauses` + 1 `curly_braces_in_flow_control_structures` in `booking_json_parser.dart` + 3 `use_build_context_synchronously` in `start_session_button.dart`).
- **Focused analyzer (all 8 files edited in cleanup)**: **0 errors, 0 warnings** (`shift_handover_summary_dialog.dart` → `No issues found! (ran in 1.4s)` after removing unused `intl` import; `app_router.dart` has 1 pre-existing `avoid_catches_without_on_clauses` info).
- **Translation key parity (`assets/translations/{ar,en}.json`)**: **`AR: 2109, EN: 2109` (0 diffs)**.

## 3. Not Verified & Known Follow-Ups

- **Not verified:** Live authenticated Flutter Web browser runtime against a real Supabase environment, visual inspection of every non-golden route (2G–2I screens) in Light/Dark × AR/EN, and re-running the full 1500+ suite after the targeted cleanup commit (only the 77 affected tests were re-run).
- **Formatting (`dart format --output=none --set-exit-if-changed lib test`):** Reports pre-existing formatting differences across files including newly touched files; no bulk reformat was applied to keep git diffs minimal.
- **Remaining `AppColors.*` outside `lib/features/` (10 hits across 4 non-screen/const files):**
  - `lib/art_core/theme/operations_tokens.dart` (4 hits — intentionally scoped dark cashier `const` tokens)
  - `lib/art_core/utils/generate_assets.dart` (4 hits — dev icon generator tool)
  - `lib/art_core/widgets/app_avatar.dart` (1 hit — `const` default param)
  - `lib/art_core/widgets/app_icon_badge.dart` (1 hit — `const` default param)
- **Open server questions** (documented in `IMPLEMENTATION_PLAN.md` §3): partial cash, finish-then-collect vs atomic, no-shift collect, handover variance audit, pending transfers outside drawer, and 10% discount cap.

## 4. Suggested Next Step

1. Visually smoke-test the running Flutter Web app (`flutter run -d chrome`) against staging/local Supabase in Light/Dark × AR/EN, focusing on `/lounge-admin/live-operations` (Figma frame `3:696`), `/lounge-admin/shifts`, `/super-admin/users`, and 404/loading states.
2. Run a full `flutter test` pass before merging `feat/kazmo-dashboard-redesign` into your target branch.

## 21 December 2026 — Counter UI, local working tree

- Reworked the live operations board, reusable device art, session timing, responsive headers and navigation branding. Removed 28 superseded source files. The shift banner now hides shifts belonging to another lounge. Financial displays consume supplied amounts without changing collection APIs.
- Verified on the local working tree including pre-existing typography, top bar and lounge header edits. Flutter tests passed 1,512 with 6 skipped. Web JS release build passed without hosted configuration. Wasm dry run flagged audioplayers_web and get_storage. Analyzer reported info-only findings. The board test passed standalone analysis after loop formatting.
- The 12 fixture captures cover AR/EN, light/dark at 390, 1024 and 1440. Reproduce by setting KAZMO_CAPTURE to an existing output directory and running flutter test --no-pub test/features/bookings/counter_board_test.dart. The fixture composes production widgets with synthetic state. It does not verify authentication, live collection, or every admin route against Figma.
- No push or deployment. Next review remaining Lounge Admin and Super Admin screens, login and profile at route level against the reference.

## 21 December 2026 — Remaining route review

- Updated shared headings, tables, tabs, empty states and controls. Refined login and profile, localized role labels, removed the nonfunctional photo action and visibly disabled the unimplemented password action. Corrected Arabic font fallback and residual product naming. Adjusted pricing filters, policy editors, maintenance controls, announcement types and loyalty scrolling after mobile overflow checks.
- Local fixture review of 35 additional routable views at 1440 and 390 logical pixels in Arabic dark mode. Both capture runs passed 35/35. Combined gallery includes the previous Live Ops fixture. The root redirect has no standalone view. These are real route widgets inside a fixture shell with isolated test state, including empty, loading and unavailable states. The Counter v3 references cover operations flows only. Other screens extend those patterns without a one-to-one source frame.
- Working-tree checks passed 1512 tests with 6 skipped. Analysis returned 326 informational findings and no warnings or errors. Local capture harness, images and logs remain outside Git at D:/PlaySpotQA/admin-1221. No hosted access, authenticated acceptance, push or deployment.
