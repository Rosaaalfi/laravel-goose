# Target build layout

- **Status:** done
- **Priority:** P1
- **Created:** 2026-12-07 18:19 (UTC+7)
- **Completed:** 2026-12-07 18:19 (UTC+7)
- **Phase:** 1
- **Depends on:** none

## Goal
Place the HTTP server builds in stable debug and release directories.

## Checklist
- [x] Create `target/debug/`
- [x] Create `target/releases/`
- [x] Add a reproducible Windows build script
- [x] Verify debug and release executables

## Acceptance
Build script writes `server.exe` to the two requested directories.

## Notes
- Changelog: [Target build layout](../changelogs/target-build-layout-20261207-1819.md)
