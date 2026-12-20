# KAZMO Dashboard Redesign — Implementation Plan

Branch: `feat/kazmo-dashboard-redesign` (created from `ui/build` `891de497`, which already contains Block 0 KAZMO tokens & theme cutover over `origin/dev` `95d2dfec`).
Primary rules: [AGENTS.md](../../../AGENTS.md) (ported from companion Mobile `playspot_V2/AGENTS.md` with Dashboard web, security, and financial invariants preserved).
Visual ground truth: `docs/design/kazmo/figma-spec/` (Figma Counter v3 — 58 frames). Tokens & HTML prototype: `docs/design/kazmo/DESIGN.md`, `docs/design/kazmo/prototype/`. Behavioral decisions: `docs/design/kazmo/DECISIONS.md`.

## 1. Route Inventory (All 37 Routes in `RouterKeys`)

| # | Route (`RouterKeys`) | Role(s) | Guard / Permission Key (`router_guards.dart`) | Current Screen | Design Status | Phase |
|---|---|---|---|---|---|---|
| 1 | `/` (`root`) | Auth redirect | Redirects to role dashboard or `/login` | Router redirect | Shell/tokens migrated (Phase 2) | 2I |
| 2 | `/login` (`login`) | Public | Unauthenticated entry | Login page | Tokens migrated (`283bf857`) | 2I |
| 3 | `/access-loading` (`accessLoading`) | Authenticated | Holds while profile/lounge/permissions load | `AccessLoadingPage` | Tokens migrated (`283bf857`) | 2I |
| 4 | `/onboarding` (`loungeOnboarding`) | Lounge Owner | `!user.isSetupCompleted` | Onboarding page | Tokens migrated (`d0210f24`, `283bf857`) | 2I |
| 5 | `/kyc-pending` (`kycPending`) | Lounge Staff/Owner | `isLoungePending` | KYC Pending page | Tokens migrated (`283bf857`) | 2I |
| 6 | `/profile` (`profile`) | All authenticated | Authenticated | `ProfilePage` | Tokens migrated (`283bf857`) | 2I |
| 7 | `/lounge-admin/dashboard` | Lounge Staff/Owner | Authenticated staff | `DashboardScreen` | Tokens migrated (`283bf857`) | 2G |
| 8 | `/lounge-admin/live-operations` | Lounge Staff/Owner | Authenticated staff | `BookingsPage` | **Counter v3 Live Ops wired** (`76fbc294`, `6d6d84a1`, `283bf857`) | 2B–2F |
| 9 | `/lounge-admin/offline-cashier` | Lounge Staff/Owner | Authenticated staff | `OfflineWorkspacePage` | Tokens migrated (`a11423f6`) | 2G |
| 10 | `/lounge-admin/rooms` | Lounge Staff/Owner | `rooms_view` / `rooms_manage` | `RoomManagementPage` | Tokens migrated (`283bf857`) | 2G |
| 11 | `/lounge-admin/extras` | Lounge Staff/Owner | `menu_view` / `menu_manage_items` / `extras_update_stock` | `ExtrasManagementPage` | Tokens migrated (`283bf857`) | 2G |
| 12 | `/lounge-admin/marketing` | Lounge Staff/Owner | `user.canManageMarketing` | `MarketingPage` | Tokens migrated (`d0210f24`, `283bf857`) | 2G |
| 13 | `/lounge-admin/payouts` | Lounge Staff/Owner | `user.canViewFinancials` | `LoungeAdminPayoutsPage` | Tokens migrated (`283bf857`) | 2G |
| 14 | `/lounge-admin/staff` | Lounge Staff/Owner | `user.canManageStaff` | `StaffScreen` | Tokens migrated (`283bf857`) | 2G |
| 15 | `/lounge-admin/reviews` | Lounge Staff/Owner | `user.canViewReviews` | `ReviewsScreen` | Tokens migrated (`283bf857`; `starRating` preserved) | 2G |
| 16 | `/lounge-admin/profile` | Lounge Staff/Owner | Authenticated staff | `LoungeProfilePage` | Tokens migrated (`283bf857`) | 2G |
| 17 | `/lounge-admin/tournaments` | Lounge Staff/Owner | Authenticated staff | `TournamentsScreen` | Tokens migrated (`a11423f6`) | 2G |
| 18 | `/lounge-admin/support` | Lounge Staff/Owner | Authenticated staff | `LoungeOwnerSupportScreen` | Tokens migrated (`d0210f24`, `283bf857`) | 2G |
| 19 | `/lounge-admin/shifts` | Lounge Staff/Owner | `user.canViewShiftHistory` | `ShiftHistoryScreen` | **Counter v3 dialogs + tokens** (`998aea2d`, `02b889dc`, `283bf857`) | 2E |
| 20 | `/lounge-admin/reports` | Lounge Staff/Owner | `user.canViewFinancials` | `BookingHistoryPage` | Tokens migrated (`283bf857`) | 2G |
| 21 | `/lounge-admin/audit` | Lounge Staff/Owner | Authenticated staff | `AuditScreen` | Tokens migrated (`a11423f6`) | 2G |
| 22 | `/lounge-admin/pricing` | Lounge Staff/Owner | Authenticated staff | `PricingScreen` | Tokens migrated (`a11423f6`, `fa50e50b`) | 2G |
| 23 | `/lounge-admin/knowledge` | Lounge Staff/Owner | Authenticated staff | `KnowledgeCatalogPage` | Tokens migrated (`283bf857`) | 2G |
| 24 | `/super-admin/dashboard` | Super Admin | `user.role == superAdmin` | `DashboardScreen` | Tokens migrated (`283bf857`) | 2H |
| 25 | `/super-admin/lounges` | Super Admin | `user.role == superAdmin` | `LoungesPage` | Tokens migrated (`283bf857`) | 2H |
| 26 | `/super-admin/categories` | Super Admin | `user.role == superAdmin` | `CategoriesScreen` | Tokens migrated (`d0210f24`, `283bf857`) | 2H |
| 27 | `/super-admin/marketing` | Super Admin | `user.role == superAdmin` | `MarketingPage` | Tokens migrated (`d0210f24`, `283bf857`) | 2H |
| 28 | `/super-admin/users` | Super Admin | `user.role == superAdmin` | `UsersPage` | `UsersDataTable` KAZMO v3 + tokens (`a802f682`, `283bf857`) | 2H |
| 29 | `/super-admin/payouts` | Super Admin | `user.role == superAdmin` | `SuperAdminPayoutsPage` | Tokens migrated (`283bf857`) | 2H |
| 30 | `/super-admin/kyc` | Super Admin | `user.role == superAdmin` | `KycReviewsPage` | Tokens migrated (`283bf857`) | 2H |
| 31 | `/super-admin/loyalty` | Super Admin | `user.role == superAdmin` | `LoyaltyPage` | Tokens migrated (`283bf857`; tier metals preserved) | 2H |
| 32 | `/super-admin/tournaments` | Super Admin | `user.role == superAdmin` | `TournamentsScreen` | Tokens migrated (`a11423f6`) | 2H |
| 33 | `/super-admin/support-settings` | Super Admin | `user.role == superAdmin` | `SupportSettingsScreen` | Tokens migrated (`283bf857`) | 2H |
| 34 | `/super-admin/policies` | Super Admin | `user.role == superAdmin` | `PolicyManagementScreen` | Tokens migrated (`d0210f24`, `283bf857`) | 2H |
| 35 | `/super-admin/faqs` | Super Admin | `user.role == superAdmin` | `FaqManagementScreen` | Tokens migrated (`283bf857`) | 2H |
| 36 | `/super-admin/tickets` | Super Admin | `user.role == superAdmin` | `SupportTicketsScreen` | Tokens migrated (`d0210f24`, `283bf857`) | 2H |
| 37 | `/super-admin/system-settings` | Super Admin | `user.role == superAdmin` | `SystemSettingsScreen` | Tokens migrated (`283bf857`) | 2H |

