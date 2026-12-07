# Fix Goose CI archive discovery

- **Date:** 2026-12-07 18:40 (UTC+7)
- **Type:** fix
- **Area/Module:** GitHub Actions
- **Rust reference:** n/a
- **Related:** [issue](../issues/closed/goose-ci-cannot-find-nested-executable.md), [todo](../todos/done/fix-goose-ci-release-layout.md)

## What changed
- Updated `.github/workflows/ci.yml` to locate `goose.exe` recursively and add its containing directory to `GITHUB_PATH`.

## Why / design notes
- The Goose v2026.5 Windows release archive nests its files in `goose-v2026.5-windows-x64/`.

## Verification
- Downloaded the official archive and `SHA256SUMS`; the archive checksum matched and recursive discovery found the nested `goose.exe`.
- Workflow YAML parsed and `git diff --check` passed.

## Follow-ups
- None.
