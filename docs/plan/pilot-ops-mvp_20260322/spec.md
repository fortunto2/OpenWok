# Specification: Pilot Operational MVP for First Restaurants

**Track ID:** pilot-ops-mvp_20260322
**Type:** Feature
**Created:** 2026-03-22
**Status:** Draft

## Summary

OpenWok already has the core pilot surfaces in place: customer checkout and order tracking, owner restaurant management, courier registration and delivery completion, operator console, auth, payments, and a fullstack runtime on Cloudflare Containers. The gap is no longer "build the whole marketplace." The gap is the narrow operational layer required to safely onboard the first 3-5 restaurants and manually supervise every order end-to-end.

Research found several pilot blockers in the current codebase. The fullstack admin server functions in `crates/app/src/server_fns/admin.rs` bypass the `NodeOperator`/blocked-user checks that already exist on the `/api/*` handlers. Restaurant onboarding currently stops at name/address/phone and does not capture operating hours, support contacts, or payout expectations. There is no persistent order audit trail beyond `orders.updated_at`, no manual refund/reconciliation record, no menu stop-list capability, and operator metrics do not yet expose the pilot KPIs called out for first-restaurant operations.

This track closes only those operational gaps: secure roles and access, restaurant operating profile + stop-list management, manual operator recovery flows, persistent lifecycle history, pilot analytics, and the written playbooks/onboarding packet needed for white-glove launch.

## Acceptance Criteria

- [ ] Fullstack operator/admin server functions require an active `NodeOperator` user, and blocked users are denied on all pilot-critical owner/operator/courier actions.
- [ ] Restaurant onboarding stores and exposes a pilot operating profile: zone, hours, restaurant support contact, intake toggle, payout basis / merchant-of-record note, and menu item availability for stop-list handling.
- [ ] Operator tooling can manually recover critical orders: assign or reassign courier, mark restaurant unavailable, cancel with reason, and record manual refund/dispute outcomes without losing order context.
- [ ] Every pilot-critical order transition writes a persistent audit trail that can be rendered in the operator console and on the customer-facing tracking view.
- [ ] Pilot metrics expose at least: orders/day, acceptance rate, delivery time, cancel count, refund count, and restaurant payout basis.
- [ ] Automated tests cover the happy path and manual fallback path for `restaurant -> menu -> order -> confirm -> prepare -> ready -> delivery -> completion`, including at least one late/cancel/refund scenario.
- [ ] Written launch artifacts exist for first restaurants: an operator playbook, a restaurant onboarding packet, and explicit notes for manual payments/refunds/SLA/support handling.

## Dependencies

- `fullstack-migration_20260321` — current runtime shape and server function layout
- `auth-payments_20260320` — JWT verification, payments table, Stripe checkout/webhook flow
- `restaurant-onboarding_20260320` — owner CRUD and restaurant ownership model
- `courier-dispatch_20260320` — courier profile, auto-dispatch, delivery flow
- `admin-tools_20260320` — blocked users + dispute primitives
- `restaurant-orders_20260320` — owner-side order management
- `Dockerfile` + `wrangler.toml` / `wrangler.containers.jsonc` + `Makefile` deploy path

## Out of Scope

- Full Stripe Connect automation and automated restaurant payouts
- Multi-zone optimization, route scoring, batching, or advanced dispatch automation
- Native courier mobile apps or push notifications
- Self-serve mass restaurant acquisition beyond white-glove pilot onboarding
- Federation protocol or multi-node rollout

## Technical Notes

- Reuse the existing fullstack auth helpers in `crates/app/src/server_fns/auth.rs` and mirror the `get_active_user` / `NodeOperator` guard semantics already present in `crates/handlers/src/admin.rs`.
- Keep the current Rust domain boundaries: `crates/core` owns new pilot operations types + repository contracts, `crates/api` owns SQLite persistence, and `crates/app` owns owner/operator/courier UI flows.
- Add operational persistence instead of relying on transient UI state. The current schema has `orders.created_at` / `updated_at` and `payments`, but no durable order event history or manual ops ledger.
- Preserve the strict order state machine for normal paths, but add explicit operator-only recovery actions with structured reason fields and audit records so manual intervention is visible and testable.
- Extend existing operator metrics (`AdminMetrics`) rather than introducing a separate analytics stack for the first pilot.
