# Port Advanced Integrations
- **Status:** open
- **Priority:** P2
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** -
- **Phase:** 2
- **Depends on:** [Cache and Events](port-cache-events.md)
## Goal
Port scheduling, workflows, search, notifications, Redis, Reverb, and optional integrations.
## Checklist
- [ ] Inventory each integration's public behavior
- [ ] Implement or record exclusion
- [ ] Add focused parity tests
## Acceptance
Every advanced feature is ported or excluded in PORTING.md.
## Notes
- Rust references: `_ref/rust-framework/crates/{schedule,workflow,search,notifications,redis,reverb}`
