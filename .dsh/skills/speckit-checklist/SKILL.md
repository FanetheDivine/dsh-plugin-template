---
name: "speckit-checklist"
description: "Generate a custom checklist for the current feature based on user requirements."
---

# Generate Requirements Checklist

Generate or append a domain-specific requirements-quality checklist at `specs/<NNN>-<name>/checklists/[domain].md`. Checklists evaluate whether **requirements** are complete, clear, consistent, measurable, and cover edge cases—never whether code or implementation works.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` from the current branch `<type>/<NNN>-<name>`.

2. Read `.specify/templates/checklist-template.md`, `.specify/constitution.md`, `spec.md`, `plan.md`, and `tasks.md` (if present).

3. If the user's intent has material ambiguity (scope, risk focus, depth, audience, or exclusions), ask up to 3 concise clarifying questions (plus at most 2 targeted follow-ups if major scenario gaps remain; max 5 total). Use an `Option | Candidate | Why It Matters` table (A–E) when discrete options fit; skip already-clear dimensions.

4. Create or append to `FEATURE_DIR/checklists/[domain].md` (short domain filename such as `ux.md`, `api.md`, `security.md`) following the template:
   - Append-only when the file exists; continue sequential `CHK###` IDs from the last item and never delete or modify existing items.
   - Leave every generated item unchecked (`- [ ] CHK### ...`); checkboxes are reviewer-owned and indicate requirements-quality approval, not implementation completion.
   - Write items as questions testing what is specified (completeness, clarity, consistency, measurability, coverage across primary/alternate/exception/recovery/NFR scenarios); prohibit implementation-testing verbs (`Verify`, `Test`, `Confirm`, `Check` behavior/UI/code).
   - Include traceability tags on ≥80% of items: `[Spec §X.Y]`, `[Gap]`, `[Ambiguity]`, `[Conflict]`, or `[Assumption]`.
   - Consolidate duplicates and prioritize by risk if candidates exceed 40.

5. Report the checklist path, item count, created/appended status, and selected focus areas.
