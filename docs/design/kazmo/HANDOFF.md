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
- **Phase 2G–2I Migrated to `AppColorTokens` (`a802f682`, `d0210f24`, `a11423f6`, `fa50e50b`)**:
  - **0 remaining legacy `AppColors`** in: `offline_cashier`, `pricing`, `audit`, `tournaments`, `permissions`.
  - Migrated screens: `UsersDataTable`, `VenueTypeStep`, `CategoriesScreen`, `SupportTicketsScreen`, `PolicyManagementScreen`, `PromoFormSection`, `PromoCard`.

## 2. Verification Evidence
- `flutter test` (full suite after `02b889dc`): **`+1500 ~6: All tests passed!`**
- `flutter test test/art_core/widgets/kazmo_components_test.dart` (after `6d6d84a1`): **`+13: All tests passed!`**
- `flutter test test/features/bookings/room_equipment_card_test.dart`: **`+11: All tests passed!`**
- `flutter test test/features/bookings/refunded_financial_status_test.dart`: **`+5: All tests passed!`**
- `flutter analyze --no-fatal-infos` on `offline_cashier`, `pricing`, `audit`, `tournaments`, `permissions` (after `fa50e50b`): **0 errors, 0 warnings** (pre-existing `avoid_catches_without_on_clauses` info hints only).

## 3. Remaining Legacy `AppColors` Cleanup (333 hits left)
Ordered by count: `bookings` (107), `loyalty` (29), `lounges` (25), `shifts` (21), `system` (17), `support` (16), `categories` (14), `analytics` (13), `requests` (12), `onboarding` (12), `payouts` (10), `users` (9), `marketing` (8), `canteen` (8), `kyc` (8), `staff` (7), `rooms` (7), `reviews` (5), `splash` (3), `knowledge` (2).

Next step: sweep the remaining 333 hits in batches, then run final Phase 2J (`ar.json`/`en.json` parity, `dart format --output=none --set-exit-if-changed lib test`, full `flutter analyze --no-fatal-infos`, full `flutter test`).
