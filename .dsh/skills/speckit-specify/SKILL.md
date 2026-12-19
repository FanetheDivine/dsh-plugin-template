---
name: "speckit-specify"
description: "Explore context, cache external references, and create or update the feature specification."
---

# Specify Feature

Explore repository context, cache external references, and produce `specs/<NNN>-<name>/spec.md` and `research.md`.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` and `SPEC_FILE=FEATURE_DIR/spec.md` from the current branch `<type>/<NNN>-<name>`.

2. **Explore & cache**:
   - Inspect relevant codebase files, project docs, and `.specify/constitution.md`; record findings, constraints, and facts in `FEATURE_DIR/research.md`.
   - When the user provides external docs or UI sources (e.g., Figma URLs, web docs, screenshots), fetch and cache them under `FEATURE_DIR/references/` and record source URLs and local paths in `FEATURE_DIR/research.md`.

3. Read `.specify/templates/spec-template.md`, then create or update `SPEC_FILE`:
   - Preserve template section order and headings; remove inapplicable optional sections.
   - Focus on WHAT and WHY; omit implementation details.
   - Keep functional requirements testable, and success criteria measurable and technology-agnostic.
   - Record reasonable defaults in Assumptions.

4. **Clarify requirements**: whenever material ambiguities arise in scope, behavior, or acceptance boundaries, follow `speckit-clarify` rules to resolve them with the user and update `SPEC_FILE` (and `research.md` when needed).

5. Self-check `SPEC_FILE` (no unresolved placeholders or implementation details; testable requirements; measurable success criteria; clear scope and edge cases) and fix issues in place.

6. Report `SPEC_FILE`, then pause and wait for the user to confirm the specification before proceeding to `/speckit-plan`.
