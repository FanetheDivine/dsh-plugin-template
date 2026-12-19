---
name: "speckit-converge"
description: "Assess the current codebase against the feature's spec, plan, and tasks, then append any remaining unbuilt work as new tasks to tasks.md so implement can complete it."
---

# Converge Implementation

Assess current code against `spec.md`, `plan.md`, `tasks.md`, and `.specify/constitution.md`, then append any remaining gaps as a new `## Phase N: Convergence` section at the end of `tasks.md` for `/speckit-implement` to complete.

**Append-only constraint**: only append to the end of `tasks.md`. Never modify `spec.md`, `plan.md`, existing tasks, or application code. If no gaps exist, leave `tasks.md` unchanged.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` from the current branch `<type>/<NNN>-<name>`.

2. Read `spec.md` (FRs, buildable SCs, user story acceptance scenarios, edge cases), `plan.md` (decisions, touch-points, constraints), `tasks.md` (IDs, phases, paths), and `.specify/constitution.md` (skip if unfilled template).

3. Inspect the in-scope source files against every requirement, acceptance criterion, plan decision, existing task, and constitution principle—do not treat existing `[X]` markers as proof of completion.

4. Record each gap with a `source-ref`, observed file evidence, gap type, and severity:
   - **Gap types**: `missing`, `partial`, `contradicts`, `unrequested` (flag for review/removal; never delete code here).
   - **Severity**: **CRITICAL** (constitution MUST violation or P1 baseline blocker), **HIGH** (core FR/AC gap), **MEDIUM** (secondary gap or unjustified `unrequested`), **LOW** (minor polish).

5. Output a compact findings table (`| ID | Gap Type | Severity | Source | Evidence | Remaining Work |`) and summary counts.

6. Apply outcome:
   - **Findings exist**: append `## Phase N: Convergence` (`N` = max existing phase + 1) to the end of `tasks.md`. Add one task per finding ordered CRITICAL (constitution violations first) → HIGH → MEDIUM → LOW, using sequential zero-padded IDs starting at `T{max_id + 1:03d}`:
     ```markdown
     - [ ] T042 <imperative description> per <source-ref> (<gap-type>)
     ```
     Report appended count and phase, then recommend `/speckit-implement`.
   - **No findings**: do not touch `tasks.md`; report convergence and recommend proceeding to review / PR.
