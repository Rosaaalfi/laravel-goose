# Add Plod cookie support

- **Date:** 2026-12-07 07:03 (UTC+7)
- **Type:** feature
- **Area/Module:** session/cookies
- **Rust reference:** `_ref/rust-framework/src/cookie.rs`
- **Related:** [Session/cookie/CSRF todo](../todos/open/port-session-cookies-csrf.md), [Live framing issue](../issues/closed/live-cookie-set-framing.md)

## What changed
- Added cookie set and cookie read routes using Plod/goose-http APIs.
- Added `tests/cookie_test.goose` for set, read, missing-cookie, and invalid cookie fields.
- Used explicit `http::start`/`finish` framing for the live set-cookie response.

## Why / design notes
The package's own cookie test pattern is the verified response framing. Server-side sessions and CSRF remain outside the selected package's current public capability.

## Verification
- `goose run --debug tests/cookie_test.goose`: `cookie test ok`.
- Live Set-Cookie: `200 OK`, `Set-Cookie: theme=dark; Path=/api; HttpOnly`.
- Live Cookie echo: `200 OK`, `theme=dark`.
- `goose build --debug http/server.goose`: succeeded.

## Follow-ups
- Add an explicit session store and CSRF design.
