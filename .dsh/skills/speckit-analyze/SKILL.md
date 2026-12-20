---
name: "speckit-analyze"
description: "Perform a non-destructive cross-artifact consistency and quality analysis across spec.md, plan.md, and tasks.md after task generation."
---

# Analyze Artifacts

Run a read-only consistency and quality check across `spec.md`, `plan.md`, `tasks.md`, and `data-model.md` before implementation. Keep all repository files untouched.

## Steps

1. Resolve `FEATURE_DIR=specs/<segment>/` from the segment after the last `/` of `git branch --show-current`:
   - Stop and instruct the user to run `/speckit-worktree-create` when the segment fails to match `^[0-9]{3,}-`.
   - Stop and point to `/speckit-specify`, `/speckit-plan`, or `/speckit-tasks` when `FEATURE_DIR/spec.md`, `FEATURE_DIR/plan.md`, or `FEATURE_DIR/tasks.md` is missing.

2. Read `spec.md`, `plan.md`, `tasks.md`, `.specify/constitution.md`, and `data-model.md` when present.

3. Collect up to 50 high-signal findings and summarize any overflow:
   - **Duplication**: near-duplicate requirements needing consolidation.
   - **Ambiguity**: unquantified adjectives or unresolved placeholders such as `TODO` or `???`.
   - **Underspecification**: requirements missing measurable outcomes, stories lacking acceptance criteria, or tasks referencing undefined components.
   - **Constitution Alignment**: conflicts with any MUST principle or mandated gate. Mark every constitution conflict as **CRITICAL**.
   - **Coverage Gaps**: requirements or buildable success criteria with zero tasks, unmapped tasks, and constrained `Entity.field` entries in `data-model.md` lacking an explicit resolving `data-model.md` plus `Entity.field` citation in at least one implementing task.
   - **Inconsistency**: terminology drift, entity mismatches across spec and plan, conflicting requirements or task order, and task-stated field constraints contradicting `data-model.md`.

4. Assign severity:
   - **CRITICAL**: constitution MUST violation, missing core artifact, or zero-coverage requirement blocking baseline functionality.
   - **HIGH**: duplicate or conflicting requirement, ambiguous security or performance attribute, untestable criterion, missing or unresolved constrained-field citation, or contradictory task constraint.
   - **MEDIUM**: terminology drift, missing non-functional coverage, or underspecified edge case.
   - **LOW**: wording improvements or minor redundancy.

5. Output a compact Markdown report directly in the response:
   - Findings table: `| ID | Category | Severity | Location(s) | Summary | Recommendation |`
   - Requirement coverage table: `| Requirement Key | Has Task? | Task IDs | Notes |`
   - Constrained-field coverage table when `data-model.md` defines constrained fields.
   - Key metrics for total requirements, total tasks, coverage percentage, and critical count, followed by concise Next Actions.

6. Ask whether the user wants concrete remediation suggestions before making any edits.
