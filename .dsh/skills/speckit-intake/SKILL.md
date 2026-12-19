---
name: speckit-intake
description: Record mid-flow defects, requirement changes, and new requests in issues.md, classify them, and route to speckit-converge or speckit-specify.
---

# Issue Intake

Record mid-flow defects, requirement adjustments, and new requests in `specs/<NNN>-<name>/issues.md`, then route each item before editing code or spec files.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` and `FEATURE_DIR/issues.md` from the current branch `<type>/<NNN>-<name>`.

2. Split distinct items and record them in a single Markdown table in `FEATURE_DIR/issues.md` (`| ID | Date | Summary | Classification | Route | Status | Notes |`):
   - Assign strictly increasing IDs (`I-001`, `I-002`, ...); never reuse IDs.
   - Deduplicate repeated reports by updating `Date` and `Notes` on the existing row.
   - Use repository-relative paths and public URLs only.
   - Valid `Status` values: `Open`, `Routed`, `Resolved`, `Deferred`.

3. Classify and route each row (ask one brief question if unclear):
   - `Implementation Gap` (deviates from spec) → `/speckit-converge`
   - `Spec Mismatch` (spec deviates from user intent) → `/speckit-specify`
   - `New Requirement` (absent from spec) → `/speckit-specify`
   - `Out of Scope` (unrelated to this feature) → `Deferred` with follow-up notes

4. Update `Status` to `Resolved` when the routed follow-up finishes, and report each added or updated `ID`, `Classification`, `Status`, and `Route`.
