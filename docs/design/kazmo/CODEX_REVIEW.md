# KAZMO Dashboard Redesign — Codex Independent Review Checkpoint

> **Collaboration model:** Antigravity = Lead Designer & Primary Implementer · Codex = Independent Technical & Visual Reviewer.
> **Note:** No direct Codex execution was claimed in this checkpoint. This document is the structured async handoff awaiting Codex's review after Owner Phase 2 approval.

---

## Review Checkpoint #1 — Phase 0 (Audit) & Phase 1 (Visual Direction + 8 Mockups)

- **Date:** 2026-12-21
- **Repository:** `D:\flutter_projects\play_spot_dashboard`
- **Branch:** `feat/kazmo-dashboard-redesign`
- **Base Commit (HEAD):** `42172034` (`Unify KAZMO administration and account UI and fix narrow dashboard layouts`)
- **Production code modified in this phase:** **NONE** (strictly design/audit/preview docs under `docs/design/kazmo/`)
- **Pre-existing uncommitted files preserved untouched:**
  1. `lib/art_core/layouts/dashboard_top_bar.dart`
  2. `lib/art_core/theme/app_typography_tokens.dart`
  3. `lib/features/lounges/presentation/widgets/lounges_header.dart`
  *(Flagged: these replace `Orbitron` wordmark with `IBMPlexSansArabic`; please confirm final wordmark font in Review Item #2.)*
- **Mobile repo (`D:\playspot_V2`) touched:** **NO**
- **Hosted Supabase / Staging / Production touched:** **NO**
- **Remote push / deploy / merge:** **NO**

---

## Deliverables Included in Checkpoint #1
1. **`docs/design/kazmo/DESIGN_PLAN.md`** — Complete Figma/design-package audit, 10 concrete root causes of the rejected implementation (`D:\PlaySpotQA\admin-1221`), unified Counter v3 design strategy, consolidated component architecture (reusing existing `lib/art_core/widgets/`), responsive matrix (`360–1920`), and 12-phase roadmap.
2. **`docs/design/kazmo/SCREEN_MATRIX.md`** — Full inventory of all **37 routes** (including 5 missing sidebar entries!) and **62 overlays/dialogs/drawers/sheets**.
3. **`docs/design/kazmo/redesign-preview/`** — Interactive populated HTML/CSS/SVG mockup suite + rendered PNG screenshots covering all **8 representative screens** across **1440 Dark, 1440 Light, 1024 Tablet, 390 Mobile × Arabic RTL / English LTR**, plus a live **Typography Toggle** (`IBM Plex + Mono` vs `Tajawal`).
4. **`docs/design/kazmo/HANDOFF.md`** — Updated with Phase 0 & Phase 1 summary (all prior history preserved).

---

## Specific Decisions Requiring Owner / Codex Sign-Off Before Phase 3
1. **Visual Direction Approval:** Do the 8 representative mockups in `redesign-preview/` match the owner's bar to begin Phase 3 (Design System) & Phase 4 (Shell)?
2. **Typography & Wordmark Lock:**
   - Option A (Recommended): `IBMPlexSansArabic` (UI) + `IBMPlexMono` (timers/money/IDs) + `Orbitron` (`KAZMO` wordmark only)
   - Option B (Literal Figma plugin v3): `Tajawal` (UI + tabular numbers) + `Orbitron` (`KAZMO` wordmark only)
   - Option C (Uncommitted diff): `IBMPlexSansArabic` everywhere including wordmark
3. **Sidebar Missing Routes:** Confirm adding the 5 currently unreachable-from-sidebar routes (permission-gated) into the new grouped sidebar:
   - Lounge Admin: `Pricing Rules` (under *Money*), `Payouts` (under *Money*)
   - Super Admin: `Users` (under *Network*), `Categories` (under *Network*), `Marketing` (under *Finance & Growth*)
4. **Offline Workspace Entry Point:** Confirm moving Offline Workspace entry from a toolbar button inside Live Ops to the persistent top-bar `KazmoConnectionPill` (per `DECISIONS.md` §1).
5. **Open Server Contracts (unchanged from `IMPLEMENTATION_PLAN.md` §3):**
   - Does `checkout_booking_cash_atomic` support partial cash (`p_amount_minor < due`)? *(Mockup #04 keeps it visibly disabled with reason line until confirmed.)*
   - Is checkout strictly finish-then-collect, or atomic finish+collect? *(Mockup #04 displays the 2-step stepper.)*
   - Is the 10% cashier discount cap enforced server-side? *(Mockup #04 displays cap badge + mandatory reason + audit note.)*

---

## Review Checkpoint #3 — KAZMO Master Design V6 Upgrade (2026-12-22)

> **Scope:** Upgraded existing plugin (`D:\flutter_projects\kazmo-figma-plugin-v4\`) from V5 → **V6 (`6.0.0`)** resolving every Codex P0/P1 finding. **Zero edits** to `play_spot_dashboard` `lib/`/`test/`/`supabase/` or `D:\playspot_V2`. No push/PR/deploy.

### Resolutions for Every Codex Finding
1. **P0 — Destructive Regeneration (`src/helpers.js`):** Removed ALL `.remove()` calls (static audit: **0 matches**). Introduced `setPluginData` ownership (`kazmoOwner`, `kazmoId`, `kazmoKind`, `kazmoVersion`), `findOwnedNode()`, default `skipExisting: true`, explicit `CONFLICT` reporting for unowned same-name nodes, collision-safe `y` placement, and **`dryRun: true`** preview mode (`nodesAdded=0`).
2. **P0 — Real Figma Component Architecture (`src/mod_ds.js`):** Replaced flat `kAL()` pseudo-components with **10 NEW real `COMPONENT_SET`s** built via `figma.createComponent()` + `figma.combineAsVariants()` (total **21** real `COMPONENT_SET`s when combined with existing 11 on `01 · Design System`), each recorded in `report.componentInventory` with master ID, variant count, and Flutter path:
   - `Station Card` (6), `Shift Banner` (4), `Request Card` (4), `Permission Chip` (5), `Money Text` (4), `Session Timer` (4), `Data Table Row` (4), `Mobile Bottom Nav` (4), `Toast Notification` (4), `Dialog Shell` (4).
3. **P0 — Complete 65 Individual Editable Overlays (`src/overlay_specs.js` + `src/mod_overlays.js`):** Auto-extracted metadata directly from all **65** `*(dialog|sheet|drawer|modal).dart` files at `a7d63830` (class name, file path, kind, `TextEditingController` fields, `AppStrings`/`.tr()` keys, `hasForm`/`hasConfirm`/`hasLoading`/`hasPerm`/`hasError`/`isFinancial`). Built **65/65 individual editable Figma overlay frames** (not filename chips!) with real source-extracted fields, financial/security guard banners (`a7d63830`), and state chips.
4. **P1 — Responsive + Language + Theme Generator (`src/mod_responsive.js`):** Added parameterized generator covering **Desktop `1440×900`**, **Tablet `1024×768` (80px Icon Rail + Inbox Buttons)**, and **Mobile `390×844` (64px Bottom Nav + cards)** × **AR/EN** × **Dark/Light** (`12` recomposed frames per selected full matrix).
5. **P1 — Control-Level Interactive Prototypes (`src/mod_handoff.js`):** Removed whole-frame `setReactionsAsync()`. Wired **15/15** reactions strictly to inner button/nav controls (`Btn/دخول لوحة التحكم`, `Btn/Sign In`, `Nav/...`, etc.) with structured `prototypeReport` (`wholeFrameReactions=0`).
6. **P0 — Silent Failure Handling (`src/main.js`, `src/helpers.js`, `src/mod_handoff.js`):** Removed ALL `catch (_) {}` blocks (static audit: **0 matches**). Added structured `report.errors`, `missingVars`, `missingFonts`, `missingStyles`, `conflicts`, and honest final status (`SUCCESS` | `PARTIAL_SUCCESS` | `SKIPPED` | `CONFLICT` | `FAILED`).
7. **P1 — V6 Plugin UI (`ui.html`):** Added live inspector stats (`Sets`, `Vars`, `Overlays`, `Coverage%`), font check, **Dry Run** toggle, viewport/locale/theme filters, safe **Cancel between batches**, concurrent-run lock, and **Copy JSON Audit Report**.

### Verified Results
- `node build.js` → `Bundled 11 modules -> code.js (188 KB)`
- `node --check code.js` → `exit=0`; `manifest.json` JSON valid → `True`
- Static audits → `0` `.remove()`, `0` silent `catch () {}`, `0` sync `StyleId =`, `0` `Orbitron` font usages
- **5-scenario Mock Figma API test suite:**
  - `S1 INSPECT`: `sets=11 overlays=65 cov=0%`
  - `S2 DRY_RUN`: `status=CONFLICT created=7 conflicts=1 nodesAdded=0`
  - `S3 RUN1`: `status=CONFLICT created=7 conflicts=1 newCS=10 resp=12 protoOK=15/15 errors=0 wholeFrameReactions=0`
  - `S4 OVERLAYS`: `status=PARTIAL_SUCCESS generated=65/65 errors=0`
  - `S5 IDEMPOTENT_RUN2`: `status=SKIPPED created=0 skipped=8 conflicts=0 errors=0`
  - `TOTAL_NODES=7468`, `CONTROL_REACTIONS=15`

### Honest Remaining Limitations (Not Yet Verified)
- **Live Figma Desktop execution of V6** has NOT been run yet (owner runs `Plugins → Development → KAZMO Master Design System & Screens v6`; note any unowned v5 section will be preserved as `CONFLICT` rather than overwritten).
- **Primary matrix note:** Full `36 routes × 12 viewport/locale/theme = 432` individual screens exceeds Starter-plan canvas comfort; V6 delivers the complete 37-route architecture + 12 full responsive/locale/theme recomposition frames in `SEC-07` (`mod_responsive.js`) so the file stays maintainable and fast.
- **No Codex approval claimed** — awaiting independent Codex review of `D:\flutter_projects\kazmo-figma-plugin-v4\` and live Figma screenshots after execution.

---

## Review Checkpoint #2 — Master Design v5 Figma Plugin Suite (2026-12-22)

- **Latest Dashboard HEAD:** `a7d63830` (untouched — zero production code edits during this design phase)
- **Figma MCP status:** Starter plan monthly quota (`20 calls/month`) reached for `use_figma`; delivered full editable Figma generation via local **KAZMO Master Design v5 Plugin** (`D:\flutter_projects\kazmo-figma-plugin-v4\`, `107 KB`, UI module launcher + 9 modular source files)
- **Verified offline:** `node build.js`, `node --check code.js`, `manifest.json` JSON validity, 0 sync `StyleId =`, 0 `Orbitron` font usages, 0 un-appended `FILL` calls, full mock-Figma smoke test (`TOTAL_NODES_CREATED=4771`, 0 errors)
- **Coverage delivered in v5 plugin:** `DS-02` extended patterns, `SEC-01` (Auth, Profile, 6 Access States, all 9 Onboarding Steps, 6 KYC states, Mobile 390), `SEC-02/03` (Overview D/L, Offline, Reports, 1024 Rail, 390 Bottom Nav), `SEC-04` (12 Lounge Admin screens), `SEC-05` (14 Super Admin screens incl. `a7d63830` loyalty guard), `SEC-06` (6 featured blueprints + exact 65-file overlay matrix), `SEC-07` (10 clickable prototype links + Flutter Handoff table)
- **Awaiting:** Owner running **KAZMO Master Design v5** in Figma Desktop + visual close-up screenshots + Codex independent review.

---

## Independent Review Checklist for Codex
- [ ] **Visual fidelity:** Does every representative screen match Counter v3's density, contrast (dark small indigo `#7C7FF5`), surface hierarchy, and zero-glow discipline?
- [ ] **Component reuse:** Are there any unnecessary duplicate widgets in the proposed component architecture (`DESIGN_PLAN.md` §4)?
- [ ] **Financial & security invariants:** Are blind close (`••••••`), transfers-outside-cash-drawer, estimated vs final totals, disabled+reason controls, and `Ink`-only money strictly preserved across all 8 mockups?
- [ ] **Responsiveness & RTL:** Are 1024px (icon rail + inbox buttons) and 390px (dedicated mobile composition + 64px bottom nav) genuinely recomposed — not shrunk desktop? Are all numerals/timers/prices Western digits in LTR isolates?
- [ ] **Coverage:** Are all 37 routes and 62 overlays accurately captured in `SCREEN_MATRIX.md`?
- [ ] **Uncommitted diff handling:** Verify no accidental edits to `lib/` or `D:\playspot_V2`, and resolve the 3 uncommitted `Orbitron` files before Phase 3.

---

## Known Visual / Technical Gaps (Honest Reporting)
- Figma `get_metadata(nodeId: 0:1)` errored on the 26,070-node page root; inspection used the rendered Figma overview screenshot (`7146×17924` downscaled) paired with the exact Counter v3 plugin source and 58 preview PNGs in `E:\KAZMO-Design-Complete\01-figma-plugin-v3/`.
- The Phase 1 mockups are HTML/CSS/SVG design previews for owner sign-off (not Flutter screenshots). Real rendered Flutter Web screenshots from an isolated populated fixture harness will be produced starting Phase 4–5 and finalized in Phase 12.
- Tests (`flutter analyze`, `flutter test`, `flutter build web`) were not re-run in this phase because zero production Dart files were modified.