## 2. Phase 1 — KAZMO Component Catalog (`lib/art_core/widgets/`)

All primitives stay domain-agnostic, use `AppColorTokens` / `AppTypographyTokens` / `AppSpacingTokens` / `AppRadiusTokens`, support AR/EN + RTL/LTR + light/dark, and avoid ScreenUtil on KAZMO tokens.

- **Primitives:**
  - `KazmoNumText` / `KazmoMoneyText`: Western tabular digits in an LTR isolate; currency suffix `ج.م` / `EGP` never wraps or splits.
  - `KazmoTimerText`: Fixed-width LTR digit boxes so live timers never jitter in RTL.
  - `KazmoTag`: Semantic pill (`accent`, `success`, `warning`, `danger`, `muted`, `neutral`) with soft fill, border, optional dot, and optional icon.
  - `KazmoPill`: Filter/toggle pill with optional dynamic count badge.
  - `KazmoSectionHeader`: Title + count bubble + optional caption + trailing action.
  - `KazmoReasonLine`: Lock/info icon + single-line disabled reason text.
  - `KazmoMaskedValue`: Blind-close mask (`••••••`) + lock note.
  - `KazmoConnectionPill`: Connection status pill (`online` / `local` / `offline`).
  - `KazmoDeviceChip`: Icon + platform label + optional Open Area badge.
  - `KazmoSegmentedControl`: 2–4 option segmented switcher using KAZMO surface/accent tokens.
  - `KazmoStepper`: Horizontal step progress bar (e.g., `إنهاء الجلسة ✓ → التحصيل`).
  - `KazmoErrorRetry`: Honest error card with user-initiated retry button (no auto-retry).
  - `KazmoEmptyState`: Honest localized empty state with icon, title, subtitle, and optional action.
  - `KazmoSkeleton`: Dimension-matched shimmer placeholder using `AppColorTokens.skeletonGradient`.
