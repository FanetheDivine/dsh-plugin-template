---
name: "speckit-specify"
description: "Create or update the feature specification from a natural language feature description."
metadata:
  author: dsh-plugin-template
  source: local
---

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

The text the user typed after `/speckit-specify` in the triggering message **is** the feature description. Assume you always have it available in this conversation even if `$ARGUMENTS` appears literally below. Do not ask the user to repeat it unless they provided an empty command.

Generate the specification draft. Formal requirement questions are owned by the mandatory `speckit-clarify` stage; do not conduct the interview here.

1. **Generate a concise short name** (2-4 words) for the feature:

   - Analyze the feature description and extract the most meaningful keywords.
   - Create a 2-4 word short name that captures the essence of the feature.
   - Use action-noun format when possible.
   - Preserve technical terms and acronyms.
   - Keep the name concise but descriptive.

2. **Locate the feature directory** from the current branch:

   ```sh
   git branch --show-current
   ```

   The branch MUST have the form `<type>/<NNN>-<name>`; take the part after the last `/`; it MUST
   match `^[0-9]{3,}-`. The feature directory `FEATURE_DIR` is `specs/<that part>/`. When the
   branch does not match, stop and tell the user to run `/speckit-worktree-create` first. Work in
   a feature worktree, never in the primary checkout.

3. **Create the spec feature directory**:

   Read `.specify/templates/spec-template.md` as the spec template.

   - If `<feature directory>/spec.md` exists, update it in place:
     - Read the current file and keep every section this change does not touch, including `Open Decisions`, `Clarifications`, and `Review Record`.
     - Rewrite the affected user stories, functional requirements, success criteria, and edge cases.
     - Append new requirements with fresh `FR-###` numbers and keep existing numbers stable.
     - Set the document status to `Draft`.
     - Record the source issue id and the affected sections in `Clarifications`.
     - Keep still-valid technical decisions and completed task records when plan or tasks are regenerated.
   - Otherwise create the feature directory and write a spec following the template to `<feature directory>/spec.md`.
   - Set `SPEC_FILE` to `<feature directory>/spec.md`.

   Create only one feature per invocation.

4. Use the spec template to understand required sections, including `Open Decisions`, `Clarifications`, and `Review Record`.

5. **IF EXISTS**: Load `.specify/constitution.md` for project principles and governance constraints.

6. Build the draft:

   1. Parse the feature description. If it is empty, report: `No feature description provided`.
   2. Extract actors, actions, data, constraints, goals, and acceptance intent.
   3. Record each material unanswered requirement as a stable `Open Decisions` item with its recommendation, rationale, and dependencies.
   4. Fill in assumptions only when a reasonable default does not materially affect scope or acceptance.
   5. Populate User Scenarios, Functional Requirements, Success Criteria, and Key Entities using the template structure.
   6. Set the document status to `Draft`.

7. Write the specification to `SPEC_FILE` while preserving section order and headings. Do not ask the user clarification questions in this command.

8. **Specification Quality Validation**:

   1. Create `<feature directory>/checklists/requirements.md` using `.specify/templates/checklist-template.md` as the structure.
   2. Validate the draft against every checklist item.
   3. If quality items fail, revise the draft until they pass or the remaining ambiguity is represented as an open decision.
   4. Unanswered requirements do not block draft completion; they remain visible in `Open Decisions` and block planning until mandatory clarification resolves or explicitly waives them.
   5. Update the checklist with current pass/fail status after each revision.

## Completion Report

Report:

- `FEATURE_DIR`
- `SPEC_FILE`
- Checklist results
- Open decision count
- Review status: `Draft`

The next stage is always mandatory:

```text
/speckit-clarify
```

Do not proceed to `/speckit-plan` from this command.

## Quick Guidelines

- Focus on **WHAT** users need and **WHY**.
- Avoid HOW to implement; no technology stack, APIs, or code structure.
- Written for business stakeholders and developers.
- Do not embed implementation checklists in the spec.
- Material gaps belong to `Open Decisions`, not silent guesses.
- Each requirement remains testable and each success criterion remains measurable.
- Preserve command names, code identifiers, API field names, and established product names in their original spelling.

## Done When

- [ ] Specification draft is written to `SPEC_FILE`.
- [ ] Material gaps are recorded in `Open Decisions`.
- [ ] The requirements checklist is created and validated.
- [ ] Completion report points to mandatory `speckit-clarify`.
