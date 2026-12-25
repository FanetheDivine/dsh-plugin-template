# Tasks: 处理全部 PR 轮询异常

**Input**: Design documents from `/specs/043-pr-polling-exceptions/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `quickstart.md`

**Commit**: 每个实施阶段 MUST 对应一个 commit，包含本阶段产出与对应任务的 `[X]` 勾选。

## Phase 1: Setup & Baseline Check

**Purpose**: 确认现有脚本语法、可执行位与基线状态。

- [X] T001 检查 `.specify/scripts/wait-pr-checks.sh` 与 `.specify/scripts/wait-pr-merge.sh` 的现有语法、shebang 与 Git 索引 `100755` 权限

---

## Phase 2: User Story 1 - CI 等待阶段同步识别全部 PR 异常 (Priority: P1) 🎯 MVP

**Goal**: 让 `wait-pr-checks.sh` 在 CI 轮询期间同步检测全部 PR 异常，杜绝因冲突、落后主分支、Draft、关闭、基线不匹配或人工反馈导致的无限等待。

**Independent Test**: 按 `specs/043-pr-polling-exceptions/quickstart.md` 步骤 2 用 `WORKTREE_GH` 桩脚本与隔离临时 git 仓库验证 `wait-pr-checks.sh`。

### Implementation for User Story 1

- [X] T002 [US1] 在 `.specify/scripts/wait-pr-checks.sh` 中新增 `--base-branch` 参数、初始 `gh pr view` 基线采集并写入 `$TMP_DIR/baseline.json`，实现 `data-model.md` 的 `PRBaseline.reviewDecision`、`PRBaseline.expectedBaseBranch`、`PRBaseline.baseRefOid`、`PRBaseline.headRefOid` 与 `PRBaseline.feedbackMap`
- [X] T003 [US1] 在 `.specify/scripts/wait-pr-checks.sh` 的轮询循环内合并 `gh pr view` 与 `gh pr checks` 到单次 `node -e` 解析，维护 `data-model.md` 的 `PRPollCache.checkedBaseOid`、`PRPollCache.checkedHeadOid`、`PRPollCache.isBehind`，按优先级判定 `MERGED`、`CLOSED`、`BASE_MISMATCH`、`CONFLICTING`、`DRAFT`、`BEHIND`、`FEEDBACK` 与 `FAILED`/`PASS`，保持原则 VII 克制输出
- [X] T004 [US1] 按 `specs/043-pr-polling-exceptions/quickstart.md` 步骤 2 在隔离临时 git 仓库与 `WORKTREE_GH` 桩脚本中验证 `.specify/scripts/wait-pr-checks.sh` 全部验收场景

**Checkpoint**: `wait-pr-checks.sh` 在存在任何 PR 异常时立即退出，不挂起在 `no checks reported yet`。

---

## Phase 3: User Story 2 - 合并等待阶段识别全部 PR 异常 (Priority: P1)

**Goal**: 让 `wait-pr-merge.sh` 在合并等待期间覆盖 `BEHIND`、`CHECKS_FAILED`、`DRAFT`、`BLOCKED`、`BASE_MISMATCH`、注释正文编辑检测与无正文 `APPROVED` 过滤。

**Independent Test**: 按 `specs/043-pr-polling-exceptions/quickstart.md` 步骤 3 用 `WORKTREE_GH` 桩脚本与隔离临时 git 仓库验证 `wait-pr-merge.sh`。

### Implementation for User Story 2

- [X] T005 [US2] 在 `.specify/scripts/wait-pr-merge.sh` 中新增 `--base-branch` 参数，扩展初始 `gh pr view` 查询字段并写入 `$TMP_DIR/baseline.json`（含 `PRBaseline.reviewDecision`、`PRBaseline.expectedBaseBranch`、`PRBaseline.baseRefOid`、`PRBaseline.headRefOid`、`PRBaseline.feedbackMap`），过滤 bot 与无正文 `APPROVED` 评审
- [X] T006 [US2] 在 `.specify/scripts/wait-pr-merge.sh` 的轮询循环内通过单次 `node -e` 维护 `PRPollCache.checkedBaseOid`、`PRPollCache.checkedHeadOid`、`PRPollCache.isBehind` 与 `PRPollCache.blockedStreak`，完整解析 `statusCheckRollup`（`CheckRun` 与 `StatusContext`）及 `mergeStateStatus`，输出终态令牌 `MERGED`、`CLOSED <closedAt>`、`BASE_MISMATCH <actual>`、`CONFLICTING`、`DRAFT`、`BEHIND`、`FEEDBACK`、`CHECKS_FAILED`、`BLOCKED`，保持原则 VII 克制输出
- [X] T007 [US2] 按 `specs/043-pr-polling-exceptions/quickstart.md` 步骤 3 在隔离临时 git 仓库与 `WORKTREE_GH` 桩脚本中验证 `.specify/scripts/wait-pr-merge.sh` 全部验收场景与误报防护

**Checkpoint**: `wait-pr-merge.sh` 覆盖全部 9 类终态与 PR 异常，正常审批等待与检查重跑场景误报率为 0。

---

## Phase 4: User Story 3 - 交付流程与文档闭环处理全部 PR 异常 (Priority: P2)

**Goal**: 更新 `speckit-worktree-finish` skill 与 `docs/development.md`，使全部 PR 异常具备对应恢复动作，并在重启前同步外部更新的远程分支提交。

**Independent Test**: 核对 `SKILL.md` 与 `docs/development.md` 的异常分支覆盖与脚本职责描述完全一致。

### Implementation for User Story 3

- [X] T008 [P] [US3] 更新 `.dsh/skills/speckit-worktree-finish/SKILL.md` 第 6 步与第 7 步：为 `CONFLICTING`、`BEHIND`、`FAILED`/`CHECKS_FAILED`、`FEEDBACK`、`DRAFT`、`BLOCKED`、`BASE_MISMATCH`、`CLOSED`、`MERGED` 与脚本异常退出定义明确处置步骤，并补充重启第 2 步前的远程分支头同步说明
- [X] T009 [P] [US3] 更新 `docs/development.md`「维护 worktree 与轮询脚本」节中 `wait-pr-checks.sh` 与 `wait-pr-merge.sh` 的职责描述

**Checkpoint**: 轮询脚本、Skill 交付流程与开发者文档口径一致。

---

## Phase 5: Polish & Verification

**Purpose**: 补充 `CHANGELOG.md`、执行全量脚本与仓库交付门禁检查。

- [ ] T010 在 `CHANGELOG.md` 的 `## Unreleased` 下补充本次 PR 异常轮询改进条目
- [ ] T011 执行 `specs/043-pr-polling-exceptions/quickstart.md` 步骤 1（语法、shebang、`node -e` 计数、`100755` 模式）与全部桩脚本端到端回归
- [ ] T012 运行 `pnpm format && pnpm run full-check` 确认退出码为 `0`

## Dependencies & Execution Order

- **Phase 1 → Phase 2 & Phase 3**：Phase 2（`wait-pr-checks.sh`）与 Phase 3（`wait-pr-merge.sh`）相互独立，可顺序或并行实施。
- **Phase 2 & Phase 3 → Phase 4**：`SKILL.md` 与 `docs/development.md` 依赖两脚本确定的令牌与 CLI 契约（`T008` 与 `T009` 标注 `[P]` 可并行）。
- **Phase 4 → Phase 5**：收尾检查在全部代码与文档修改完成后执行。
