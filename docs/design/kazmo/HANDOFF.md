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


## 21 December 2026 — Phase 0 Audit & Phase 1 Complete Redesign Proposal (Antigravity)

- **Branch / HEAD:** `feat/kazmo-dashboard-redesign` @ `42172034` (3 pre-existing uncommitted files preserved untouched: `dashboard_top_bar.dart`, `app_typography_tokens.dart`, `lounges_header.dart` — flagged for wordmark font decision).
- **Zero production code changes:** No edits made to `lib/`, `test/`, `supabase/`, or `D:\playspot_V2`. No hosted access, push, or deployment.
- **Audit completed:** Inspected Mobile & Dashboard `AGENTS.md`, `PLAYSPOT_PRINCIPAL_ENGINEER_DIRECTIVE.md`, `PLAYSPOT_SYSTEM_ATLAS.md`, canonical handover, `E:\KAZMO-Design-Complete` (all 4 folders + Counter v3 source tokens + 58 preview PNGs), live Figma file `n2WspBU2NPFxkjJtIji3xd` (`0:1` overview), `D:\PlaySpotQA\admin-1221` rejected screenshots (desktop + mobile), and full `lib/` route/overlay inventory (37 routes + 62 overlays).
- **Shared Codex docs created:**
  - `docs/design/kazmo/DESIGN_PLAN.md`
  - `docs/design/kazmo/SCREEN_MATRIX.md`
  - `docs/design/kazmo/CODEX_REVIEW.md`
- **Phase 1 visual mockups:** Interactive HTML/CSS/SVG preview gallery created in `docs/design/kazmo/redesign-preview/` covering all 8 representative screens across 1440 Dark, 1440 Light, 1024 Tablet, 390 Mobile × Arabic RTL / English LTR, with real KAZMO SVG device stages, local fonts, and rendered PNG captures.
## 22 December 2026 — Master Design v5 Plugin Suite & Complete Figma Coverage (Antigravity)

- **Dashboard Git verified:** `feat/kazmo-dashboard-redesign` @ **`a7d63830`** (`fix(dashboard): guard payment approvals, verify point balances and scope setup to the signed-in lounge`). **Zero edits to `lib/`, `test/`, `supabase/`, or `D:\playspot_V2`. No push/PR/deploy.**
- **Source inventory refreshed:** **37 routes** (6 Shared/Auth/Onboarding + 17 Lounge Admin + 14 Super Admin) + **65 overlay files** (`*(dialog|sheet|drawer|modal).dart` in `lib/features/`, updated from 63).
- **Existing live Figma work verified in `n2WspBU2NPFxkjJtIji3xd`:**
  - `00 · Counter v3 Reference` (`0:1`): 58 reference frames preserved; 8 stray `(0,0)` text nodes removed; misplaced `Shift Close · 1440 · EN · dark` (`3:26681`) snapped back to `(2070, 12332)`.
  - `01 · Design System (Tokens & Components)` (`31:2`): **100 Figma Variables** (`Primitives` 41, `Color` 22 dark + 22 light, `Spacing` 9, `Radius` 6), **14 Text Styles** (`Tajawal` + `IBM Plex Mono`, zero `Orbitron`), **3 Effect Styles**, `Foundations & Tokens` sheet (`33:2`), and **11 `COMPONENT_SET`s (71 variants)** visually verified via screenshots (`34:2`, `35:2`).
  - `02 · Flows & Screens (Onboarding · KYC · Core)` (`31:3`): v4 plugin verified live by owner screenshot (10 screens built across 3 rows).
