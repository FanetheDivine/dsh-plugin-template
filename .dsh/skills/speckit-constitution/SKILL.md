---
name: "speckit-constitution"
description: "Create or update the project constitution from interactive or provided principle inputs."
---

# Update Constitution

Create or amend `.specify/constitution.md` exclusively. Collect any non-governance requests from user input and list them under `Next Actions` at the end without executing them.

## Steps

1. Read `.specify/templates/constitution-template.md` and the existing `.specify/constitution.md` when present. Preserve still-applicable project values and match the requested number of principles.

2. Resolve every `[ALL_CAPS_IDENTIFIER]` placeholder from user input and repository docs. Insert `TODO(<FIELD_NAME>): <explanation>` for unknown critical values.

3. Set `RATIFICATION_DATE` and `LAST_AMENDED_DATE` in `YYYY-MM-DD` format, preserving the original ratification date and setting the amended date to today.

4. Increment `CONSTITUTION_VERSION` semantically:
   - **MAJOR**: backward-incompatible removal or redefinition of principles.
   - **MINOR**: new principle, new section, or materially expanded guidance.
   - **PATCH**: clarifications, wording updates, or typo fixes.

5. Draft the document keeping the template heading hierarchy, declarative testable principles with MUST or SHOULD rules and rationale, and an explicit Governance section.

6. Prepend a temporary HTML comment `Sync Impact Report` listing the version change, modified, added, or removed principles, and deferred TODOs. Remove this comment before committing.

7. Verify placeholder completion and version/date consistency, then write `.specify/constitution.md`.

8. Report the new version with bump rationale, deferred TODOs, a suggested commit message, and `Next Actions` when deferred intents exist.
