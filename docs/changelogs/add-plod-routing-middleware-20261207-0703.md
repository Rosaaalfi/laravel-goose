# Add Plod routing and middleware

- **Date:** 2026-12-07 07:03 (UTC+7)
- **Type:** feature
- **Area/Module:** http/router
- **Rust reference:** `_ref/rust-framework/crates/http/src/routing`
- **Related:** [Routing todo](../todos/done/port-routing-and-middleware.md), [HTTP changelog](add-plod-http-server-20261207-0703.md)

## What changed
- Added health, scoped `/api/status`, and parameterized `/hello/:name` routes.
- Wrapped the route block in `plod::timed(..., false)`.
- Added `tests/routing_test.goose` using `plod::serve_one`.

## Why / design notes
Plod provides static route and scope matching with middleware blocks; no framework-owned router or closure table was added.

## Verification
- `goose run --debug tests/routing_test.goose`: `routing test ok`.
- `goose build --debug http/server.goose`: succeeded.
- Live `/health`, `/api/status`, `/hello/goose`: returned `ok`, `ready`, and `Hello, goose`.

## Follow-ups
- Port validation, session/cookies/CSRF, and auth.
