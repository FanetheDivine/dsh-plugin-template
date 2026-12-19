---
name: "speckit-clarify"
description: "Shared questioning rules referenced by speckit-specify and speckit-plan to resolve ambiguities with the user."
---

# Clarification Rules

Shared questioning protocol for `/speckit-specify` and `/speckit-plan`.

- `/speckit-specify` clarifies requirement, scope, and UX boundaries.
- `/speckit-plan` clarifies architecture, interface, dependency, and technical tradeoffs.

## Rules

1. **Explore first**:
   - Inspect the codebase, project docs, `research.md`, and cached `references/` before asking.
   - Adopt locally confirmed facts directly.

2. **Provide context first**:
   - Link active artifact files and relevant line ranges using GitHub Markdown links such as `[spec.md#L10-L25](specs/<NNN>-<name>/spec.md#L10-L25)` before listing questions.
   - Summarize what has been drafted or discovered so the user knows what the questions refer to.

3. **Ask independent questions freely**:
   - Ask whenever a material decision requires user confirmation, with no limit on question count or batch size.
   - Number independent questions in one batch as `Q1`, `Q2`, and so on.
   - Ask only questions whose phrasing and options stand on their own.
   - Wait for prerequisite answers before asking follow-up questions that depend on them.

4. **Question format**:
   - Start with `**Question:** <full interrogative>?`. Append an optional `(FR-xxx)` suffix after `?` when applicable.
   - Follow with one plain-language sentence stating why the decision matters and any needed background.
   - For multiple choice with 2 to 5 mutually exclusive options, render the `| Option | Description |` table first. Add a `Short` row when free-form input up to 5 words fits. Place `**Recommended:** Option [X] - <reasoning>` below the table.
   - For short answer when discrete options do not fit, require 5 words or fewer and provide `**Suggested:** <answer> - <reasoning>`.

5. **Apply answers immediately**:
   - Append `- Q: <question> → A: <final answer>` under `## Clarifications` and `### Session YYYY-MM-DD` in the active artifact.
   - Update affected sections in `spec.md`, `plan.md`, and `research.md` as applicable.
   - Remove superseded statements and save the files.
