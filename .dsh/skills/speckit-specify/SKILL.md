---
name: "speckit-specify"
description: "Explore context, cache external references, and create or update the feature specification."
---

# Specify Feature

Explore repository context, cache external references, and produce `specs/<NNN>-<name>/spec.md` and `research.md`.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` and `SPEC_FILE=FEATURE_DIR/spec.md` from the current branch `<type>/<NNN>-<name>`.

2. **Explore and cache**:
   - Inspect relevant source files, project docs, and `.specify/constitution.md`.
   - Record findings, constraints, and facts in `FEATURE_DIR/research.md`.
   - Fetch user-provided external docs or UI sources such as Figma URLs, web docs, and screenshots into `FEATURE_DIR/references/`.
   - Record each source URL and cached local path in `FEATURE_DIR/research.md`.

3. **Write `SPEC_FILE`**:
   - Read `.specify/templates/spec-template.md` and preserve its section order and headings.
   - Remove inapplicable optional sections.
   - Focus on WHAT and WHY at the user and business level.
   - Write testable functional requirements and measurable, technology-agnostic success criteria.
   - Record reasonable defaults in Assumptions.

4. **Clarify requirements**:
   - Follow `speckit-clarify` rules whenever material ambiguities arise in scope, behavior, or acceptance boundaries.
   - Update `SPEC_FILE` and `research.md` with each confirmed decision.

5. **Self-check**:
   - Verify that `SPEC_FILE` contains testable requirements, measurable success criteria, clear scope, and defined edge cases.
   - Fix any gaps or unresolved placeholders in place.

6. Report `SPEC_FILE` and `FEATURE_DIR/research.md`, then pause for user confirmation before proceeding to `/speckit-plan`.
