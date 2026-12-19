---
name: "speckit-analyze"
description: "Perform a non-destructive cross-artifact consistency and quality analysis across spec.md, plan.md, and tasks.md after task generation."
---

# Analyze Artifacts

Run a **read-only** consistency and quality check across `spec.md`, `plan.md`, `tasks.md`, and optional `data-model.md` before implementation. Do not modify any files.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` from the current branch `<type>/<NNN>-<name>`.

2. Read `spec.md`, `plan.md`, `tasks.md`, `.specify/constitution.md`, and `data-model.md` (if present).

3. Inspect artifacts for high-signal findings (cap at 50 findings; summarize overflow):
   - **Duplication**: near-duplicate requirements that should be consolidated.
   - **Ambiguity**: unquantified adjectives or unresolved placeholders (`TODO`, `???`, etc.).
   - **Underspecification**: requirements missing measurable outcomes, stories lacking acceptance criteria, or tasks referencing undefined components.
   - **Constitution Alignment**: any conflict with a MUST principle or mandated gate (always **CRITICAL**; never dilute or reinterpret the constitution).
   - **Coverage Gaps**: requirements or buildable success criteria with zero tasks, unmapped tasks, or (when `data-model.md` defines constrained fields) constrained `Entity.field` items lacking an explicit, resolving `data-model.md` + `Entity.field` citation in at least one implementing task.
   - **Inconsistency**: terminology drift, entity mismatch across spec/plan, conflicting requirements or task order, or task-stated field constraints contradicting `data-model.md`.

4. Assign severity:
   - **CRITICAL**: constitution MUST violation, missing core artifact, or zero-coverage requirement blocking baseline functionality.
   - **HIGH**: duplicate/conflicting requirement, ambiguous security/performance requirement, untestable criterion, missing/unresolved constrained-field citation, or contradictory task constraint.
   - **MEDIUM**: terminology drift, missing non-functional coverage, underspecified edge case.
   - **LOW**: wording improvements or minor redundancy.

5. Output a compact Markdown report (no file writes):
   - Findings table: `| ID | Category | Severity | Location(s) | Summary | Recommendation |`
   - Requirement coverage table: `| Requirement Key | Has Task? | Task IDs | Notes |` (plus a constrained-field coverage table when applicable)
   - Key metrics (total requirements, total tasks, coverage %, critical count) and concise Next Actions.

6. Ask whether the user wants concrete remediation suggestions; do not apply edits automatically.
