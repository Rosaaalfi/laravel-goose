# Verify goose-sqlite on Windows

- **Date:** 2026-12-07 07:03 (UTC+7)
- **Type:** test
- **Area/Module:** database
- **Rust reference:** `_ref/rust-framework/crates/database`
- **Related:** [Database todo](../todos/open/port-database-orm-migrations.md), [Closed SQLite issue](../issues/closed/sqlite-windows-feasibility.md)

## What changed
- Selected SQLite as the first database target.
- Added `tests/sqlite_spike.goose` using goose-sqlite v0.0.4.

## Why / design notes
SQLite provides the smallest verified local database path and the package is bundled with the SQLite amalgamation rather than depending on a system library.

## Verification
- `goose fetch tests/sqlite_spike.goose`: succeeded.
- `goose check tests/sqlite_spike.goose`: succeeded.
- `goose build --debug tests/sqlite_spike.goose`: built `tests/sqlite_spike.exe`.
- Executable inserted and read `hello`, and printed `sqlite spike ok`.

## Follow-ups
- Add migrations, ORM/query helpers, and lane-based database access.