- **Blocker transparently recorded:** Figma MCP `use_figma` hit the Starter plan monthly quota (`20 calls/month`). Rather than stopping or substituting static HTML, built **`D:\flutter_projects\kazmo-figma-plugin-v4\`** upgraded to **KAZMO Master Design v5** (`ui.html` launcher + 9 modular `src/*.js` files bundled into `code.js`, `107 KB`):
  - Module 01 (`mod_ds.js`): `DS-02` extended operational patterns (6 Station Card states, 4 Shift Banners, 4 Request Cards, Permission Legend, Toast, Mobile Bottom Nav).
  - Module 02 (`mod_auth_onboarding.js`): `SEC-01` Login (Dark AR, Light EN, Mobile 390 Error), Profile (unavailable actions clearly disabled), 6 Access States, **ALL 9 Onboarding Steps** (scoped to signed-in lounge), **6-state KYC Matrix**, Mobile Onboarding Review.
  - Module 03 (`mod_shell_ops.js`): `SEC-02/03` Lounge Overview (Dark AR, Light EN), Offline Cashier Workspace, Booking History & Financial Reports, `1024px` Icon Rail + Inbox Buttons, `390px` Bottom Nav Shell.
  - Module 04 (`mod_lounge_admin.js`): `SEC-04` all 12 remaining Lounge Admin screens (`Rooms`, `Canteen`, `Pricing Rules`, `Shifts`, `Staff Permissions Matrix`, `Audit`, `Marketing`, `Reviews`, `Tournaments`, `Lounge Profile`, `Payouts`, `Knowledge & Support`).
  - Module 05 (`mod_super_admin.js`): `SEC-05` all 14 Super Admin screens (`Overview`, `Lounges`, `Users & Ban Queue`, `Categories`, `KYC Reviews`, `Payouts & Funds`, `Marketing`, `Loyalty` with `a7d63830` verified balance rule, `Tournaments`, `Support Settings`, `Policies AR/EN`, `FAQs`, `Tickets`, `System Settings`).
  - Module 06 (`mod_overlays.js`): `SEC-06` 6 high-fidelity financial/operational overlay blueprints (`manual_payment_verification_dialog`, `close_shift_dialog`, `shift_handover_summary_dialog`, `adjust_user_points_dialog`, `booking_refund_dialog`, `staff_permissions_dialog`) + complete **65-file** overlay inventory matrix (`13 + 6 + 7 + 13 + 14 + 12 = 65`).
  - Module 07 (`mod_handoff.js`): `SEC-07` 10 clickable prototype links (`setReactionsAsync`), Component-to-Flutter mapping table, verified `a7d63830` contracts, and open server decisions.
- **Verification completed:**
  - `node build.js` → `Bundled 9 modules -> code.js (107 KB)`
  - `node --check code.js` → `exit=0`
  - `manifest.json` JSON validation → `True`
  - Static checks → **0** sync `StyleId =` setters, **0** `Orbitron` font usages, **0** un-appended `FILL` calls
  - Full mock-Figma runtime smoke test → **`TOTAL_NODES_CREATED=4771`**, all 7 modules executed cleanly with 0 errors
- **Not yet verified:** Owner running **v5** inside Figma Desktop (`Plugins → Development → KAZMO Master Design System & Screens v5 → بناء كل المشروع بالكامل`) and inspecting final live Figma screenshots + Codex independent visual/contract review.
- **V6 Upgrade Complete (2026-12-22 — Checkpoint #3 in `CODEX_REVIEW.md`):**
  - Resolved every Codex P0/P1 finding in `D:\flutter_projects\kazmo-figma-plugin-v4\` (`code.js`, `188 KB`, 11 modules): zero `.remove()`, zero silent `catch () {}`, `setPluginData` ownership + `SKIPPED`/`CONFLICT` + `dryRun`, **10 NEW real `COMPONENT_SET`s** (21 total with existing 11), **65/65 individual editable source-extracted overlays** (`src/overlay_specs.js`), parameterized **Responsive/AR-EN/Dark-Light generator** (`12` recomposed frames), **15/15 control-level prototype reactions** (`wholeFrameReactions=0`), V6 Inspector UI with Dry Run / Cancel / JSON Report export.
  - Verified offline via static audits + 5-scenario mock-Figma test (`TOTAL_NODES=7468`, `S2 DRY_RUN nodesAdded=0`, `S4 OVERLAYS 65/65`, `S5 IDEMPOTENT_RUN2 created=0 skipped=8`).
  - **Not yet verified:** Live execution of V6 inside Figma Desktop + visual screenshot review + Codex Checkpoint #3 approval.
- **Status:** `PLUGIN_READY (V6)` · `REVIEW_REQUIRED` (NOT `APPROVED`, NOT `GENERATED_IN_FIGMA` for V6 sections, NOT `IMPLEMENTED`).
