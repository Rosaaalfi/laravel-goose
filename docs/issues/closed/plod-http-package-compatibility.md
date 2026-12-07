# Plod and goose-http package compatibility

- **Status:** closed
- **Severity:** blocker
- **Category:** build
- **Opened:** 2026-12-07 07:03 (UTC+7)
- **Closed:** 2026-12-07 07:03 (UTC+7)
- **Related:** [HTTP todo](../../todos/open/port-http-and-goose-http.md), [Selection changelog](../../changelogs/select-http-framework-20261207-0703.md)

## Description
The selected packages must compile and run with the installed Goose v2026.5 toolchain and MSVC C compiler before any framework HTTP integration proceeds.

## Reproduction
Run `goose fetch tests/plod_http_spike.goose`, `goose check tests/plod_http_spike.goose`, and `goose build --debug tests/plod_http_spike.goose`.
Runtime probe: `curl.exe http://127.0.0.1:18080/hello/goose`.

## Analysis / Workaround
No workaround is selected yet. The package versions are goose-http v0.5.20 and Plod v0.5.13.

## Resolution
Resolved. `goose fetch`, `goose check`, and `goose build --debug` succeeded with goose-http v0.5.20 and Plod v0.5.13 under Goose v2026.5 and MSVC. A live probe on port 18080 returned `HTTP/1.1 200 OK`, `Content-Type: text/plain; charset=utf-8`, and body `Hello, goose`.
