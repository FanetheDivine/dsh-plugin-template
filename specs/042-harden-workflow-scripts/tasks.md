# Tasks: 加固工作流与实机测试脚本

**Input**: Design documents from `/specs/042-harden-workflow-scripts/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `quickstart.md`

**Organization**: 按用户故事分阶段组织，便于独立实现与验证。依据宪章原则 II，不在 `tests/` 中新增 shell 脚本 vitest 单测，每个故事完成后执行对应隔离验证，收尾统一执行全量验证与 `pnpm format && pnpm run full-check`。

## Phase 1: Setup & Foundational

**Purpose**: 工作区与规格设计产物已就绪；无共享代码脚手架，无需单独提交。

---

## Phase 2: User Story 1 - 可靠清理特性 worktree (`finish-worktree.sh`) (Priority: P1) 🎯 MVP

**Goal**: 加固 `.specify/scripts/finish-worktree.sh` 的已注册 worktree 校验、长路径移除、回退删除重试与先本地后远程的清理顺序。

**Independent Test**: 在隔离临时 git 仓库中运行 `finish-worktree.sh`，验证未注册路径拒绝、正常 `--merged` 清理、stderr 保留与远程删除失败退出码 `5` 及 `WARNINGS`。

- [X] T001 [US1] 在 `.specify/scripts/finish-worktree.sh` 中实现 `git worktree list --porcelain` 规范化路径比对，拦截主工作区与未注册目录
- [X] T002 [US1] 在 `.specify/scripts/finish-worktree.sh` 中改为 `git -c core.longpaths=true worktree remove --force`（stdout 重定向到 stderr 并保留 stderr），并为回退 `fs.rmSync` 增加 `maxRetries: 5, retryDelay: 500`
- [X] T003 [US1] 在 `.specify/scripts/finish-worktree.sh` 中将 `--merged` 调整为先执行前置检查、再执行本地 worktree 与分支清理、最后删除远程分支并在远程失败时记录 `WARNINGS` 且以退出码 `5` 退出
- [X] T004 [US1] 按 `specs/042-harden-workflow-scripts/quickstart.md` 步骤 2 在隔离临时 git 仓库中验证 `.specify/scripts/finish-worktree.sh` 全部验收场景

**Checkpoint**: `finish-worktree.sh` 独立可用且通过全部隔离场景验证。

---

## Phase 3: User Story 2 - 避免 `create-worktree.sh` 产生远程孤儿占号分支 (Priority: P1)

**Goal**: 在 `.specify/scripts/create-worktree.sh` 中前置校验目标目录冲突并保证占号后任意失败均回收远程分支。

**Independent Test**: 在隔离临时 git 仓库中预建同名目录运行 `create-worktree.sh`，确认报错退出且远程仓库无新增占号分支。

- [ ] T005 [US2] 在 `.specify/scripts/create-worktree.sh` 的占号循环中于 `git branch` 与 `git push` 之前校验目标 `worktrees/<NNN>-<slug>` 不存在，并确保占号后任意失败均执行 `release_claim`
- [ ] T006 [US2] 按 `specs/042-harden-workflow-scripts/quickstart.md` 步骤 2 在隔离临时 git 仓库中验证 `.specify/scripts/create-worktree.sh` 冲突拦截与正常创建

**Checkpoint**: `create-worktree.sh` 在本地残留目录冲突时零远程占号残留。

---

## Phase 4: User Story 3 - 准确等待 PR 合并反馈并减少轮询开销 (Priority: P2)

**Goal**: 修复 `wait-pr-merge.sh` 的初始 `CHANGES_REQUESTED` 死循环与 bot 评论误报，并将三个轮询脚本的每轮 JSON 解析合并为单次 Node 调用。

**Independent Test**: 使用模拟 `WORKTREE_GH` 桩脚本验证 `wait-pr-merge.sh`、`wait-pr-checks.sh` 与 `wait-ci-run.sh` 的反馈判定、克制输出与单次 Node 解析。

- [ ] T007 [P] [US3] 修改 `.specify/scripts/wait-pr-merge.sh`：基线记录初始 `reviewDecision` 与过滤 bot 后的 `reviews + comments` 计数，仅在新转 `CHANGES_REQUESTED` 或新增非 bot 评审/评论时返回 `FEEDBACK`，并将每轮 JSON 解析合并为单次 `node -e`
- [ ] T008 [P] [US3] 修改 `.specify/scripts/wait-pr-checks.sh`：将每轮 JSON 解析与终态格式化合并为单次 `node -e`，保持原则 VII 克制输出
- [ ] T009 [P] [US3] 修改 `.dsh/skills/release/scripts/wait-ci-run.sh`：将每轮 JSON 解析与终态格式化合并为单次 `node -e`，保持原则 VII 克制输出
- [ ] T010 [US3] 按 `specs/042-harden-workflow-scripts/quickstart.md` 步骤 3 用模拟 `WORKTREE_GH` 桩脚本验证 `.specify/scripts/wait-pr-merge.sh`、`.specify/scripts/wait-pr-checks.sh` 与 `.dsh/skills/release/scripts/wait-ci-run.sh`

**Checkpoint**: 三个轮询脚本均满足单次 Node 解析与准确反馈判定。

---

## Phase 5: User Story 4 - 简化并统一 `real-device-test` 脚本用法 (Priority: P2)

**Goal**: 统一 `real-device-test` 三个脚本的 shebang 与 `--help`，提供默认参数与 `gui-down.sh --clean`，同步更新 skill 文档。

**Independent Test**: 执行 `--help`、简化命令链路（`setup-env.sh --export` → `gui-up.sh` → `gui-down.sh --clean`）以及 `--clean` 非法路径拒绝校验。

- [ ] T011 [P] [US4] 修改 `.dsh/skills/real-device-test/scripts/setup-env.sh`：改为 `#!/usr/bin/env bash`，支持 `-h | --help` 与 `--profile <name>`，仓库路径默认取 `$PWD` 并保持位置参数兼容
- [ ] T012 [P] [US4] 修改 `.dsh/skills/real-device-test/scripts/gui-up.sh`：改为 `#!/usr/bin/env bash`，支持 `-h | --help`，缺省 profile 回落到 `RDT_PROFILE`
- [ ] T013 [P] [US4] 修改 `.dsh/skills/real-device-test/scripts/gui-down.sh`：改为 `#!/usr/bin/env bash`，支持 `-h | --help`、`--clean` 及缺省 `RDT_PROFILE`，在 `--clean` 时校验 `$RDT_RUN_ROOT` 隔离不变量并以带重试的 `fs.rmSync` 删除
- [ ] T014 [P] [US4] 同步更新 `.dsh/skills/real-device-test/SKILL.md` 与 `.dsh/skills/real-device-test/references/pitfalls.md` 中的简化调用示例与 `gui-down.sh --clean` 说明
- [ ] T015 [US4] 按 `specs/042-harden-workflow-scripts/quickstart.md` 步骤 4 验证 `.dsh/skills/real-device-test/scripts/` 的 `--help`、简化命令链路与 `--clean` 隔离保护

**Checkpoint**: `real-device-test` 脚本与文档均支持简化直接调用与安全清理。

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: 全量语法、shebang、权限位检查、规则审查与交付门禁。

- [ ] T016 按 `specs/042-harden-workflow-scripts/quickstart.md` 步骤 1 检查全部 `.sh` 脚本语法、shebang 与 `100755` 索引 mode
- [ ] T017 审查全部变更是否符合 `.specify/constitution.md` 原则 II、IV、V、VII，并运行 `pnpm format && pnpm run full-check` 确认退出码为 0

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 2 (US1)**、`Phase 3 (US2)`、`Phase 4 (US3)`、`Phase 5 (US4)` 互不依赖且修改不同文件，按优先级依次实施并分阶段提交。
- **Phase 6 (Polish)** 依赖 Phase 2–5 全部完成。

### Parallel Opportunities

- Phase 4 内 T007、T008、T009 修改不同脚本文件，可并行编辑。
- Phase 5 内 T011、T012、T013、T014 修改不同文件，可并行编辑。

### MVP Scope

- Phase 2（US1）和 Phase 3（US2）构成高优先级 MVP，直接消除 worktree 创建与清理中的残留风险。
