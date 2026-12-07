# Port HTTP and goose-http
- **Status:** done
- **Priority:** P0
- **Created:** 2026-12-07 06:48 (UTC+7)
- **Completed:** 2026-12-07 07:03 (UTC+7)
- **Phase:** 2
- **Depends on:** [Phase 1 Foundation](../../todos/done/foundation-utils-config.md)
## Goal
Integrate verified Plod and goose-http packages, with only project-specific adapters and parity tests.
## Checklist
- [x] Confirm package imports with Goose v2026.5
- [x] Add project HTTP configuration
- [x] Port request routing, middleware, and response adapters
- [ ] Add HTTP framing, static file, and security parity tests
## Acceptance
Debug HTTP black-box tests pass and minimum security limits are enforced.
## Notes
- HTTP decision: [PORTING.md](../../PORTING.md)
