# Fix Goose CI archive discovery

- **Status:** done
- **Priority:** P1
- **Created:** 2026-12-07 18:40 (UTC+7)
- **Completed:** 2026-12-07 18:40 (UTC+7)
- **Phase:** 1
- **Depends on:** none

## Goal
Make Windows CI locate Goose in the actual v2026.5 archive layout.

## Checklist
- [x] Find `goose.exe` recursively after archive extraction.
- [x] Verify archive discovery and workflow syntax; close the related issue.

## Acceptance
The install step adds the directory containing the extracted `goose.exe` to `GITHUB_PATH` regardless of archive nesting.

## Notes
[Goose CI archive discovery](../../changelogs/fix-goose-ci-archive-discovery-20261207-1840.md).
