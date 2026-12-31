# KAZMO Dashboard Redesign — Complete Screen & Overlay Matrix

> Verified directly against `lib/core/router/router_keys.dart`, `lib/core/router/lounge_admin_routes.dart`, `lib/core/router/super_admin_routes.dart`, `lib/core/router/app_router.dart`, and all `*(dialog|sheet|drawer|modal).dart` files in `lib/features/` (commit `a7d63830`).
> **Total:** **37 routable paths** + **1 standalone splash widget** + **65 overlay files** (`dialog`/`sheet`/`drawer`/`modal`).
> **Figma master file:** `https://www.figma.com/design/n2WspBU2NPFxkjJtIji3xd/Untitled`
> - `00 · Counter v3 Reference` (`0:1`) — 58 original frames preserved & cleaned
> - `01 · Design System (Tokens & Components)` (`31:2`) — 100 Variables, 17 Styles, 11 `COMPONENT_SET`s (71 variants) + `DS-02` extended patterns (via v5 plugin)
> - `02 · Flows & Screens (Onboarding · KYC · Core)` (`31:3`) — v4 10 screens verified live; **v5 plugin** (`D:\flutter_projects\kazmo-figma-plugin-v4\`) generates all 37 routes (`SEC-01`..`SEC-05`), all 65 overlays (`SEC-06`), and prototypes/handoff (`SEC-07`).
> **Status legend:** `DESIGNED_PLUGIN_READY` (built & smoke-tested in v5 plugin, awaiting owner run in Figma Desktop) · `REVIEW_REQUIRED` (awaiting Codex & owner visual approval). Never marked `APPROVED` or `IMPLEMENTED` without verification.

---

## 1. Shared, Auth & Onboarding Routes (6)

| # | Route (`RouterKeys`) | Screen File | Counter v3 Ref | Phase 1 Mockup | Status | Target Phase |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `/` (`root`) | Redirect guard (`router_guards.dart`) | N/A | — | Existing logic preserved | Phase 4 |
| 2 | `/login` (`login`) | `auth/presentation/login/login_screen.dart` | Extended | **✅ #06 Login** | Redesign proposed | Phase 8 |
| 3 | `/access-loading` (`accessLoading`) | `core/router/access_loading_page.dart` | Extended | — | Redesign pending | Phase 8 |
| 4 | `/onboarding` (`loungeOnboarding`) | `onboarding/presentation/pages/lounge_setup_page.dart` | Extended | — | Redesign pending | Phase 8 |
| 5 | `/kyc-pending` (`kycPending`) | `kyc/presentation/pages/kyc_pending_page.dart` | Extended | — | Redesign pending | Phase 8 |
| 6 | `/profile` (`profile`) | `auth/presentation/profile/profile_page.dart` | Extended | — | Redesign pending | Phase 8 |
| — | *(Bootstrap)* | `splash/presentation/splash_screen.dart` | Extended | — | Redesign pending | Phase 8 |

---

## 2. Lounge Admin Routes (17)

| # | Route (`RouterKeys`) | Sidebar Group | Screen File | Nav Gap in Current Code | Counter v3 Ref | Phase 1 Mockup | Target Phase |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 7 | `/lounge-admin/dashboard` | Top (`Overview`) | `analytics/presentation/dashboard_screen.dart` | Exists (flat) | Extended | **✅ #01 Lounge Overview** | Phase 6 |
| 8 | `/lounge-admin/live-operations` | Operations | `bookings/presentation/pages/bookings_page.dart` | Exists (flat) | **✅ 58 frames** | **✅ #02 Live Operations** | Phase 5 |
| 9 | `/lounge-admin/offline-cashier` | Top-bar `ConnectionPill` | `offline_cashier/presentation/offline_workspace_page.dart` | Button inside Live Ops | Extended | — | Phase 5 |
| 10 | `/lounge-admin/rooms` | Operations | `rooms/presentation/pages/room_management_page.dart` | Exists (table clips!) | Extended | **✅ #03 Room Management** | Phase 6 |
| 11 | `/lounge-admin/extras` | Operations | `lounges/presentation/pages/extras_management_page.dart` | Exists (flat) | Extended | — | Phase 6 |
| 12 | `/lounge-admin/reviews` | Operations | `reviews/presentation/reviews_screen.dart` | Exists (flat) | Extended | — | Phase 6 |
| 13 | `/lounge-admin/shifts` | Money | `shifts/presentation/shift_history/shift_history_screen.dart` | Exists (flat) | **Shift Close / Handover** | — | Phase 5–6 |
| 14 | `/lounge-admin/payouts` | Money | `payouts/presentation/pages/lounge_admin_payouts_page.dart` | **MISSING from sidebar** | Extended | — | Phase 6 |
| 15 | `/lounge-admin/reports` | Money | `bookings/presentation/pages/booking_history_page.dart` | Exists (flat) | Extended | **✅ #08 Financial Reports** | Phase 6 |
| 16 | `/lounge-admin/pricing` | Money | `pricing/presentation/pricing_screen.dart` | **MISSING from sidebar** | Extended | — | Phase 6 |
| 17 | `/lounge-admin/audit` | Money | `audit/presentation/audit_screen.dart` | Exists (flat) | Extended | — | Phase 6 |
| 18 | `/lounge-admin/staff` | Admin | `staff/presentation/staff_management/staff_screen.dart` | Exists (flat) | Extended | **✅ #07 Staff Management** | Phase 6 |
| 19 | `/lounge-admin/marketing` | Admin | `marketing/presentation/pages/marketing_page.dart` | Exists (flat) | Extended | — | Phase 6 |
| 20 | `/lounge-admin/tournaments` | Admin | `tournaments/presentation/tournaments_screen.dart` | Exists (flat) | Extended | — | Phase 6 |
| 21 | `/lounge-admin/profile` | Admin | `lounges/presentation/pages/lounge_profile_page.dart` | Exists (flat) | Extended | — | Phase 6 |
| 22 | `/lounge-admin/knowledge` | Support | `knowledge/presentation/knowledge_catalog_page.dart` | Exists (flat) | Extended | — | Phase 6 |
| 23 | `/lounge-admin/support` | Support | `support/presentation/lounge_owner_support_screen.dart` | Exists (flat) | Extended | — | Phase 6 |

> **Sidebar gap confirmed:** `loungeAdminPricing` and `loungeAdminPayouts` are registered in `lounge_admin_routes.dart` but omitted from `sidebar_navigation_items.dart`.

---

## 3. Super Admin Routes (14)

| # | Route (`RouterKeys`) | Sidebar Group | Screen File | Nav Gap in Current Code | Counter v3 Ref | Phase 1 Mockup | Target Phase |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 24 | `/super-admin/dashboard` | Top (`Platform Overview`) | `analytics/presentation/dashboard_screen.dart` (`UserRole.superAdmin`) | Exists (3+1 KPI orphan) | Extended | **✅ #05 Super Admin Overview** | Phase 7 |
| 25 | `/super-admin/lounges` | Network | `lounges/presentation/pages/lounges_page.dart` | Exists (flat) | Extended | — | Phase 7 |
| 26 | `/super-admin/users` | Network | `users/presentation/pages/users_page.dart` | **MISSING from sidebar** | Extended | — | Phase 7 |
| 27 | `/super-admin/kyc` | Network | `kyc/presentation/pages/kyc_reviews_page.dart` | Exists (flat) | Extended | — | Phase 7 |
| 28 | `/super-admin/categories` | Network | `categories/presentation/categories/categories_screen.dart` | **MISSING from sidebar** | Extended | — | Phase 7 |
| 29 | `/super-admin/payouts` | Finance & Growth | `payouts/presentation/pages/super_admin_payouts_page.dart` | Exists (flat) | Extended | — | Phase 7 |
| 30 | `/super-admin/marketing` | Finance & Growth | `marketing/presentation/pages/marketing_page.dart` | **MISSING from sidebar** | Extended | — | Phase 7 |
| 31 | `/super-admin/loyalty` | Finance & Growth | `loyalty/presentation/pages/loyalty_page.dart` | Exists (flat) | Extended | — | Phase 7 |
| 32 | `/super-admin/tournaments` | Finance & Growth | `tournaments/presentation/tournaments_screen.dart` | Exists (flat) | Extended | — | Phase 7 |
| 33 | `/super-admin/support-settings` | Platform | `support/presentation/support_settings_screen.dart` | Exists (flat) | Extended | — | Phase 7 |
| 34 | `/super-admin/policies` | Platform | `support/presentation/policy_management_screen.dart` | Exists (flat) | Extended | — | Phase 7 |
| 35 | `/super-admin/faqs` | Platform | `support/presentation/faq_management_screen.dart` | Exists (flat) | Extended | — | Phase 7 |
| 36 | `/super-admin/tickets` | Platform | `support/presentation/support_tickets_screen.dart` | Exists (flat) | Extended | — | Phase 7 |
| 37 | `/super-admin/system-settings` | Platform | `system/presentation/system_settings_screen.dart` | Exists (flat) | Extended | — | Phase 7 |

> **Sidebar gap confirmed:** `superAdminUsers`, `superAdminCategories`, and `superAdminMarketing` are registered in `super_admin_routes.dart` but omitted from `sidebar_navigation_items.dart`.

---

## 4. Complete Dialog / Drawer / Sheet / Modal Inventory (65)

| Feature Group | Overlays Discovered in Source | Figma Status |
| --- | --- | --- |
| **Bookings & Live Ops** (13) | `booking_details_dialog`, `cashier_session_sheet`, `station_control_drawer`, `add_booking_dialog`, `add_extras_dialog`, `booking_refund_dialog` (blueprint), `customer_cancellation_history_dialog`, `extend_session_dialog`, `manual_payment_verification_dialog` (blueprint `a7d63830`), `new_booking_alert_dialog`, `open_time_session_dialog`, `room_discount_dialog`, `swap_room_dialog` | `SEC-06` (`DESIGNED_PLUGIN_READY`) |
| **Shifts & Cash** (6) | `open_shift_dialog`, `close_shift_dialog` (blueprint), `add_expense_dialog`, `shift_details_modal`, `shift_handover_summary_dialog` (blueprint), `shift_summary_modal` *(helper `shift_modal_header.dart` excluded from overlay count)* | `SEC-06` (`DESIGNED_PLUGIN_READY`) |
| **Payouts & Funds Review** (7) | `create_payout_dialog`, `complete_payout_dialog`, `payout_details_dialog`, `payout_reason_dialog`, `payment_funds_review_dialog`, `record_payment_funds_dialog`, `resolve_payout_review_dialog` | `SEC-06` (`DESIGNED_PLUGIN_READY`) |
| **Rooms · Canteen · Pricing · Lounges · Categories** (13) | `room_dialog`, `room_activity_pricing_dialog`, `combo_editor_modal`, `upsell_rule_editor_modal`, `pricing_confirmation_modal`, `pricing_rule_editor_drawer`, `add_branch_dialog`, `add_lounge_dialog`, `edit_lounge_dialog`, `extra_dialog`, `activity_type_dialog`, `category_dialog`, `city_dialog` | `SEC-06` (`DESIGNED_PLUGIN_READY`) |
| **Staff · KYC · Loyalty · Marketing · Offline · Audit** (14) | `add_staff_dialog`, `staff_details_dialog`, `staff_permissions_dialog` (blueprint), `kyc_inspection_dialog`, `kyc_rejection_dialog`, `adjust_user_points_dialog` (blueprint `a7d63830`), `edit_level_dialog`, `edit_task_dialog`, `redemption_option_dialog`, `notification_dialog`, `promo_dialog`, `offline_reservation_dialog`, `offline_sale_dialog`, `audit_event_details_dialog` | `SEC-06` (`DESIGNED_PLUGIN_READY`) |
| **Tournaments · Support · Users · System · Knowledge · Analytics** (12) | `tournament_form_dialog`, `tournament_prizes_dialog`, `dispute_resolution_dialog`, `payment_receipt_dialog`, `audit_logs_modal`, `faq_dialog`, `ticket_details_dialog`, `edit_admin_dialog`, `report_user_ban_dialog`, `stop_confirmation_dialog`, `contextual_knowledge_sheet`, `planned_module_dialog` | `SEC-06` (`DESIGNED_PLUGIN_READY`) |

> **Verified total:** `13 + 6 + 7 + 13 + 14 + 12 = 65` overlay files — all 65 generated as individual editable Figma overlays in V6 `src/mod_overlays.js` from `src/overlay_specs.js` (`PLUGIN_READY`, `REVIEW_REQUIRED`).

---

## 5. Notice on Prompt Items Without Dedicated Standalone Routes
The prompt lists several logical screens that currently live inside existing routes/dialogs rather than separate `RouterKeys`:
- **Room Details / Create & Edit** → inside `rooms/` (`room_dialog.dart`, `room_activity_pricing_dialog.dart`)
- **Equipment Management** → inside `rooms/` (`room_management_page.dart` + equipment SVGs)
- **Lounge Settings / Payment Settings / Policies** → inside `lounge_profile_page.dart` tabs
- **Staff Permissions** → inside `staff_permissions_dialog.dart`
- **Lounge Details** (Super Admin) → inside `lounges_page.dart` (`edit_lounge_dialog.dart`)
- **Authentication Recovery** → inside `login_screen.dart` (currently no separate route; keep safe recovery state!)
- **Booking History** → served by `loungeAdminReports` (`booking_history_page.dart`)

*No backend or route restructuring is assumed unless approved during Phase 2.*
