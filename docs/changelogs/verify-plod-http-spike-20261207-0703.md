# Verify Plod and goose-http packages

- **Date:** 2026-12-07 07:03 (UTC+7)
- **Type:** test
- **Area/Module:** http, routing
- **Rust reference:** n/a
- **Related:** [HTTP todo](../todos/open/port-http-and-goose-http.md), [Closed compatibility issue](../issues/closed/plod-http-package-compatibility.md)

## What changed
- Added `tests/plod_http_spike.goose` using goose-http v0.5.20 and Plod v0.5.13.
- Configured the live probe on port 18080.

## Why / design notes
The package spike validates package fetching, native C compilation, route matching, and response output before framework integration.

## Verification
- `goose fetch tests/plod_http_spike.goose`: package fetch succeeded.
- `goose check tests/plod_http_spike.goose`: succeeded.
- `goose build --debug tests/plod_http_spike.goose`: built `tests/plod_http_spike.exe`.
- Live GET `/hello/goose` returned `HTTP/1.1 200 OK` with body `Hello, goose`.

## Follow-ups
- Complete project HTTP configuration and route/middleware adapters.
- Port HTTP framing/static-file/security tests.
