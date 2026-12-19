---
name: "speckit-plan"
description: "Execute the implementation planning workflow using the plan template to generate design artifacts."
---

# Plan Implementation

Generate `plan.md` and design artifacts under `specs/<NNN>-<name>/` from the feature specification.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/`, `FEATURE_SPEC=FEATURE_DIR/spec.md`, and `IMPL_PLAN=FEATURE_DIR/plan.md` from the current branch `<type>/<NNN>-<name>`.

2. Read `FEATURE_SPEC`, `.specify/constitution.md`, and `.specify/templates/plan-template.md`, then initialize or update `IMPL_PLAN`:
   - Fill `Technical Context` (mark unknowns as `NEEDS CLARIFICATION`).
   - Fill `Constitution Check` and stop if unjustified violations exist.

3. **Phase 0 — Research**: resolve every `NEEDS CLARIFICATION`, dependency, and integration unknown into `FEATURE_DIR/research.md` (`Decision`, `Rationale`, `Alternatives considered`).

4. **Phase 1 — Design**: generate applicable artifacts under `FEATURE_DIR`, then re-check `Constitution Check`:
   - `data-model.md`: entities, fields, relationships, validation rules, and state transitions (when data is involved).
   - `contracts/`: exposed interface contracts (skip for purely internal changes).
   - `quickstart.md`: runnable end-to-end validation steps, prerequisites, and expected outcomes (omit implementation code).

5. Report `IMPL_PLAN` and the generated design artifacts.