- **Operations & Live Ops v3:**
  - `KazmoDeviceStage`: Clipped stage artwork (console / PC / billiard / VR / room door) with RTL-mirrored gradient and real Flutter overlay bound to room state (`elapsed` / `time left` / `overtime`).
  - `KazmoStationCard`: Counter v3 attention station card (title + state tag, platform + Open Area badge, `KazmoDeviceStage`, customer + money row, Manage ghost + Collect primary/locked CTA + reason line).
  - `KazmoStationRow`: Dense running/upcoming row (`srow`) with device chip, timer, amount, and actions.
  - `KazmoFreeTile`: Dashed available station tile with device icon.
- **Responsive Shell (Phase 2A):**
  - `DashboardSidebar` (≥ 1200 px, 260 px labelled sidebar), icon rail (601–1199 px, 80 px), bottom nav + more sheet (≤ 600 px) driven by a single `SidebarNavigationItems` list and `LayoutBuilder` breakpoints (`1200` / `601`).
  - `DashboardTopBar`: 64 px top bar with title, branch switcher, clock, `KazmoConnectionPill`, notifications, and avatar.

## 3. Open Server Questions (Default: Keep Control Visible, Disabled, With Reason)

1. **Partial cash (`p_amount_minor < due`):** Keep partial cash visible but disabled with one-line reason until server partial settlement behavior is confirmed for the target backend.
2. **Finish-then-collect vs atomic finish+collect:** Keep the `إنهاء الجلسة ✓ → التحصيل` stepper reflecting the current split UI flow.
3. **No-shift collect:** Keep collect buttons disabled with reason `التحصيل محتاج وردية مفتوحة` when no cashier shift is open.
4. **Handover variance audit:** Display server expected cash vs counted cash only in the handover summary after close; never adjust variances on the client.
5. **Pending transfers outside drawer:** Label InstaPay/wallet items explicitly as `معلّق ومش داخل درج النقد` (`Pending — not in the cash drawer`).
6. **Discount cap:** Display the 10% cap warning and required reason input; final discount authority stays on the server.
