# Reference recon
- **Date:** 2026-12-07 06:48 (UTC+7)
- **Type:** port
- **Area/Module:** Phase 0
- **Rust reference:** `_ref/rust-framework`
- **Related:** [Phase 0 recon todo](../todos/done/phase-0-recon.md)
## What changed
- Updated `docs/PORTING.md` with inventory, dependencies, hard-to-port constructs, hashing, HTTP decision, and build instructions.
- Added Phase 2 module todos.
## Why / design notes
Recon is complete before any framework module porting.
## Verification
- Toolchain and local language archive inspected.
- Rust Cargo and source trees scanned without modifying `_ref`.
## Follow-ups
- Resolve database driver and legacy bcrypt compatibility before Phase 2 auth/database work.
