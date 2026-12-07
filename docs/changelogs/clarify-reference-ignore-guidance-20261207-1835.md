# Clarify contribution reference guidance

- **Date:** 2026-12-07 18:35 (UTC+7)
- **Type:** docs
- **Area/Module:** contribution guide
- **Rust reference:** n/a
- **Related:** [todo](../todos/done/align-contribution-reference-guidance.md)

## What changed
- Clarified that `/_ref/rust-framework` is read-only and the existing `/_ref/*` ignore rule should remain unchanged.

## Why / design notes
- The committed `.gitignore` already contained `/_ref/*`; this change does not add or modify that rule.
- The guidance follows `AGENTS.md`.

## Verification
- Compared `.gitignore` with `HEAD:.gitignore`; the existing reference rule is unchanged.
- Checked the contribution wording and `git diff --check`.

## Follow-ups
- None.
