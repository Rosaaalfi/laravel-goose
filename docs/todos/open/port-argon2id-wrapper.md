# Port Argon2id Wrapper
- **Status:** open
- **Priority:** P0
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** -
- **Phase:** 2
- **Depends on:** [HTTP](port-http-and-goose-http.md)
## Goal
Replace the spike with safe Goose password hashing wrappers and tests.
## Checklist
- [ ] Hide raw externs from framework code
- [ ] Add length and parameter configuration
- [ ] Add round-trip, wrong-password, salt, known-answer, and edge tests
- [ ] Wipe buffers and avoid password/hash logging
## Acceptance
Argon2 wrapper passes all required debug tests.
## Notes
- Spike: [argon2_spike.goose](../../crypto/argon2_spike.goose)
