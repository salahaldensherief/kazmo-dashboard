# KAZMO Dashboard Redesign — Implementation Plan

Branch: `feat/kazmo-dashboard-redesign` (created from `ui/build` `891de497`, which already contains Block 0 KAZMO tokens & theme cutover over `origin/dev` `95d2dfec`).
Primary rules: [AGENTS.md](../../../AGENTS.md) (ported from companion Mobile `playspot_V2/AGENTS.md` with Dashboard web, security, and financial invariants preserved).
Visual ground truth: `docs/design/kazmo/figma-spec/` (Figma Counter v3 — 58 frames). Tokens & HTML prototype: `docs/design/kazmo/DESIGN.md`, `docs/design/kazmo/prototype/`. Behavioral decisions: `docs/design/kazmo/DECISIONS.md`.

## 1. Route Inventory (All 37 Routes in `RouterKeys`)

| # | Route (`RouterKeys`) | Role(s) | Guard / Permission Key (`router_guards.dart`) | Current Screen | Design Status | Phase |
|---|---|---|---|---|---|---|
| 1 | `/` (`root`) | Auth redirect | Redirects to role dashboard or `/login` | Router redirect | Derived | 2I |
| 2 | `/login` (`login`) | Public | Unauthenticated entry | Login page | Derived | 2I |
| 3 | `/access-loading` (`accessLoading`) | Authenticated | Holds while profile/lounge/permissions load | `AccessLoadingPage` | Derived | 2I |
| 4 | `/onboarding` (`loungeOnboarding`) | Lounge Owner | `!user.isSetupCompleted` | Onboarding page | Derived | 2I |
| 5 | `/kyc-pending` (`kycPending`) | Lounge Staff/Owner | `isLoungePending` | KYC Pending page | Derived | 2I |
| 6 | `/profile` (`profile`) | All authenticated | Authenticated | `ProfilePage` | Derived | 2I |
| 7 | `/lounge-admin/dashboard` | Lounge Staff/Owner | Authenticated staff | `DashboardScreen` | Derived (KPI + today board) | 2G |
| 8 | `/lounge-admin/live-operations` | Lounge Staff/Owner | Authenticated staff | `BookingsPage` | **Specified** (Live Ops v3 + Checkout + Manage + Requests + Close + Handover) | 2B–2F |
| 9 | `/lounge-admin/offline-cashier` | Lounge Staff/Owner | Authenticated staff | `OfflineWorkspacePage` | Derived (KAZMO workspace) | 2G |
| 10 | `/lounge-admin/rooms` | Lounge Staff/Owner | `rooms_view` / `rooms_manage` | `RoomManagementPage` | Derived (Cards/Table + modal) | 2G |
| 11 | `/lounge-admin/extras` | Lounge Staff/Owner | `menu_view` / `menu_manage_items` / `extras_update_stock` | `ExtrasManagementPage` | Derived (List + form sheet) | 2G |
| 12 | `/lounge-admin/marketing` | Lounge Staff/Owner | `user.canManageMarketing` | `MarketingPage` | Derived (Cards + table) | 2G |
| 13 | `/lounge-admin/payouts` | Lounge Staff/Owner | `user.canViewFinancials` | `LoungeAdminPayoutsPage` | Derived (Summary + table) | 2G |
| 14 | `/lounge-admin/staff` | Lounge Staff/Owner | `user.canManageStaff` | `StaffScreen` | Derived (Table + permissions dialog) | 2G |
| 15 | `/lounge-admin/reviews` | Lounge Staff/Owner | `user.canViewReviews` | `ReviewsScreen` | Derived (Cards + filters) | 2G |
| 16 | `/lounge-admin/profile` | Lounge Staff/Owner | Authenticated staff | `LoungeProfilePage` | Derived (Form + cards) | 2G |
| 17 | `/lounge-admin/tournaments` | Lounge Staff/Owner | Authenticated staff | `TournamentsScreen` | Derived (Cards + tabs) | 2G |
| 18 | `/lounge-admin/support` | Lounge Staff/Owner | Authenticated staff | `LoungeOwnerSupportScreen` | Derived (Tickets + form) | 2G |
| 19 | `/lounge-admin/shifts` | Lounge Staff/Owner | `user.canViewShiftHistory` | `ShiftHistoryScreen` | **Specified** (DataTable + handover summary) | 2E |
| 20 | `/lounge-admin/reports` | Lounge Staff/Owner | `user.canViewFinancials` | `BookingHistoryPage` | Derived (Filters + DataTable) | 2G |
| 21 | `/lounge-admin/audit` | Lounge Staff/Owner | Authenticated staff | `AuditScreen` | Derived (Timeline/DataTable) | 2G |
| 22 | `/lounge-admin/pricing` | Lounge Staff/Owner | Authenticated staff | `PricingScreen` | Derived (Form + table) | 2G |
| 23 | `/lounge-admin/knowledge` | Lounge Staff/Owner | Authenticated staff | `KnowledgeCatalogPage` | Derived (Catalog + reader) | 2G |
| 24 | `/super-admin/dashboard` | Super Admin | `user.role == superAdmin` | `DashboardScreen` | Derived (KPI + overview) | 2H |
| 25 | `/super-admin/lounges` | Super Admin | `user.role == superAdmin` | `LoungesPage` | Derived (DataTable + actions) | 2H |
| 26 | `/super-admin/categories` | Super Admin | `user.role == superAdmin` | `CategoriesScreen` | Derived (Grid + form dialog) | 2H |
| 27 | `/super-admin/marketing` | Super Admin | `user.role == superAdmin` | `MarketingPage` | Derived (Cards + table) | 2H |
| 28 | `/super-admin/users` | Super Admin | `user.role == superAdmin` | `UsersPage` | Derived (DataTable + detail) | 2H |
| 29 | `/super-admin/payouts` | Super Admin | `user.role == superAdmin` | `SuperAdminPayoutsPage` | Derived (Summary + table) | 2H |
| 30 | `/super-admin/kyc` | Super Admin | `user.role == superAdmin` | `KycReviewsPage` | Derived (Queue + review sheet) | 2H |
| 31 | `/super-admin/loyalty` | Super Admin | `user.role == superAdmin` | `LoyaltyPage` | Derived (KPI + config cards) | 2H |
| 32 | `/super-admin/tournaments` | Super Admin | `user.role == superAdmin` | `TournamentsScreen` | Derived (Cards + tabs) | 2H |
| 33 | `/super-admin/support-settings` | Super Admin | `user.role == superAdmin` | `SupportSettingsScreen` | Derived (Settings form) | 2H |
| 34 | `/super-admin/policies` | Super Admin | `user.role == superAdmin` | `PolicyManagementScreen` | Derived (List + editor) | 2H |
| 35 | `/super-admin/faqs` | Super Admin | `user.role == superAdmin` | `FaqManagementScreen` | Derived (List + editor) | 2H |
| 36 | `/super-admin/tickets` | Super Admin | `user.role == superAdmin` | `SupportTicketsScreen` | Derived (Queue + detail) | 2H |
| 37 | `/super-admin/system-settings` | Super Admin | `user.role == superAdmin` | `SystemSettingsScreen` | Derived (Settings sections) | 2H |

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
