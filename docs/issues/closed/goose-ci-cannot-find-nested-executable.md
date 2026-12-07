# Goose CI cannot find executable in archive

- **Status:** closed
- **Severity:** medium
- **Category:** build
- **Opened:** 2026-12-07 18:40 (UTC+7)
- **Closed:** 2026-12-07 18:40 (UTC+7)
- **Related:** [changelog](../../changelogs/fix-goose-ci-archive-discovery-20261207-1840.md), [todo](../../todos/done/fix-goose-ci-release-layout.md)

## Description
The Windows CI install step assumes the Goose release archive extracts `goose.exe` directly into its destination. The actual archive has a nested layout, so the first hosted workflow run stops before checks.

## Reproduction
GitHub Actions run [47812143935](https://github.com/Rosaaalfi/laravel-goose/actions/runs/47812143935), install step:

```text
goose.exe not found in release archive
```

## Analysis / Workaround
Search the extracted archive recursively and add the executable's parent directory to `GITHUB_PATH`.

## Resolution
Updated the install step to recursively find `goose.exe` after extraction and add its containing directory to `GITHUB_PATH`. Verified against the v2026.5 release archive and SHA-256 manifest; the executable was found under `goose-v2026.5-windows-x64/`. See the [changelog](../../changelogs/fix-goose-ci-archive-discovery-20261207-1840.md).
