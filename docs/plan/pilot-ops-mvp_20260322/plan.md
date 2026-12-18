# Implementation Plan: Pilot Operational MVP for First Restaurants

**Track ID:** pilot-ops-mvp_20260322
**Spec:** [spec.md](./spec.md)
**Created:** 2026-03-22
**Status:** [-] Parked 2026-12-18 on Rustam's word: demo offline since Dec 2026 (container panics at start, Supabase project wqgwcubzvrmbrbkffmai deleted). Revive: new Supabase project, secret SUPABASE_ANON_KEY, make deploy

## Overview

Harden the flows that already exist instead of expanding product scope. The implementation centers on four things: close role/access holes, persist operational data needed for manual supervision, expose the missing owner/operator controls, and document the pilot runbook so the first restaurants can be onboarded without hidden process debt.

## Phase 1: Secure Pilot Ops Backbone
Add the missing auth and persistence primitives that all other pilot tooling depends on.

### Tasks
- [ ] Task 1.1: Add fullstack operator auth helpers in `crates/app/src/server_fns/auth.rs` and apply them in `crates/app/src/server_fns/admin.rs` so `list_orders`, `assign_courier`, `transition_order_status`, `list_users`, `set_user_blocked`, `list_disputes`, and `resolve_dispute` require an active `NodeOperator`.
- [ ] Task 1.2: Extend pilot operations types and repository contracts in `crates/core/src/types.rs` and `crates/core/src/repo.rs`, then add matching SQLite schema/storage in `crates/api/src/db.rs` and `crates/api/src/sqlite_repo.rs` for restaurant operating profile data, menu availability / stop-list state, order lifecycle events, and manual refund / incident records.
- [ ] Task 1.3: Add repo and domain tests in `crates/api/src/sqlite_repo.rs` and `crates/core/src/application/orders.rs` covering operator auth enforcement, lifecycle event persistence, and manual cancel/refund/reassignment record creation.

### Verification
- [ ] Non-operator access to fullstack admin server functions fails with an auth/role error.
- [ ] SQLite migrations create and reload the new pilot ops entities cleanly.
- [ ] Repo/application tests cover audit writes and operator recovery records.

## Phase 2: Owner and Operator Recovery Flows
Expose the operational controls needed to run the pilot with white-glove supervision.

### Tasks
- [ ] Task 2.1: Update owner-side server functions and pages in `crates/app/src/server_fns/owner.rs`, `crates/app/src/pages/owner.rs`, and `crates/app/src/pages/restaurants.rs` so onboarding/editing captures hours, support contacts, payout expectations, and menu stop-list / availability toggles.
- [ ] Task 2.2: Expand operator tools in `crates/app/src/server_fns/admin.rs`, `crates/app/src/pages/operator.rs`, and `crates/app/src/pages/order.rs` to support courier reassignment, restaurant unavailable handling, cancel-with-reason, refund/dispute logging, and a rendered order history / audit timeline.
- [ ] Task 2.3: Align courier and customer-facing fallbacks in `crates/app/src/server_fns/couriers.rs`, `crates/app/src/pages/courier.rs`, and `crates/app/src/pages/order.rs` so semi-manual delivery, support contact handoff, and operator overrides remain visible across all pilot-critical screens.

### Verification
- [ ] Owner can fully prepare a restaurant for pilot launch without editing the database manually.
- [ ] Operator can recover a late or broken order from the console without losing audit context.
- [ ] Courier/customer views reflect operator intervention and support fallback details.

## Phase 3: Pilot Metrics, Lifecycle Tests, and Deploy
Prove that the operational MVP is measurable, testable, and safe to roll out to the first restaurants.

