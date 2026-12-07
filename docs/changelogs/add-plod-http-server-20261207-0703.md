# Add Plod HTTP server entry

- **Date:** 2026-12-07 07:03 (UTC+7)
- **Type:** feature
- **Area/Module:** http
- **Rust reference:** n/a
- **Related:** [HTTP todo](../todos/done/port-http-and-goose-http.md), [Compatibility issue](../issues/closed/plod-http-package-compatibility.md)

## What changed
- Added `http/server.goose` using goose-http v0.5.20 and Plod v0.5.13.
- Added a parameterized `/hello/:name` route and text response.
- Added a minimal server configuration on port 18080.

## Why / design notes
The package integration replaces a framework-owned HTTP socket/parser with the selected Goose packages. It preserves static route blocks and typed worker lanes from the package API.

## Verification
- `goose format http/server.goose`: succeeded.
- `goose check http/server.goose`: succeeded.
- `goose build --debug http/server.goose`: built `http/server.exe`.
- Live GET `/hello/goose`: returned `Hello, goose`.

## Follow-ups
- Routing and middleware parity work.
- Session/cookie/CSRF, validation, and auth decisions.
