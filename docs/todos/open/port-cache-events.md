# Port Cache and Events
- **Status:** open
- **Priority:** P1
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** -
- **Phase:** 2
- **Depends on:** [Database](port-database-orm-migrations.md)
## Goal
Port cache repositories and event dispatch/listeners.
## Checklist
- [ ] Port cache API and stores
- [ ] Define event ADTs
- [ ] Port event dispatch
- [ ] Add focused tests
## Acceptance
Cache and event parity tests pass.
## Notes
- Rust references: `crates/cache`, `crates/events`
