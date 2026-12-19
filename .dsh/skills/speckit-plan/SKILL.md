---
name: "speckit-plan"
description: "Execute technical research and design to produce plan.md and supporting design artifacts."
---

# Plan Implementation

Produce `plan.md` and design artifacts under `specs/<NNN>-<name>/` from the confirmed feature specification.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/`, `FEATURE_SPEC=FEATURE_DIR/spec.md`, and `IMPL_PLAN=FEATURE_DIR/plan.md` from the current branch `<type>/<NNN>-<name>`.

2. Read `FEATURE_SPEC`, existing `FEATURE_DIR/research.md` and `FEATURE_DIR/references/` (if present), `.specify/constitution.md`, and `.specify/templates/plan-template.md`, then initialize or update `IMPL_PLAN`:
   - Fill `Technical Context` (mark unknowns as `NEEDS CLARIFICATION`).
   - Fill `Constitution Check` and stop if unjustified violations exist.

3. **Phase 0 — Research & technical clarification**:
   - Cache any newly provided external docs or UI sources under `FEATURE_DIR/references/` and index them in `FEATURE_DIR/research.md`.
   - Resolve technical unknowns, dependencies, and integration questions in `FEATURE_DIR/research.md` (`Decision`, `Rationale`, `Alternatives considered`).
   - For high-impact technical tradeoffs requiring user input (architecture, interfaces, dependencies, compatibility), follow `speckit-clarify` rules and write decisions back to `IMPL_PLAN` and `research.md`.

4. **Phase 1 — Design**: generate applicable artifacts under `FEATURE_DIR`, then re-check `Constitution Check`:
   - `data-model.md`: entities, fields, relationships, validation rules, and state transitions (when data is involved).
   - `contracts/`: exposed interface contracts (skip for purely internal changes).
   - `quickstart.md`: runnable end-to-end validation steps, prerequisites, and expected outcomes (omit implementation code).

5. Report `IMPL_PLAN` and generated design artifacts, then pause and wait for the user to confirm the plan before proceeding to `/speckit-tasks`.
