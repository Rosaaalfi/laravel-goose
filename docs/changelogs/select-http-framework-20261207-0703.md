# Select Plod and goose-http

- **Date:** 2026-12-07 07:03 (UTC+7)
- **Type:** decision
- **Area/Module:** http, routing
- **Rust reference:** n/a
- **Related:** [HTTP todo](../todos/open/port-http-and-goose-http.md), [PORTING.md](../PORTING.md)

## What changed
- Selected `kaitk/goose-http@v0.5.20` as the HTTP transport.
- Selected `kaitk/plod@v0.5.13` as the application routing and middleware framework.
- Recorded `goose-wing` and `goose-edge` as outside the core framework dependency set.

## Why / design notes
Plod is the smallest existing Goose framework that supplies the Laravel-like application surfaces being ported, and it is designed on goose-http. Goose-wing and goose-edge are lower-level protocol infrastructure or gateway products, not application framework dependencies.

## Verification
- Reviewed package READMEs and package metadata available from GitHub.
- Confirmed Windows support and Goose v2026.5 compatibility statements.
- No package import or build test was run in this decision step.

## Follow-ups
- Fetch both packages and compile a minimal Phase 2 HTTP program before integration.
- Verify session, database, and rate-limit gaps against the selected package versions.
