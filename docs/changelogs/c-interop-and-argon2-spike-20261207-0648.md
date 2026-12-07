# C interop and Argon2 spike
- **Date:** 2026-12-07 06:48 (UTC+7)
- **Type:** build
- **Area/Module:** tests/c_spike, crypto/argon2_spike
- **Rust reference:** `_ref/rust-framework/crates/core/src/hash/mod.rs`
- **Related:** [Argon2 todo](../todos/open/port-argon2id-wrapper.md)
## What changed
- Vendored P-H-C Argon2 at commit `f57e61e19229e23c4445b85494dbf7c07de721cb`.
- Added a trivial C sidecar spike and Argon2 hash/verify C shim.
- Added `argon2_spike.goose` for CSPRNG, hash, and verify checks.
## Why / design notes
Argon2 remains unintegrated until Phase 2. The sidecar passes slices and string builders using the verified Goose C ABI.
## Verification
- `goose build --debug tests/c_spike.goose` and executable passed.
- `goose build --debug crypto/argon2_spike.goose` passed.
- `crypto/argon2_spike.exe` printed `Argon2id spike ok`.
## Follow-ups
- Replace raw extern spike with a safe wrapper and required test vectors.