### Tasks
- [ ] Task 3.1: Extend pilot KPIs in `crates/core/src/repo.rs`, `crates/api/src/sqlite_repo.rs`, `crates/app/src/server_fns/config.rs`, and `crates/app/src/pages/operator.rs` to show orders/day, acceptance rate, delivery time, cancel count, refund count, and restaurant payout basis.
- [ ] Task 3.2: Add end-to-end pilot flow tests in `crates/app/src/main.rs`, `crates/core/src/application/orders.rs`, and `crates/api/src/sqlite_repo.rs` for the happy path plus at least one manual fallback path covering restaurant unavailable, courier reassignment, or manual refund handling.
- [ ] Task 3.3: Run `make check` and `make deploy`, then smoke-test `/operator`, `/my-restaurants`, `/my-deliveries`, `/order/:id`, and `/api/admin/metrics` using the existing deploy chain in `Makefile`, `Dockerfile`, and `wrangler.containers.jsonc`.

### Verification
- [ ] Operator metrics show the pilot KPIs defined in `spec.md`.
- [ ] End-to-end tests prove no order is lost across normal and fallback flows.
- [ ] The deployed container build serves the pilot surfaces and admin metrics successfully.

## Phase 4: Docs & Cleanup
Lock in the operational contract for the first restaurants and remove stale assumptions.

### Tasks
- [ ] Task 4.1: Create `docs/ops/pilot-playbook.md` and `docs/ops/restaurant-onboarding-packet.md`, then update `docs/prd.md` with manual payments/refunds, merchant-of-record, dispute handling, SLA, hours/zones, and menu ownership assumptions for the first 3-5 restaurants.
- [ ] Task 4.2: Update `CLAUDE.md` and `README.md` with the new pilot ops entities, fullstack admin auth expectations, KPI definitions, and the deploy/smoke-test commands that validate pilot readiness.
- [ ] Task 4.3: Remove dead code and stale fields from `crates/app/src/pages/*`, `crates/app/src/server_fns/*`, and `crates/api/src/sqlite_repo.rs` once the new pilot ops path is wired through.

### Verification
- [ ] The pilot playbook documents cancel, refund, late order, courier reassignment, restaurant unavailable, and support escalation flows.
- [ ] CLAUDE.md and README.md reflect the current pilot runtime and ops model.
- [ ] Linter clean, tests pass, and no stale operator/auth code paths remain.

## Final Verification
- [ ] All acceptance criteria from spec met
- [ ] Tests pass
- [ ] Linter clean
- [ ] Build succeeds
- [ ] Documentation up to date

## Context Handoff
_Summary for /build to load at session start — keeps context compact._

### Session Intent
Make OpenWok safe to launch with the first 3-5 restaurants by hardening manual operations instead of expanding product scope.

### Key Files
- `crates/app/src/server_fns/admin.rs`
- `crates/app/src/server_fns/auth.rs`
- `crates/app/src/server_fns/owner.rs`
- `crates/app/src/server_fns/couriers.rs`
- `crates/app/src/pages/operator.rs`
- `crates/app/src/pages/owner.rs`
- `crates/app/src/pages/courier.rs`
- `crates/app/src/pages/order.rs`
- `crates/app/src/pages/restaurants.rs`
- `crates/app/src/main.rs`
- `crates/core/src/types.rs`
- `crates/core/src/repo.rs`
- `crates/core/src/application/orders.rs`
- `crates/api/src/db.rs`
- `crates/api/src/sqlite_repo.rs`
- `docs/ops/pilot-playbook.md`
- `docs/ops/restaurant-onboarding-packet.md`

### Decisions Made
- Build on the existing fullstack app instead of reopening the architecture track.
- Keep the scope manual-first: operator supervision, explicit recovery flows, and documented settlement/refund procedures before deeper automation.
- Reuse the `/api/*` auth/role semantics as the source of truth and bring the fullstack server functions up to the same standard.
- Persist operational history and reconciliation data in SQLite so pilot incidents are inspectable after the fact.

### Risks
- The current order state machine does not yet model every operator override; recovery actions must be explicit and auditable to avoid hidden invalid transitions.
- Expanding metrics without durable lifecycle data will produce misleading dashboards; schema and audit trail need to land first.
- Restaurant onboarding UX may grow quickly if non-pilot concerns creep in; keep the form limited to hours, contacts, payout expectations, and availability controls.
- Manual refund and payout logging can drift from real Stripe actions if the process is undocumented or not surfaced in the operator console.

---
_Generated by /plan. Tasks marked [~] in progress and [x] complete by /build._
