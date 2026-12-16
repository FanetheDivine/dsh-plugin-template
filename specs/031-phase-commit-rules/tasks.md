---
description: "Task list for 031-phase-commit-rules implementation"
---

# Tasks: 阶段提交规则与中途变更的产物协同

**Input**: Design documents from `/specs/031-phase-commit-rules/`

**Prerequisites**: plan.md (Waived), spec.md (Approved), research.md, quickstart.md

**Tests**: 纯文档与流程变更，不新增测试文件；收尾阶段运行 `pnpm format && pnpm check` 与 `quickstart.md` 核验。

**Organization**: 按职责与用户故事分组，每个实施阶段完成后勾选本阶段 `[X]` 并形成 1 个独立实施 commit。

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 可在同一阶段内并行修改不同文件
- **[Story]**: 所属用户故事（US1、US2、US3、US4）

## Phase 1: 流程提交边界与任务处置总则（US1 + US3）

**Goal**: 在 `AGENTS.md` 固化规划文档与实施阶段的分离提交规则、历史不可改写约束、任务四级处置规则，以及 `speckit-tasks` / `speckit-implement` 门禁条件。

**Independent Test**: 审读 `AGENTS.md` 的「开发流程」节，确认覆盖 FR-001 至 FR-003、FR-008 至 FR-012 的全局约定，且不与 skill 细则互相复述。

- [X] T001 [US1] 更新 `AGENTS.md` 的开发流程表与提交/实施规则：明确规划文档在三个门禁节点形成独立 commit、实施阶段每阶段一个 commit（含本阶段 `tasks.md` 的 `[X]` 勾选）、禁止 `git reset` 或 rebase 抹除已提交历史，以及任务废弃/回退的四级处置规则

**Checkpoint**: `AGENTS.md` 成为全局提交边界与处置总则的单一归属文档。

---

## Phase 2: 计划与任务增量演进补丁（US2）

**Goal**: 为受管核心 skill `speckit-plan` 与 `speckit-tasks` 增加本地补丁，确保中途重跑时增量更新 `plan.md`、冻结已提交阶段、允许更新未执行旧阶段且任务 ID 严格单调递增。

**Independent Test**: 检查两份 `SKILL.md` 保留 front matter，明确覆盖 FR-004 至 FR-007 且与 `AGENTS.md` 无冲突。

- [X] T002 [P] [US2] 更新 `.dsh/skills/speckit-plan/SKILL.md`：在计划执行流程中加入本地补丁，规定 `plan.md` 已存在时就地增量更新受影响部分、保留仍有效的技术决策与既有 `Review Record`、状态置回 `Draft` 等待复审
- [X] T003 [P] [US2] 更新 `.dsh/skills/speckit-tasks/SKILL.md`：在任务生成步骤中加入本地补丁，规定 `tasks.md` 已存在时冻结已提交阶段、允许就地更新或替换未执行旧阶段、任务 ID 严格大于历史最大值且永不复用、受 issue 影响的阶段或任务引用关联 issue 编号

**Checkpoint**: 中途走 `speckit-specify → clarify → plan → tasks` 时不再破坏已提交阶段与 commit 的 1:1 映射。

---

## Phase 3: 任务过滤、阶段提交与 intake 留痕协同（US3 + US4）

**Goal**: 补齐 `speckit-implement` 与 `speckit-intake` 在原始任务失效识别、未提交阶段改动撤销、阶段提交含 `[X]` 勾选与整阶段 revert 留痕上的协同规则。

**Independent Test**: 检查两份 `SKILL.md` 覆盖 FR-003、FR-009、FR-011、FR-012，形成 `intake → issues.md → implement` 的闭环。

