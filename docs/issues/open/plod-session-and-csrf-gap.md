# Plod session and CSRF gap

- **Status:** open
- **Severity:** high
- **Category:** design
- **Opened:** 2026-12-07 07:03 (UTC+7)
- **Closed:** -
- **Related:** [Session/cookie/CSRF todo](../../todos/open/port-session-cookies-csrf.md), [Plod selection](../../PORTING.md)

## Description
Plod v0.5.13 provides cookie parsing and building, but its public status does not include a session store or CSRF protection.

## Reproduction
The fetched package's README lists sessions and rate limiting as planned. No built-in session or CSRF module was found in the package source scan.

## Analysis / Workaround
Cookie support can be ported immediately. Session and CSRF require a separate explicit design and, for server-side sessions, a database-backed or lane-backed store.

## Resolution
Pending implementation and a target database decision.
