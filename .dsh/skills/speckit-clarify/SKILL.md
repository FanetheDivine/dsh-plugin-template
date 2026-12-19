---
name: "speckit-clarify"
description: "Identify underspecified areas in the current feature spec by asking up to 5 highly targeted clarification questions and encoding answers back into the spec."
---

# Clarify Specification

Detect and resolve material ambiguities in `specs/<NNN>-<name>/spec.md`, updating the spec in place.

## Steps

1. Derive `FEATURE_DIR=specs/<NNN>-<name>/` and `FEATURE_SPEC=FEATURE_DIR/spec.md` from the current branch `<type>/<NNN>-<name>`.

2. Read `FEATURE_SPEC` and `.specify/constitution.md`. Scan for high-impact ambiguities across functional scope, data model, interaction/UX, edge cases, non-functional constraints, external integrations, terminology, and acceptance criteria.

3. Build an internal prioritized queue of up to 5 questions (highest `Impact × Uncertainty` first). Exclude already-answered items, stylistic preferences, and pure implementation or task-breakdown details. If no material ambiguities exist, report that and finish.

4. Ask questions one at a time (never reveal upcoming questions):
   - Start with `**Question:** <full interrogative>?` (optional trailing `(FR-xxx)`), followed by one plain-language sentence explaining why it matters. Do not use labels or IDs as the question.
   - Multiple choice (2–5 mutually exclusive options): render the `| Option | Description |` table first (add a `Short` row only when free-form <=5-word input fits), then place `**Recommended:** Option [X] - <reasoning>` below the table.
   - Short answer (when discrete options do not fit): specify `<=5 words` and provide `**Suggested:** <answer> - <reasoning>`.
   - After each accepted answer, immediately append `- Q: <question> → A: <final answer>` under `## Clarifications` → `### Session YYYY-MM-DD`, update the affected spec sections, remove superseded or contradictory statements, and save `FEATURE_SPEC`.
   - Stop when all material ambiguities are resolved, the user ends early, or 5 questions have been asked.

5. If `FEATURE_DIR/checklists/requirements.md` exists, re-evaluate it against the updated `FEATURE_SPEC` and toggle only checkboxes whose status changed.

6. Report `FEATURE_SPEC`, questions answered, sections updated, and any deferred high-impact items.
