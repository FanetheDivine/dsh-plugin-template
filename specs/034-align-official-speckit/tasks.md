---
description: "Task list for aligning Spec Kit main flow to official 1.5.2.dev0 and lightweight issue intake"
---

# Tasks: 对齐官方 Spec Kit 主流程与轻量化 Issue 分流

**Input**: Design documents from `/specs/034-align-official-speckit/`

**Prerequisites**: `plan.md` (required), `spec.md` (required for user stories), `research.md`, `quickstart.md`

**Tests**: 本特性为纯流程与文档变更，不新增测试文件；在 Polish 阶段执行 `quickstart.md` 专项验收与仓库质量门禁（`pnpm format && pnpm check && pnpm build`）。

**Organization**: 任务按 User Story 组织，每个阶段可独立交付、独立验证并形成对应 commit。

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 可并行执行（不同文件，无未完成依赖）
- **[Story]**: 所属用户故事（`US1`、`US2`、`US3`）
- 包含精确仓库内文件路径

---

## Phase 1: Foundational — 对齐产物模板与官方 `1.5.2.dev0` 基线

**Purpose**: 将 `.specify/templates/` 恢复为官方 `1.5.2.dev0` 结构，作为全部核心 skill 的共同基础

- [ ] T001 [P] 将 `.specify/templates/spec-template.md` 对齐官方 `1.5.2.dev0`（移除自定义 `Open Decisions`、`Clarifications`、`Review Record` 区块）
- [ ] T002 [P] 将 `.specify/templates/plan-template.md` 对齐官方 `1.5.2.dev0`（移除 `Status`、`Open Decisions`、`Clarifications`、`Review Record` 与 `Input` 行，顶部改为 `**Spec**: [spec.md](./spec.md)`）
- [ ] T003 核对 `.specify/templates/tasks-template.md`、`.specify/templates/checklist-template.md` 与 `.specify/templates/constitution-template.md` 与官方 `1.5.2.dev0` 一致（命令占位符渲染为 `/speckit-*`）

**Checkpoint**: 5 个模板文件全部与官方 `1.5.2.dev0` 一致

---

## Phase 2: User Story 1 — 9 个核心 Skill 回归官方主流程 (Priority: P1) 🎯 MVP

**Goal**: 将 9 个核心 skill 回归官方 `1.5.2.dev0`（`ef49c03`）正文与规则，同时保留去 CLI 外壳、去 hooks、按分支定位目录及 `clarify` 末尾检查点提示

**Independent Test**: 将 9 个核心 skill 与官方 `1.5.2.dev0` 逐文件 diff，确认除固定本地化适配（frontmatter、分支定位、本地模板/宪章路径、去 hooks、`clarify` 末尾检查点提示、`implement` 末尾 `/speckit-worktree-finish` 衔接）外 100% 一致

- [ ] T004 [P] [US1] 按官方 `1.5.2.dev0` 重写 `.dsh/skills/speckit-specify/SKILL.md`（保留 DSH frontmatter、去 hooks、按分支定位与直读 `.specify/templates/spec-template.md` 和 `.specify/constitution.md`）
- [ ] T005 [P] [US1] 按官方 `1.5.2.dev0` 重写 `.dsh/skills/speckit-clarify/SKILL.md`（保留 DSH frontmatter、去 hooks、按分支定位，并在完成报告与 `Done When` 明确澄清后等待用户在对话中检查规格再进入 `/speckit-plan`）
- [ ] T006 [P] [US1] 按官方 `1.5.2.dev0` 重写 `.dsh/skills/speckit-plan/SKILL.md`（保留 DSH frontmatter、去 hooks、按分支定位与直读 `.specify/templates/plan-template.md` 和 `.specify/constitution.md`）
- [ ] T007 [P] [US1] 按官方 `1.5.2.dev0`（含 PR #5458 受约束字段引用与自检）更新 `.dsh/skills/speckit-tasks/SKILL.md`（移除审查门禁、`issues.md` 校验与增量冻结规则，保留分支定位）
- [ ] T008 [P] [US1] 按官方 `1.5.2.dev0`（含 PR #5458 `data-model.md` 约束覆盖与漂移检测）更新 `.dsh/skills/speckit-analyze/SKILL.md`（保留分支定位与 `.specify/constitution.md`）
- [ ] T009 [P] [US1] 按官方 `1.5.2.dev0` 更新 `.dsh/skills/speckit-implement/SKILL.md`（移除审查门禁、`issues.md` 过滤、阶段 commit 与回退耦合，保留分支定位与验收后 `/speckit-worktree-finish` 提示）
- [ ] T010 [P] [US1] 按官方 `1.5.2.dev0`（含 PR #5785）核对并更新 `.dsh/skills/speckit-checklist/SKILL.md`、`.dsh/skills/speckit-constitution/SKILL.md` 与 `.dsh/skills/speckit-converge/SKILL.md`

