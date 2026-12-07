# Remove internal documentation links

- **Date:** 2026-12-07 18:36 (UTC+7)
- **Type:** docs
- **Area/Module:** public documentation
- **Rust reference:** n/a
- **Related:** [todo](../todos/done/remove-internal-doc-links.md)

## What changed
- Removed links to internal agent and porting documents, and the reference-checkout guidance, from `README.md` and `CONTRIBUTION.md`.

## Why / design notes
- Keep the public-facing project and contribution docs focused on contributor-facing information.

## Verification
- Confirmed `README.md` and `CONTRIBUTION.md` contain no mentions of `AGENTS.md`, `PORTING.md`, or `/_ref`.
- `git diff --check` passed.

## Follow-ups
- None.
