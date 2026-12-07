# Project skeleton
- **Date:** 2026-12-07 06:48 (UTC+7)
- **Type:** feature
- **Area/Module:** foundation
- **Rust reference:** n/a
- **Related:** [Project skeleton todo](../todos/done/project-skeleton.md)
## What changed
- Created `src/`, `http/`, `crypto/`, `vendor/`, `tests/`, and documentation trees.
- Added `src/main.goose` with a banner.
## Why / design notes
The skeleton follows the repository layout in AGENTS.md and contains no Phase 2 module implementation.
## Verification
- `goose check src/main.goose` succeeded.
- `goose run --debug src/main.goose` printed the foundation banner.
- `goose build --debug src/main.goose` built `src/main.exe`.
## Follow-ups
- Utility/config foundation.