- [X] T004 [P] [US3] 更新 `.dsh/skills/speckit-implement/SKILL.md`：增加只读读取 `issues.md`、同时过滤失效追加任务与原始任务并报告、当前未提交阶段废弃任务在工作区撤销，以及每阶段完成时将代码产出与对应 `[X]` 勾选合并为一个实施 commit 的本地补丁
- [X] T005 [P] [US4] 更新 `.dsh/skills/speckit-intake/SKILL.md`：在「落点」步骤补充受影响的原始任务编号要求，并新增整阶段 `git revert --no-commit` 时在 `issues.md` 备注与关联产物中留痕原 commit 与回退 commit 的步骤

**Checkpoint**: 废弃或回退任务的四种状态在 `AGENTS.md`、`speckit-intake` 与 `speckit-implement` 间闭环无歧义。

---

## Phase 4: 维护登记、哈希同步与门禁验收（Polish）

**Goal**: 更新 `docs/development.md` 登记本地补丁、同步 `.specify/integrations/dsh.manifest.json` 哈希、补充 `CHANGELOG.md` 并通过仓库质量门禁。

**Independent Test**: 按 `quickstart.md` 运行 `pnpm format && pnpm check` 与 `sha256sum` 校验全部通过。

- [X] T006 更新 `docs/development.md`：同步 Spec Kit 流程表中 `/speckit-tasks` 与 `/speckit-implement` 的产出描述，并在「维护 Spec Kit 核心流程」登记 `speckit-specify`、`speckit-plan`、`speckit-tasks`、`speckit-implement` 四处本地补丁
- [X] T007 计算并更新 `.specify/integrations/dsh.manifest.json` 中 `.dsh/skills/speckit-plan/SKILL.md`、`.dsh/skills/speckit-tasks/SKILL.md` 与 `.dsh/skills/speckit-implement/SKILL.md` 的 SHA-256
- [X] T008 更新 `CHANGELOG.md` 的 `## Unreleased` 条目，运行 `pnpm format && pnpm check` 与 `quickstart.md` 核验项并确认全部通过

**Checkpoint**: 全部文档、skill、manifest 哈希与质量门禁均就绪。

---

## Phase 5: 重写 speckit-intake 英文规范与整合 AGENTS.md 开发流程（US5, I-001）

**Goal**: 将 `.dsh/skills/speckit-intake/SKILL.md` 重写为结构清晰的英文 skill（含英文分类与状态枚举），将 `AGENTS.md` 的「流程途中收到报告」整合进 `# 开发流程` 并优化语言结构，同步修复文档锚点并验证门禁。

**Independent Test**: 审读重写后的 `speckit-intake/SKILL.md`、`AGENTS.md` 与 `docs/development.md`，确认全部英文枚举一致、锚点有效且 `pnpm format && pnpm check` 通过。

- [X] T009 [P] [US5] 重写 `.dsh/skills/speckit-intake/SKILL.md` 为英文：统一 front matter、`issues.md` 表头、Classification 与 Status 枚举（`Open`、`Routed`、`Resolved`、`Waived`、`Withdrawn`），梳理清晰分节与规则，保留全部既有行为（I-001）
- [X] T010 [P] [US5] 重写 `AGENTS.md` 的 `# 开发流程` 节并将 `# 流程途中收到报告` 并入其中，优化语言与结构，与英文 `issues.md` 状态值对齐（I-001）
- [X] T011 [US5] 更新 `docs/development.md` 中指向 `AGENTS.md` 的锚点链接，补充 `CHANGELOG.md`，更新 `specs/031-phase-commit-rules/issues.md` 中 `I-001` 状态为 `Resolved`，运行 `pnpm format && pnpm check`（I-001）

**Checkpoint**: `speckit-intake`、`AGENTS.md` 与 `docs/development.md` 风格统一、结构清晰、门禁通过。

---

## Phase 6: 下沉门禁到 skill、精简主流程表与明确并行/分析触发规则（I-002）

**Goal**: 消除 `AGENTS.md` 主流程表对单个 skill 细则的复述，将两处 `Open` issue 门禁直接写入 `speckit-tasks` 与 `speckit-worktree-finish`，明确 `speckit-analyze` 必做条件并将 `[P]` 任务子代理并行由可选改为 MUST。

