---
name: "speckit-constitution"
description: "Create or update the project constitution from interactive or provided principle inputs."
---

# Update Constitution

Create or amend `.specify/constitution.md` only. Do not modify templates, source code, tests, or other artifacts; if user input includes non-governance requests, do not execute them—list them under `Next Actions` at the end.

## Steps

1. Read `.specify/templates/constitution-template.md` and the existing `.specify/constitution.md` (if present), preserving still-applicable project values. Adjust the number of principles if the user specifies one.

2. Resolve all `[ALL_CAPS_IDENTIFIER]` placeholders from user input and repository docs. For truly unknown critical values, insert `TODO(<FIELD_NAME>): <explanation>`.

3. Set governance dates in `YYYY-MM-DD` format (`RATIFICATION_DATE` preserved; `LAST_AMENDED_DATE` updated to today) and bump `CONSTITUTION_VERSION` semantically:
   - **MAJOR**: backward-incompatible removal or redefinition of principles.
   - **MINOR**: new principle/section or materially expanded guidance.
   - **PATCH**: clarifications, wording, or typo fixes.

4. Draft the updated document preserving template heading hierarchy, with declarative, testable principles (MUST/SHOULD + rationale) and an explicit Governance section.

5. Prepend a temporary HTML comment `Sync Impact Report` at the top listing version change, modified/added/removed principles, and deferred TODOs (intended to be removed before commit).

6. Verify no unexplained bracket placeholders remain and version/date lines are consistent, then write `.specify/constitution.md`.

7. Report the new version and bump rationale, any deferred TODOs, a suggested commit message, and `Next Actions` for any deferred non-governance intents (omit if none).
