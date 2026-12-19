---
name: "speckit-tasks"
description: "Generate an actionable, dependency-ordered tasks.md for the feature based on available design artifacts."
---

# Generate Tasks

Generate `specs/<NNN>-<name>/tasks.md` organized by phase and user story from the feature's design artifacts.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` from the current branch `<type>/<NNN>-<name>`.

2. Read `plan.md`, `spec.md`, `.specify/templates/tasks-template.md`, `.specify/constitution.md`, and any existing `data-model.md`, `contracts/`, `research.md`, and `quickstart.md` under `FEATURE_DIR`.

3. Write `FEATURE_DIR/tasks.md` following the template:
   - **Phases**: Phase 1 Setup → Phase 2 Foundational (blocking prerequisites) → Phase 3+ one phase per User Story in priority order (each independently testable) → Final Phase Polish. Include story dependencies, parallel execution notes, and MVP scope.
   - **Task format**: `- [ ] T001 [P?] [USn?] Description with exact file path`.
     - `T001...`: sequential execution IDs.
     - `[P]`: only when parallelizable (different files, no unmet dependencies).
     - `[USn]`: required for User Story phases only; omit in Setup, Foundational, and Polish.
   - **Tests**: include test tasks only when requested by the spec or user (placed before their implementation tasks).
   - **Data model constraints**: when `data-model.md` defines constrained fields, cite `data-model.md` and each exact `Entity.field` in at least one implementing task instead of copying constraint prose; state task-specific narrowing only if it adds to and does not contradict the canonical rule.
   - Verify every task is immediately executable with an exact file path and every constrained field citation resolves.

4. Report `FEATURE_DIR/tasks.md` and total task count.
