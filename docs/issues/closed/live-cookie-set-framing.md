# Live cookie set framing

- **Status:** closed
- **Severity:** medium
- **Category:** bug
- **Opened:** 2026-12-07 07:03 (UTC+7)
- **Closed:** 2026-12-07 07:03 (UTC+7)
- **Related:** [Session/cookie/CSRF todo](../../todos/open/port-session-cookies-csrf.md), [Cookie test](../../../tests/cookie_test.goose)

## Description
The first live cookie route emitted only a `Set-Cookie` field and curl reported HTTP/0.9. Socket-free cookie tests passed. The route used `plod::set_cookie` followed by `plod::text` inside `plod::timed`.

## Reproduction
Build `http/server.goose`, start it on port 18080, and GET `/api/cookie/set`.

## Analysis / Workaround
The package's own cookie tests use `http::start`, `plod::set_cookie`, and `http::finish` explicitly. Rebuild with that lower-level pattern and retry before deciding the issue is package or middleware-related.

## Resolution
Resolved by using the package-supported `http::start`, `plod::set_cookie`, and `http::finish` sequence. Live retry returned `HTTP/1.1 200 OK`, emitted `Set-Cookie: theme=dark`, and the cookie jar sent `Cookie: theme=dark` to `/api/cookie/show`.
