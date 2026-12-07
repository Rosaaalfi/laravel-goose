# Port Database ORM and Migrations
- **Status:** open
- **Priority:** P0
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** -
- **Phase:** 2
- **Depends on:** [Auth](port-auth-and-password-hashing.md)
## Goal
Port database access, ORM behavior, and migrations, starting with SQLite on Windows.
## Checklist
- [x] Choose target database/driver: SQLite
- [x] Verify goose-sqlite v0.0.4 on Windows
- [ ] Add audited C driver interop
- [ ] Port model/query/migration core
- [ ] Port database suite tests
## Acceptance
Database suite passes on the selected driver.
## Notes
- Database driver requires a decision before implementation.
