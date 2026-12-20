---
name: "speckit-tasks"
description: "Generate an actionable, dependency-ordered tasks.md for the feature based on available design artifacts."
---

# Generate Tasks

Generate `specs/<NNN>-<name>/tasks.md` organized by phase and user story from the feature's design artifacts.

## Steps

1. Resolve `FEATURE_DIR=specs/<segment>/` from the segment after the last `/` of `git branch --show-current`:
   - Stop and instruct the user to run `/speckit-worktree-create` when the segment fails to match `^[0-9]{3,}-`.
   - Stop and point to `/speckit-specify` or `/speckit-plan` when `FEATURE_DIR/spec.md` or `FEATURE_DIR/plan.md` is missing.

2. Read `plan.md`, `spec.md`, `.specify/templates/tasks-template.md`, `.specify/constitution.md`, and existing files under `FEATURE_DIR` including `data-model.md`, `contracts/`, `research.md`, and `quickstart.md`.

3. Write `FEATURE_DIR/tasks.md` following the template:
   - Order phases as Setup, Foundational prerequisites, one independently testable phase per User Story in priority order, and final Polish.
   - Include story dependencies, parallel execution notes, and MVP scope.
   - Format every task line as `- [ ] T001 [P?] [USn?] Description with exact file path`.
   - Assign sequential IDs starting at `T001`.
   - Add `[P]` only when tasks touch different files and have all prerequisites satisfied.
   - Add `[USn]` strictly on tasks inside User Story phases.
   - Place test tasks before their corresponding implementation tasks in accordance with `.specify/constitution.md` Principle II.
   - Cite `data-model.md` and each exact `Entity.field` in at least one implementing task whenever `data-model.md` defines constrained fields. State additional task-specific narrowing only when it extends the canonical rule consistently.
   - Verify every task has an exact file path and every constrained-field citation resolves.

4. Report `FEATURE_DIR/tasks.md` and total task count.
