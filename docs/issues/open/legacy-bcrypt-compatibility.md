# Legacy bcrypt compatibility
- **Status:** open
- **Severity:** high
- **Category:** question
- **Opened:** 2026-12-07 06:48 (UTC+7)
- **Closed:** -
- **Related:** [Auth todo](../../todos/open/port-auth-and-password-hashing.md), [Hashing recon](../../PORTING.md)
## Description
The Rust reference stores bcrypt hashes and may have existing users with `$2a$`, `$2b$`, or `$2y$` password values. The Phase 2 port must decide whether to verify these hashes and rehash to Argon2id after successful login.
## Reproduction
Inspect `_ref/rust-framework/crates/core/src/hash/mod.rs` and `_ref/rust-framework/tests/hashing.rs`.
## Analysis / Workaround
No compatibility mode is added to avoid silently retaining bcrypt. The new Argon2id wrapper is independent and will reject non-Argon2 hashes until this decision is resolved.
## Resolution
Pending user decision. Do not implement legacy verification until approved.
