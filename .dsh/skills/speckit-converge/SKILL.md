---
name: "speckit-converge"
description: "Assess the current codebase against the feature's spec, plan, and tasks, then append any remaining unbuilt work as new tasks to tasks.md so implement can complete it."
---

# Converge Implementation

Assess current code against `spec.md`, `plan.md`, `tasks.md`, and `.specify/constitution.md`, then append remaining gaps to `tasks.md` as a new `## Phase N: Convergence` section for `/speckit-implement`.

Write strictly by appending a new phase to the end of `tasks.md`. Leave `spec.md`, `plan.md`, existing tasks, and application code untouched. Leave `tasks.md` unchanged when zero gaps exist.

## Steps

1. Resolve `FEATURE_DIR=specs/<segment>/` from the segment after the last `/` of `git branch --show-current`:
   - Stop and instruct the user to run `/speckit-worktree-create` when the segment fails to match `^[0-9]{3,}-`.
   - Stop and point to `/speckit-specify`, `/speckit-plan`, or `/speckit-tasks` when `FEATURE_DIR/spec.md`, `FEATURE_DIR/plan.md`, or `FEATURE_DIR/tasks.md` is missing.

2. Read `spec.md`, `plan.md`, `tasks.md`, and `.specify/constitution.md` when filled. Focus on functional requirements, buildable success criteria, acceptance scenarios, edge cases, technical decisions, and named touch-points.

3. Inspect in-scope source files directly against every requirement, acceptance criterion, plan decision, existing task, and constitution principle. Verify actual code behavior regardless of existing `[X]` markers.

4. Record each gap with a `source-ref`, observed file evidence, gap type, and severity:
   - **Gap types**: `missing`, `partial`, `contradicts`, or `unrequested`. Flag `unrequested` code for review or removal via a task.
   - **CRITICAL**: constitution MUST violation or P1 baseline blocker.
   - **HIGH**: core functional requirement or acceptance criterion gap.
   - **MEDIUM**: secondary gap or unjustified `unrequested` code.
   - **LOW**: minor polish.

5. Output a findings table with columns `| ID | Gap Type | Severity | Source | Evidence | Remaining Work |` and summary counts.

6. Apply the outcome:
   - When findings exist, append `## Phase N: Convergence` using `N = max existing phase + 1`. Order tasks from CRITICAL with constitution violations first through HIGH, MEDIUM, and LOW. Assign sequential zero-padded IDs starting at `T{max_id + 1:03d}`:
     ```markdown
     - [ ] T042 <imperative description> per <source-ref> (<gap-type>)
     ```
     Report the appended task count and phase, then recommend `/speckit-implement`.
   - When zero findings exist, report convergence and recommend proceeding to review or PR.