**Independent Test**: 审读 `AGENTS.md`、四份受影响的 skill/扩展源码与 `docs/development.md`，确认无复述、哈希一致且 `pnpm format && pnpm check` 通过。

- [X] T012 [P] [US5] 精简 `AGENTS.md` 的 `# 开发流程`：主流程表仅保留「步骤 | skill | 触发条件」；明确 `speckit-analyze` 为按需，变更涉及广泛或改动较多、用户提出 issue 达到 2 次或 `issues.md` 中 issue 总数大于 10 时必做；将阶段内 `[P]` 任务改为 MUST 使用子代理并行完成（I-002）
- [X] T013 [P] [US2] 更新 `.dsh/skills/speckit-tasks/SKILL.md`：在 `1. Review gate` 补入 `issues.md`（若存在）中 `Open` issue 须先落入任务或标记 `Waived` 的检查门禁（I-002）
- [X] T014 [P] [US3] 更新 `.dsh/skills/speckit-implement/SKILL.md`：将执行规则中 `[P]` 任务的并行描述改为 MUST 使用子代理并行完成（I-002）
- [X] T015 [P] [US4] 更新 `.specify/extensions/worktree/commands/speckit.worktree.finish.md` 并同步 `.dsh/skills/speckit-worktree-finish/SKILL.md`（保留 front matter）：在 Deliver 模式的 `Preconditions` 中补入 `issues.md`（若存在）核对门禁，要求全部 `Open` issue 先解决或标记 `Waived`（I-002）
- [X] T016 [US5] 更新 `docs/development.md` 的核心 skill 本地补丁登记，同步 `.specify/integrations/dsh.manifest.json` 哈希，更新 `CHANGELOG.md` 与 `specs/031-phase-commit-rules/issues.md`（`I-002` 标为 `Resolved`），运行 `pnpm format && pnpm check` 验证门禁（I-002）

**Checkpoint**: 门禁归属对应 skill，`AGENTS.md` 零复述，新规则全面闭环。

---

## Phase 7: 单一归属终极收口与全链路对齐（I-003）

**Goal**: 将 `speckit-intake` 并入 `AGENTS.md` 主流程表末无编号行，将任务回退分级规则与 `[P]` 并行规则彻底下沉到对应 skill，`AGENTS.md` 仅保留全局提交规则与 `speckit-analyze` 说明，同步文档锚点与 manifest 哈希并执行 `speckit-analyze` 与质量门禁。

**Independent Test**: 核对 `AGENTS.md`、`speckit-intake/SKILL.md`、`speckit-implement/SKILL.md`、`docs/development.md` 与 `dsh.manifest.json` 无复述、无漂移，且 `pnpm format && pnpm check` 通过。

- [X] T017 [P] [US5] 精简 `AGENTS.md` 的 `# 开发流程`：在 `## 主流程` 表末增加无编号行 `speckit-intake`（触发条件：流程任意阶段收到缺陷、新需求或需求更正时），删除 `## 中途报告` 与 `## 任务废弃与回退`，将 `## 提交与实施` 精简为 `## 提交规则`（移除 `[P]` 条目），保留用户调整后的 `## 关于 speckit-analyze 的说明`（I-003）
- [X] T018 [P] [US3] 更新 `.dsh/skills/speckit-intake/SKILL.md`：在 `Corrections, Withdrawals & Reverts` 中补全已提交任务废弃或回退的分级处置规则（局部作废走正向新阶段提交，不对原阶段 commit 执行 `git revert`；仅整阶段作废且无后续依赖时使用 `git revert --no-commit` 并留痕）（I-003）
- [X] T019 [P] [US3] 更新 `.dsh/skills/speckit-implement/SKILL.md`：将步骤 6 中 `[P]` 任务的并行描述更新为 `parallel tasks marked [P] may be executed in parallel using subagents`，作为 `[P]` 并行规则的单一归属（I-003）
- [X] T020 [US5] 更新 `docs/development.md`（锚点指向 `AGENTS.md#主流程` 并同步本地补丁登记）、同步 `.specify/integrations/dsh.manifest.json` 哈希、更新 `CHANGELOG.md` 与 `specs/031-phase-commit-rules/issues.md`（`I-003` 标为 `Resolved`），执行跨产物一致性检查（`speckit-analyze`）并运行 `pnpm format && pnpm check`（I-003）

