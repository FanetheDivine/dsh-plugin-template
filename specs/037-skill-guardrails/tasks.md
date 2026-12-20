---
description: "Task list for Spec Kit skill guardrails and research template"
---

# Tasks: Spec Kit Skill 护栏补齐与研究产物约定

**Input**: Design documents from `/specs/037-skill-guardrails/`

**Prerequisites**: `plan.md` (required), `spec.md` (required), `research.md`, `quickstart.md`, `issues.md`

**Organization**: Tasks are grouped by user story so each story can be completed, verified, and committed independently. Per `.specify/constitution.md` Principle II, this feature modifies only Markdown skills, templates, and docs; no static-text unit tests are added, and final verification runs `pnpm format && pnpm run full-check`.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (`US1`, `US2`, `US3`)
- Include exact file paths in descriptions

---

## Phase 1: User Story 1 - 收尾与核心流程阶段安全与前置护栏 (Priority: P1) 🎯 MVP

**Goal**: 在 `speckit-worktree-finish` 与其余核心流程 skill 中补齐主工作区拦截、deliver 禁止强删、分支格式校验与前置产物缺失中止条件。

**Independent Test**: 核查 5 个目标 `SKILL.md`，确认分支末段 `^[0-9]{3,}-` 校验、缺失前置产物中止提示以及 `speckit-worktree-finish` 的主工作区拦截与 deliver 模式禁止强删均准确落盘且行数增幅 ≤ 10 行。

- [X] T001 [P] [US1] Add `## Preconditions` (`WORKTREE_PATH == MAIN_WORKTREE` and `^[0-9]{3,}-` branch guard) and deliver-mode no-force-removal guard in `.dsh/skills/speckit-worktree-finish/SKILL.md`
- [X] T002 [P] [US1] Add branch format guard (`^[0-9]{3,}-`) and missing `spec.md`/`plan.md` abort guard in `.dsh/skills/speckit-tasks/SKILL.md`
- [X] T003 [P] [US1] Add branch format guard (`^[0-9]{3,}-`) and missing `spec.md`/`plan.md`/`tasks.md` abort guard in `.dsh/skills/speckit-analyze/SKILL.md`
- [X] T004 [P] [US1] Add branch format guard (`^[0-9]{3,}-`) and missing `spec.md`/`plan.md`/`tasks.md` abort guard in `.dsh/skills/speckit-converge/SKILL.md`
- [X] T005 [P] [US1] Add branch format guard (`^[0-9]{3,}-`) in `.dsh/skills/speckit-intake/SKILL.md`

**Checkpoint**: `speckit-worktree-finish` 与 4 个核心 skill 的前置安全护栏全部到位。

---

## Phase 2: User Story 2 - 实施阶段规格读取、分阶段提交与敏感信息防护 (Priority: P1)

**Goal**: 在 `speckit-implement` 中补齐前置校验、`spec.md` 显式读取、每阶段收口 commit 提示以及禁止提交环境变量与关键密钥的红线约束。

**Independent Test**: 核查 `.dsh/skills/speckit-implement/SKILL.md`，确认 Step 1 校验分支与 `spec.md`/`plan.md`/`tasks.md`、Step 2 显式读取 `spec.md`、Step 3 要求每阶段按 `AGENTS.md` 规则提交且禁止暂存或提交 `.env*`、私钥、API key、token 等敏感凭证。

- [X] T006 [US2] Add branch and prerequisite guards, explicit `spec.md` read, per-phase commit reminder per `AGENTS.md`, and prohibition on staging/committing `.env*`, private keys, API keys, tokens, or secrets in `.dsh/skills/speckit-implement/SKILL.md`

**Checkpoint**: `speckit-implement` 规格闭环、分阶段提交与防敏感信息入库规则完整生效。

---

## Phase 3: User Story 3 - 研究产物模板与外部缓存公开引用约束 (Priority: P2)

**Goal**: 新增 `research.md` 统一结构模板，并在 `speckit-specify` 与 `speckit-plan` 中落实分支/前置校验、模板读取及外部缓存公开引用（宪章原则 V）约束。

