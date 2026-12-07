# Port Routing and Middleware
- **Status:** done
- **Priority:** P0
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** 2026-12-07 07:03 (UTC+7)
- **Phase:** 2
- **Depends on:** [HTTP](port-http-and-goose-http.md)
## Goal
Port route matching and ordered middleware with static Goose structures.
## Checklist
- [x] Define route and middleware types
- [x] Implement static route lookup
- [x] Port request pipeline
- [x] Port Rust HTTP route tests
## Acceptance
Health, scoped status, parameter routes, and missing routes pass package-backed debug tests.
## Notes
- Rust reference: `_ref/rust-framework/crates/http/src/routing`
