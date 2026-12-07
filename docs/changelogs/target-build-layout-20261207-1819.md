# Target build layout

- **Date:** 2026-12-07 18:19 (UTC+7)
- **Type:** build
- **Area/Module:** build
- **Rust reference:** n/a
- **Related:** [Target build layout todo](../todos/done/target-build-layout.md)

## What changed
- Added `scripts/build.ps1`.
- Added `target/debug/` and `target/releases/`.
- Configured the HTTP server executable as `server.exe` in both folders.
- The build script removes `.exe` and `.pdb` artifacts from source folders before building.

## Why / design notes
The layout separates checked debug builds from optimized release builds.

## Verification
- Ran `powershell -ExecutionPolicy Bypass -File scripts/build.ps1`.
- Built `target/debug/server.exe` and `target/releases/server.exe`.
- Both executables served `/health` and returned `ok`.
- Confirmed source directories contain no `.exe` or `.pdb` build artifacts.

## Follow-ups
- None.
