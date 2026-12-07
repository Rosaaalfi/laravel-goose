# Port Queue
- **Status:** open
- **Priority:** P1
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** -
- **Phase:** 2
- **Depends on:** [Database](port-database-orm-migrations.md)
## Goal
Port queue jobs, workers, drivers, and scheduling behavior.
## Checklist
- [ ] Define job and result ADTs
- [ ] Implement typed worker queues
- [ ] Port database/Redis/SQS decisions
- [ ] Port queue suite tests
## Acceptance
Queue suite and worker tests pass.
## Notes
- Rust reference: `_ref/rust-framework/crates/queue`