**Checkpoint**: 全部规则严格单一归属，跨产物一致性与质量门禁全部通过。

---

## Phase 8: 显式编排 worktree-create 并彻底移除 extension hooks（I-004）

**Goal**: 在 `AGENTS.md` 与 `docs/development.md` 显式编排步骤 1 `speckit-worktree-create`，删除 `.specify/extensions.yml` 与 `extension.yml` 中的 `hooks`，清理 worktree 命令/skill 的 hook 文案。

**Independent Test**: 核对 `AGENTS.md`、`docs/development.md`、worktree 源码与渲染 skill 不再残留无效 hook 引用，且 `pnpm format && pnpm check` 与 `speckit-analyze` 通过。

- [ ] T021 [P] [US5] 更新 `AGENTS.md`：将 `speckit-worktree-create` 作为步骤 1 显式加入 `## 主流程` 表（步骤 1–8 及末行 `speckit-intake`），同步更新 `# 开发流程` 首句入口（I-004）
- [ ] T022 [P] [US5] 删除 `.specify/extensions.yml`，并移除 `.specify/extensions/worktree/extension.yml` 中的 `hooks` 节（I-004）
- [ ] T023 [P] [US5] 更新 `.specify/extensions/worktree/commands/speckit.worktree.{create,finish}.md` 并同步 `.dsh/skills/speckit-worktree-{create,finish}/SKILL.md`（保留 front matter），清理 `before_specify` 与 `after_implement` hook 文案（I-004）
- [ ] T024 [US5] 更新 `docs/development.md`（同步步骤 1–8 流程表并从文件地图移除 `extensions.yml`）与 `CHANGELOG.md`，将 `specs/031-phase-commit-rules/issues.md` 中 `I-004` 标为 `Resolved`，执行 `speckit-analyze` 跨产物核对与 `pnpm format && pnpm check`（I-004）

**Checkpoint**: 全流程显式编排完成，无残留无效 hook 配置，质量门禁与一致性校验通过。

---

## Dependencies & Execution Order

- **Phase 1** → 无前置依赖，优先确立全局规则。
- **Phase 2** → 依赖 Phase 1；阶段内 `T002`、`T003` 操作不同文件，可并行执行。
- **Phase 3** → 依赖 Phase 1；阶段内 `T004`、`T005` 操作不同文件，可并行执行。
- **Phase 4** → 依赖 Phase 2 与 Phase 3 完成（`T007` 须在所有核心 skill 编辑完成后计算哈希；`T008` 为最终门禁验收）。
- **Phase 5** → 依赖 Phase 1–4 冻结完成（`I-001`）；阶段内 `T009`、`T010` 操作不同文件可并行执行，`T011` 收尾验证。
- **Phase 6** → 依赖 Phase 1–5 冻结完成（`I-002`）；阶段内 `T012`、`T013`、`T014`、`T015` 操作不同文件 MUST 使用子代理并行执行，`T016` 收尾同步与验证。
- **Phase 7** → 依赖 Phase 1–6 冻结完成（`I-003`）；阶段内 `T017`、`T018`、`T019` 操作不同文件可并行执行，`T020` 收尾同步、`speckit-analyze` 与验证。
- **Phase 8** → 依赖 Phase 1–7 冻结完成（`I-004`）；阶段内 `T021`、`T022`、`T023` 操作不同文件可并行执行，`T024` 收尾同步、`speckit-analyze` 与验证。
