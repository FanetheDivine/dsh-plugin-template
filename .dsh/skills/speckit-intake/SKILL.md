---
name: speckit-intake
description: Record mid-flow defects, requirement changes, and new requests in issues.md, classify them, and route to speckit-converge or speckit-specify.
metadata:
  author: dsh-plugin-template
  source: local
---

# Issue Intake

Record mid-flow defects, requirement adjustments, and new requests in `FEATURE_DIR/issues.md`, then route each item to `/speckit-converge` or `/speckit-specify`.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Prerequisite

Run `git branch --show-current` in the worktree. The branch MUST have the form `<type>/<NNN>-<name>`; take the part after the last `/`; it MUST
match `^[0-9]{3,}-`. The feature directory `FEATURE_DIR` is `specs/<that part>/`. When it does
not match, stop and tell the user to run `/speckit-worktree-create` first.

The issue log path is `FEATURE_DIR/issues.md`.

## Record Format

Use a single Markdown table in `FEATURE_DIR/issues.md`:

```markdown
| ID | Date | Summary | Classification | Route | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- |
```

Rules:

- **ID**: Zero-padded sequence `I-001`, `I-002`, ... computed as `max(existing) + 1`. IDs strictly increase and are never reused.
- **Deduplication**: When the same issue is reported again, update the existing row's `Date` and `Notes` while preserving its `ID`.
- **Public references**: Use repository-relative paths and public URLs only.

## Classification & Routing

Assign one `Classification` value per row:

| Classification | Criteria | Route |
| --- | --- | --- |
| `Implementation Gap` | Behavior deviates from the spec | Run `/speckit-converge` |
| `Spec Mismatch` | Behavior matches the spec, while the spec deviates from user intent | Run `/speckit-specify` to revise the spec |
| `New Requirement` | Capability absent from the current spec | Run `/speckit-specify` to add the requirement |
| `Out of Scope` | Unrelated to the active feature | Record as `Deferred` with follow-up notes |

When the classification is unclear, ask the user one brief clarifying question before routing.

## Status Values

| Status | Meaning |
| --- | --- |
| `Open` | Recorded and awaiting routing |
| `Routed` | Dispatched to `/speckit-converge` or `/speckit-specify` |
| `Resolved` | Remediation or spec update completed |
| `Deferred` | Out of scope or intentionally postponed |

## Workflow

1. **Split**: Separate distinct defects and new requirements into individual rows.
2. **Record**: Append or update rows in `FEATURE_DIR/issues.md` before changing code or spec files.
3. **Classify & Route**: Set `Classification`, `Route`, and `Status`, then hand off to `/speckit-converge` or `/speckit-specify` as routed.
4. **Update Status**: Mark the row `Resolved` once the routed follow-up finishes, or `Deferred` when postponed.

## Output

Report the added or updated issue `ID`, `Classification`, `Status`, and `Route`.
