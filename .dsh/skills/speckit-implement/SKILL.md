---
name: "speckit-implement"
description: "Execute the implementation plan by processing and executing all tasks defined in tasks.md"
---

# Implement Feature

Execute all tasks in `specs/<NNN>-<name>/tasks.md` phase by phase.

## Steps

1. Resolve `FEATURE_DIR=specs/<segment>/` from the segment after the last `/` of `git branch --show-current`:
   - Stop and instruct the user to run `/speckit-worktree-create` when the segment fails to match `^[0-9]{3,}-`.
   - Stop and point to `/speckit-specify`, `/speckit-plan`, or `/speckit-tasks` when `FEATURE_DIR/spec.md`, `FEATURE_DIR/plan.md`, or `FEATURE_DIR/tasks.md` is missing.

2. Read `tasks.md`, `spec.md`, `plan.md`, `.specify/constitution.md`, and any existing `research.md`, `references/`, `data-model.md`, `contracts/`, and `quickstart.md` under `FEATURE_DIR`.

3. Execute `tasks.md` phase by phase:
   - Follow phase order and task dependencies; tasks marked `[P]` touching different files may run in parallel.
   - Execute test tasks before their corresponding implementation tasks.
   - Mark each completed task `[X]` in `tasks.md`.
   - Stop on failure of a non-parallel task and report the error.
   - Commit each completed phase with its deliverables and `[X]` markers per `AGENTS.md` commit rules before starting the next phase.
   - Inspect staged files and `.gitignore` before committing; keep `.env*` environment files, private keys, API keys, tokens, and other secrets excluded and out of git commits.

4. Verify all tasks are complete, tests pass, and the implementation matches `spec.md` and `plan.md`.

5. Report the implementation summary and pause for user acceptance before running `/speckit-worktree-finish`.