**Checkpoint**: 9 个核心 skill 全部与官方 `1.5.2.dev0` 主流程对齐且不含旧门禁与 `issues.md` 耦合

---

## Phase 3: User Story 2 — 轻量化 `speckit-intake` 并彻底解耦其余 Skill (Priority: P2)

**Goal**: 将 `speckit-intake` 精简为纯记录与分流 skill，并移除 `speckit-worktree-finish` 中的 `issues.md` 校验，保证其余 11 个 skill 完全不提及 `issues.md` 或 `speckit-intake`

**Independent Test**: 检索除 `speckit-intake/SKILL.md` 外的其余 11 个 skill，确认 `issues.md` 与 `speckit-intake` 匹配数为 0，且 `speckit-intake/SKILL.md` 仅包含 7 列 4 状态表与分流规则

- [ ] T011 [P] [US2] 精简重写 `.dsh/skills/speckit-intake/SKILL.md`（分支定位、7 列 `issues.md` 表、4 状态 `Open`/`Routed`/`Resolved`/`Deferred`、按 `Implementation Gap` → `/speckit-converge` 与 `Spec Mismatch`/`New Requirement` → `/speckit-specify` 与 `Out of Scope` 延后分流）
- [ ] T012 [P] [US2] 移除 `.dsh/skills/speckit-worktree-finish/SKILL.md` 中关于 `FEATURE_DIR/issues.md` 与 `/speckit-intake` 的前置检查条目

**Checkpoint**: `speckit-intake` 轻量化完成且与其他 11 个 skill 零耦合

---

## Phase 4: User Story 3 — 同步流程文档并完成全量验收 (Priority: P3)

**Goal**: 同步更新 `AGENTS.md` 与 `docs/development.md`，并按 `quickstart.md` 完成全部一致性验证与质量门禁检查

**Independent Test**: 核对 `AGENTS.md`、`docs/development.md` 与 12 个 skill 及 5 个模板零矛盾，且 `pnpm format && pnpm check && pnpm build` 退出码为 0

- [ ] T013 [P] [US3] 更新 `AGENTS.md` 的「开发流程」节（标明两处检查点、`clarify` 必做、提问前先查代码库习惯、轻量 `speckit-intake` 说明及精简后的实施阶段提交规则）
- [ ] T014 [P] [US3] 更新 `docs/development.md` 的「Spec Kit 流程」「维护 Spec Kit 流程」与「文件地图」节，与更新后的模板、skill 与 `AGENTS.md` 保持一致且遵守文档单一归属规则
- [ ] T015 按 `specs/034-align-official-speckit/quickstart.md` 执行逐文件官方 diff 核对、零耦合与无残留检索以及公开引用核对
- [ ] T016 运行 `pnpm format && pnpm check && pnpm build`，确认所有检查、源码测试与产物测试退出码均为 0

**Checkpoint**: 文档一致、专项验收与质量门禁全部通过，可向用户汇报验收

---

## Dependencies & Execution Order

- **Phase 1 (Foundational)** → **Phase 2 (US1)** → **Phase 3 (US2)** → **Phase 4 (US3 & Verification)**
- Phase 1 内 T001、T002 可并行，随后执行 T003。
- Phase 2 内 T004–T010 涉及不同 skill 文件，可并行执行。
- Phase 3 内 T011、T012 涉及不同 skill 文件，可并行执行。
- Phase 4 内 T013、T014 可并行执行，完成后顺序执行 T015 与 T016。

## Implementation Strategy

先对齐模板（Phase 1）再对照官方 `1.5.2.dev0`（`ef49c03`）重写 9 个核心 skill（Phase 2，构成 MVP），接着轻量化 `speckit-intake` 并清理 `speckit-worktree-finish`（Phase 3），最后同步流程文档并运行全量验收与质量门禁（Phase 4）。
