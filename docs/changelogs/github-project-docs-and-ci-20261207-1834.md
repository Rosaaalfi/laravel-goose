# GitHub project documentation and CI

- **Date:** 2026-12-07 18:34 (UTC+7)
- **Type:** docs
- **Area/Module:** project documentation and CI
- **Rust reference:** n/a
- **Related:** [todo](../todos/done/github-project-docs-and-ci.md)

## What changed
- Added `README.md`, `CONTRIBUTION.md`, and the MIT `LICENSE`.
- Added Windows CI for Goose checks, debug tests, feasibility spikes, and debug/release server builds.
- Added GitHub Releases publishing for `v*` tags.
- Removed the blanket docs ignore rule so project records can be tracked.
- Corrected the documented HTTP port and SQLite feasibility status in `docs/PORTING.md`.

## Why / design notes
- The README distinguishes working examples and feasibility spikes from unfinished framework features.
- CI downloads the pinned Goose v2026.5 archive and verifies it against the upstream SHA-256 manifest.
- The release workflow publishes the Windows x64 executable produced by the existing build script.

## Verification
- `goose check src/main.goose` and `goose check http/server.goose` passed.
- Routing, validation, and cookie tests passed with `goose run --debug`.
- SQLite and Argon2id feasibility spikes built and ran successfully with `--debug`.
- `scripts/build.ps1` produced `target/debug/server.exe` and `target/releases/server.exe`.
- Workflow YAML parsed; `git diff --check` passed. A hosted GitHub Actions run was not available locally.

## Follow-ups
- None.
