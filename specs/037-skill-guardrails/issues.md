# Issues: 037-skill-guardrails

| ID | Date | Summary | Classification | Route | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| I-001 | 2026-12-20 | 在 `speckit-implement` 增加约束，禁止提交环境变量文件、密钥、令牌等敏感凭证 | New Requirement | `/speckit-specify` | Resolved | 已更新 `spec.md`（US2、FR-005）与 `research.md`，转入 `/speckit-plan` |
| I-002 | 2026-12-20 | `speckit-worktree-finish` 第 6、7 步重启回第 2 步时，第 5 步应复用已有 PR 而非重复 `gh pr create` | New Requirement | `/speckit-specify` | Resolved | 已更新 `speckit-worktree-finish` 第 5 步、`spec.md`、`plan.md` 与 `CHANGELOG.md` |
| I-003 | 2026-12-20 | `AGENTS.md` 提交规则限定为「产生文件变更的步骤结束后 MUST commit」，避免与只读的 `speckit-analyze` 和无产出的 `speckit-worktree-create` 冲突 | New Requirement | `/speckit-specify` | Routed | PR #36 等待合并期间用户补充，需同步更新 `spec.md`、`plan.md`、`tasks.md` 与 `AGENTS.md` |
