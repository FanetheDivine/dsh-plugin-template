---
name: "speckit-implement"
description: "Execute the implementation plan by processing and executing all tasks defined in tasks.md"
---

# Implement Feature

Execute all tasks in `specs/<NNN>-<name>/tasks.md` phase by phase.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` from the current branch `<type>/<NNN>-<name>`.

2. Read `tasks.md`, `plan.md`, `.specify/constitution.md`, and any existing `research.md`, `references/`, `data-model.md`, `contracts/`, and `quickstart.md` under `FEATURE_DIR`.

3. Execute `tasks.md` phase by phase:
   - Follow phase order and task dependencies; tasks marked `[P]` touching different files may run in parallel.
   - Execute test tasks before their corresponding implementation tasks.
   - Mark each completed task `[X]` in `tasks.md`.
   - Stop on failure of a non-parallel task and report the error.

4. Verify all tasks are complete, tests pass, and the implementation matches `spec.md` and `plan.md`.

5. Report the implementation summary and pause for user acceptance before running `/speckit-worktree-finish`.
