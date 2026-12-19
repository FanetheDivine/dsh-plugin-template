---
name: "speckit-specify"
description: "Create or update the feature specification from a natural language feature description."
---

# Specify Feature

Create or update `specs/<NNN>-<name>/spec.md` from the feature description.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` and `SPEC_FILE=FEATURE_DIR/spec.md` from the current branch `<type>/<NNN>-<name>`.

2. Read `.specify/templates/spec-template.md` and `.specify/constitution.md`, then create or update `SPEC_FILE`:
   - Preserve the template's section order and headings; remove inapplicable optional sections.
   - Focus on WHAT and WHY; omit implementation details.
   - Keep functional requirements testable, and success criteria measurable and technology-agnostic.
   - Record reasonable defaults in Assumptions.
   - Mark `[NEEDS CLARIFICATION: <question>]` (max 3, prioritized by scope > security/privacy > UX > technical) only when a choice lacks a reasonable default and materially impacts scope or UX.

3. Create `FEATURE_DIR/checklists/requirements.md` and validate `SPEC_FILE`:

   ```markdown
   # Specification Quality Checklist: [FEATURE NAME]

   **Feature**: [Link to spec.md]

   - [ ] Focused on user value and WHAT/WHY; no implementation details
   - [ ] All mandatory sections completed
   - [ ] No `[NEEDS CLARIFICATION]` markers remain
   - [ ] Requirements are testable and unambiguous
   - [ ] Success criteria are measurable and technology-agnostic
   - [ ] Primary user scenarios, acceptance criteria, and edge cases are defined
   - [ ] Scope, dependencies, and assumptions are clearly bounded
   ```

   - Fix failing items in `SPEC_FILE` and re-check (max 3 iterations).
   - If `[NEEDS CLARIFICATION]` markers remain, present all questions together with context quote and an `Option | Answer | Implications` table (including Custom), apply the user's answers to `SPEC_FILE`, and re-check.
   - Update checklist markers after each pass.

4. Report `SPEC_FILE` and checklist status, then pause for the user to confirm the specification before proceeding to `/speckit-clarify`.