**Independent Test**: 核查 `.specify/templates/research-template.md`、`.dsh/skills/speckit-specify/SKILL.md` 与 `.dsh/skills/speckit-plan/SKILL.md`，确认三段研究结构清晰、两阶段引用一致、私有外部来源仅保留脱敏摘要且省略私有 URL。

- [X] T007 [US3] Create `.specify/templates/research-template.md` with optional `External References` (Principle V public-URL rule), `Repository Findings`, and `Technical Decisions` sections
- [X] T008 [P] [US3] Add branch format guard, `.specify/templates/research-template.md` initialization, and Constitution Principle V public-reference guard for `references/` and `research.md` in `.dsh/skills/speckit-specify/SKILL.md`
- [X] T009 [P] [US3] Add branch and missing `spec.md` guards, `.specify/templates/research-template.md` alignment, and Constitution Principle V public-reference guard for new external caches in `.dsh/skills/speckit-plan/SKILL.md`

**Checkpoint**: 两阶段研究产物模板与公开引用护栏就绪。

---

## Phase 4: Polish & Verification

**Purpose**: 同步开发者文档与变更日志，按 `quickstart.md` 完成人工核查与仓库全量门禁回归。

- [X] T010 [P] Sync Spec Kit maintenance notes for `research-template.md`, public-reference caching, and skill guardrails in `docs/development.md`
- [X] T011 [P] Add an entry under `## Unreleased` describing the skill guardrails and research template updates in `CHANGELOG.md`
- [X] T012 Verify all `quickstart.md` checks (including per-skill line growth <= 10 lines and public-reference compliance) and run `pnpm format && pnpm run full-check` on repository files

---

## Phase 5: Issue I-002 - Deliver Mode Restart PR Reuse

**Purpose**: 修复 `speckit-worktree-finish` 从第 6、7 步重启回第 2 步后重复执行 `gh pr create` 的缺陷。

- [X] T013 Update Step 5 in `.dsh/skills/speckit-worktree-finish/SKILL.md` to create a PR only when none exists for `<BRANCH_NAME>` and reuse the recorded `<PR>` on restarts
- [X] T014 Sync the `## Unreleased` entry in `CHANGELOG.md` and mark `I-002` `Resolved` in `specs/037-skill-guardrails/issues.md`
- [X] T015 Re-verify per-skill line growth <= 10 lines and run `pnpm format && pnpm run full-check` on repository files

---

## Phase 6: Issue I-003 - AGENTS.md Commit Rule Scope

**Purpose**: 将 `AGENTS.md` 的步骤提交规则限定为产生文件变更的步骤，消除与无改动步骤的歧义。

- [ ] T016 Narrow the per-step commit rule to file-changing steps in `AGENTS.md`
- [ ] T017 Sync the `## Unreleased` entry in `CHANGELOG.md` and mark `I-003` `Resolved` in `specs/037-skill-guardrails/issues.md`
- [ ] T018 Run `pnpm format && pnpm run full-check` on repository files

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (US1)**: No dependencies — start immediately.
- **Phase 2 (US2)**: Independent of Phase 1; executes sequentially so each phase produces its own commit per `AGENTS.md`.
- **Phase 3 (US3)**: `T007` creates `.specify/templates/research-template.md` before `T008` and `T009` reference it.
- **Phase 4 (Polish)**: Depends on Phases 1–3 completion; `T010` and `T011` run in parallel before `T012`.

### Parallel Opportunities

- Phase 1: `T001`–`T005` touch five distinct files and can run in parallel.
- Phase 3: `T008` and `T009` touch distinct files and can run in parallel after `T007`.
- Phase 4: `T010` and `T011` touch distinct files and can run in parallel before `T012`.

## Implementation Strategy

1. Complete Phase 1 (US1) → mark `T001`–`T005` `[X]` → commit Phase 1.
2. Complete Phase 2 (US2) → mark `T006` `[X]` → commit Phase 2.
3. Complete Phase 3 (US3) → mark `T007`–`T009` `[X]` → commit Phase 3.
4. Complete Phase 4 (Polish & Verification) → run `pnpm format && pnpm run full-check` → mark `T010`–`T012` `[X]` → commit Phase 4.
