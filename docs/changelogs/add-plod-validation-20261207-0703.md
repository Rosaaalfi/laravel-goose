# Add Plod query validation

- **Date:** 2026-12-07 07:03 (UTC+7)
- **Type:** feature
- **Area/Module:** validation
- **Rust reference:** `_ref/rust-framework/crates/http/src/validation`
- **Related:** [Validation todo](../todos/done/port-validation.md)

## What changed
- Added a required integer query extractor to `/api/validate`.
- Added `tests/validation_test.goose` for valid, missing, and malformed values.

## Why / design notes
Plod extractors produce the package's stable `invalid_parameter` JSON error shape and end the route on failure.

## Verification
- `goose run --debug tests/validation_test.goose`: `validation test ok`.
- Live valid query: `count=7`.
- Live missing query: `400` JSON with `count: required`.
- `goose build --debug http/server.goose`: succeeded.

## Follow-ups
- Port session/cookies/CSRF behavior.
