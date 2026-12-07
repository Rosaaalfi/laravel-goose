# Foundation utilities and config
- **Date:** 2026-12-07 06:48 (UTC+7)
- **Type:** feature
- **Area/Module:** src/util, src/config
- **Rust reference:** n/a
- **Related:** [Foundation todo](../todos/done/foundation-utils-config.md)
## What changed
- Added verified byte/string helpers.
- Added config file loading with Goose trailing-error convention.
- Added assertion-based utility and config tests.
## Why / design notes
Foundation stays small and uses `u8[:]`, builders, `u8[]`, and `return err from` behavior where verified.
## Verification
- `goose check` passed for main and both test roots.
- `goose run --debug src/util_test.goose` passed.
- `goose run --debug src/config_test.goose` passed.
## Follow-ups
- Phase 2 HTTP and authentication dependencies.
