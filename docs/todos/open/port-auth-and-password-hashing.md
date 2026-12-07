# Port Auth and Password Hashing
- **Status:** open
- **Priority:** P0
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** -
- **Phase:** 2
- **Depends on:** [Session Cookies and CSRF](port-session-cookies-csrf.md), [Argon2id Wrapper](port-argon2id-wrapper.md)
## Goal
Port authentication, password reset, verification, and Argon2id-backed hashing.
## Checklist
- [ ] Implement auth providers and login state
- [ ] Integrate Argon2 wrapper
- [ ] Decide legacy bcrypt compatibility
- [ ] Port authentication tests
## Acceptance
Auth behavior passes tests and no bcrypt implementation remains unless approved.
## Notes
- Hashing issue: [Legacy bcrypt compatibility](../../issues/open/legacy-bcrypt-compatibility.md)
