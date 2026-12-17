---
name: speckit-intake
description: Record mid-flow defects, requirement changes, and new requests from the user, subagent reports, or self-discovery as tracked issues in issues.md, classify them, and route to speckit-converge or speckit-specify. Use when receiving reports mid-flow, reclassifying, withdrawing, waiving, or auditing issues before finish.
metadata:
  author: dsh-plugin-template
  source: local
---

# Issue Intake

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

## Ownership

- This skill is the **sole writer** of `FEATURE_DIR/issues.md`. All other commands treat it as read-only.
- Write to `issues.md` **before** modifying code, `spec.md`, `plan.md`, or `tasks.md`. If routing fails or the user pauses, the issue stays recorded with status `Open`.

## Record Format

When `FEATURE_DIR/issues.md` does not exist, create it with a top comment stating it is maintained exclusively by `speckit-intake` and read-only for other commands.

Use a single Markdown table with these columns:

```markdown
| ID | Date | Phase | Observed | Expected | Classification | Route | Target | Status | Notes | Artifacts |
```

Rules:

- **ID**: Zero-padded sequence `I-001`, `I-002`, ... computed as `max(existing) + 1`. IDs strictly increase and are never reused.
- **Deduplication**: When the same observation and target are reported again, merge into the existing row, update `Date`, and preserve the original `ID`.
- **Public references**: Use repository-relative paths and public URLs only.

## Classification & Routing

Assign exactly one `Classification` value:

| Classification | Criteria | Route |
| --- | --- | --- |
| `Implementation Gap` | Behavior deviates from the spec text | Run `/speckit-converge`; appended task descriptions MUST cite the issue `ID` |
| `Spec Mismatch` | Behavior matches the spec, but the spec does not match user intent | Run `/speckit-specify` to revise affected requirements in place, then run `clarify` -> `plan` -> `tasks` |
| `New Requirement` | Capability not covered by the current spec | Run `/speckit-specify` to append user stories and requirements to the active spec without creating a new spec directory or branch, then run `clarify` -> `plan` -> `tasks` |
| `Out of Scope` | Unrelated to the active feature | Defer; record ownership and user-decided scheduling in `Notes` |
| `Pending` | Cannot classify reliably | Ask the user one clarifying question before routing |

Classification constraints:

- Defects MUST be classified as either `Implementation Gap` or `Spec Mismatch`.
- Keep the two `/speckit-specify` routes distinct: edit existing requirements under `Spec Mismatch`; append new requirements under `New Requirement`. If the edit contradicts the classification, reclassify first.

## Status Lifecycle

Use one of these exact `Status` values:

| Status | Meaning |
| --- | --- |
| `Open` | Recorded and awaiting classification, routing, or resolution |
| `Routed` | Dispatched to `/speckit-converge` or `/speckit-specify` |
| `Resolved` | Remediation task completed or spec revision approved |
| `Waived` | Explicitly waived by the user with date and reason in `Notes` |
| `Withdrawn` | Cancelled by the user with date and reason in `Notes`; row preserved |

## Workflow

1. **Split**: Separate defects and new requirements. When a message contains both, create two issues with distinct IDs. Accept reports from any source: the user, subagent reports, and defects the Agent discovers itself.
2. **Record**: Append or merge rows in `FEATURE_DIR/issues.md` with initial status `Open`.
3. **Target**: Fill `Target` with affected `FR-###`, `SC-###`, `US/AC`, or task IDs. When a report invalidates unexecuted original tasks in `tasks.md`, `Target` MUST include those task IDs. If no target can be identified, re-evaluate the classification.
4. **Classify & Route**: Set `Classification` and `Route`, invoke the target command with the issue `ID` and `Target`, and update `Status` to `Routed`. Update `Status` to `Resolved` once the remediation task completes or the spec revision passes review.

## Corrections, Withdrawals & Reverts

- **Reclassify**: Keep the original `ID`, overwrite `Classification` and `Route`, append `<Date> Reclassified: <old> -> <new> (<reason>)` to `Notes`, reset `Status` to `Open`, and re-route.
- **Withdraw**: Set `Status` to `Withdrawn`, record the date and reason in `Notes`, and keep the row intact.
- **Spec rollback**: When a withdrawn or reclassified issue already modified `spec.md`, ask the user to keep or revert the spec change. To revert, run `/speckit-specify` again and record the choice and outcome in `Notes`.
- **Partial rollback of committed tasks**: When one or more tasks inside a committed phase are invalidated or superseded, do not run `git revert` on that phase commit. Record and route the change via `/speckit-intake` (to `/speckit-specify` or `/speckit-converge`) so a new pending phase removes or revises the code in a forward commit.
- **Whole-phase revert tracking**: Only when an entire committed phase is discarded with no downstream dependency and reverted via `git revert --no-commit <sha>`, preserve the original `[X]` phase history in `tasks.md` along with `issues.md` and `spec.md` records before committing the standalone revert commit. Record both the original commit and the revert commit in `Notes` and `Artifacts`.
- **Waive**: When the user waives an issue, set `Status` to `Waived` and record the date and reason in `Notes`.

## Finish Audit

When auditing before `/speckit-worktree-finish`, list every `Open` issue with its `ID`, `Classification`, and `Target`. Finish proceeds only after all `Open` issues are resolved or marked `Waived`.

## Output

Report the added or updated issue `ID`, `Classification`, `Status`, and `Route`.
