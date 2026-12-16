<!-- Maintained exclusively by speckit-intake. Other commands are read-only. -->

# Feature Issues: 031-phase-commit-rules

| ID | Date | Phase | Observed | Expected | Classification | Route | Target | Status | Notes | Artifacts |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| I-001 | 2026-12-17 | implement | `speckit-intake/SKILL.md` is written in Chinese with Chinese statuses, and `AGENTS.md` separates "流程途中收到报告" from "# 开发流程" with redundant wording. | Rewrite `speckit-intake/SKILL.md` in concise English matching other `speckit-*` skills (including all statuses/classifications), merge "流程途中收到报告" into `# 开发流程` in `AGENTS.md` with clearer structure, and update broken doc anchors. | New Requirement | `/speckit-specify` (append in place) | US5, FR-015..FR-017, T009..T011 | Resolved | 2026-12-17: User requested direct rewrite and structural cleanup before PR finish. Completed in Phase 5. | `specs/031-phase-commit-rules/spec.md`, `.dsh/skills/speckit-intake/SKILL.md`, `AGENTS.md`, `docs/development.md` |
