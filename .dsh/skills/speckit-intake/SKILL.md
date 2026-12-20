---
name: speckit-intake
description: Record mid-flow defects, requirement changes, and new requests in issues.md, classify them, and route to speckit-converge or speckit-specify.
---

# Issue Intake

Record mid-flow defects, requirement adjustments, and new requests in `specs/<NNN>-<name>/issues.md`, then route each item before editing code or spec files.

## Steps

1. Resolve `FEATURE_DIR=specs/<segment>/` and `FEATURE_DIR/issues.md` from the segment after the last `/` of `git branch --show-current`. Stop and instruct the user to run `/speckit-worktree-create` when the segment fails to match `^[0-9]{3,}-`.

2. Split distinct items and record them in a single Markdown table in `FEATURE_DIR/issues.md` with columns `| ID | Date | Summary | Classification | Route | Status | Notes |`:
   - Assign strictly increasing unique IDs starting at `I-001`.
   - Update `Date` and `Notes` on the existing row when an identical issue is reported again.
   - Use repository-relative paths and public URLs.
   - Use `Open`, `Routed`, `Resolved`, or `Deferred` for `Status`.

3. Classify and route each row. Ask one brief question when classification is unclear:
   - `Implementation Gap`: behavior deviates from the spec. Route to `/speckit-converge`.
   - `Spec Mismatch`: spec deviates from user intent. Route to `/speckit-specify`.
   - `New Requirement`: capability is absent from the spec. Route to `/speckit-specify`.
   - `Out of Scope`: item falls outside this feature. Mark `Deferred` with follow-up notes.

4. Set `Status` to `Resolved` once the routed follow-up finishes, and report each added or updated `ID`, `Classification`, `Status`, and `Route`.
