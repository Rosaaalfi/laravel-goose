# Port Session Cookies and CSRF
- **Status:** open
- **Priority:** P1
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** -
- **Phase:** 2
- **Depends on:** [Validation](port-validation.md)
## Goal
Port session, cookie, and CSRF behavior.
## Checklist
- [x] Implement cookie parsing/building
- [ ] Implement session state
- [ ] Implement CSRF protections
- [ ] Port relevant suite tests
## Acceptance
Cookie/session/CSRF parity tests pass.
## Notes
- Rust references: `src/cookie.rs`, HTTP session/CSRF modules
