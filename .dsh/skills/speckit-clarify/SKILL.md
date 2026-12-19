---
name: "speckit-clarify"
description: "Shared questioning rules referenced by speckit-specify and speckit-plan to resolve ambiguities with the user."
---

# Clarification Rules

Shared questioning protocol referenced by `/speckit-specify` (requirement, scope, and UX boundaries) and `/speckit-plan` (architecture, interface, dependency, and technical tradeoffs).

## Rules

1. **Explore first**: before asking, inspect the codebase, project docs, `research.md`, and cached `references/`; adopt locally confirmed facts directly without asking.

2. **Ask freely, without dependency chains**:
   - Ask whenever a material decision cannot be confirmed locally—no limit on total questions or questions per turn.
   - Ask independent questions together in one batch, numbered (`Q1`, `Q2`, ...).
   - **Never ask conditional or dependent questions** (e.g., "If you chose X for Q1, then ..."). Wait until prerequisite questions are answered before asking questions that depend on them.

3. **Question format**:
   - Start with `**Question:** <full interrogative>?` (optional trailing `(FR-xxx)`), followed by one plain-language sentence explaining why it matters. Do not use labels or IDs as the question.
   - Multiple choice (2–5 mutually exclusive options): render the `| Option | Description |` table first (add a `Short` row only when free-form <=5-word input fits), then place `**Recommended:** Option [X] - <reasoning>` below the table.
   - Short answer (when discrete options do not fit): specify `<=5 words` and provide `**Suggested:** <answer> - <reasoning>`.

4. **Apply immediately**: after each answered question or batch, record `- Q: <question> → A: <final answer>` under `## Clarifications` → `### Session YYYY-MM-DD` in the active artifact (`spec.md` or `plan.md`), update affected sections (and `research.md` when applicable), remove contradictory statements, and save.
