---
description: "Task list for unifying release skill script invocation paths"
---

# Tasks: 统一 release skill 脚本调用路径

**Input**: Design documents from `specs/040-release-skill-paths/`

**Prerequisites**: `plan.md` (required), `spec.md` (required), `research.md`, `quickstart.md`

**Organization**: Single MVP user story for documentation path alignment, followed by final verification.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., `US1`)
- Include exact file paths in descriptions

## Phase 1: Setup & Foundational

**Purpose**: 确认待修改文件与脚手架路径就绪（无额外基础设施变更）

- [X] T001 确认 `.dsh/skills/release/scripts/wait-ci-run.sh` 与 `.dsh/skills/release/scripts/wait-npm-version.sh` 存在且与 `.dsh/skills/release/SKILL.md` 及 `CHANGELOG.md` 现状一致

---

## Phase 2: User Story 1 - 统一 release skill 命令块中的脚本路径 (Priority: P1) 🎯 MVP

**Goal**: 将 `release` skill 的 `sh` 命令块脚本路径与 `CHANGELOG.md` 描述统一为仓库根目录相对路径 `.dsh/skills/release/scripts/`。

**Independent Test**: 按 `specs/040-release-skill-paths/quickstart.md` 在仓库根目录执行两个脚本的 `--help` 并检查引用一致性。

### Implementation for User Story 1

- [X] T002 [P] [US1] 将步骤 4 与步骤 5 的脚本调用路径更新为 `.dsh/skills/release/scripts/wait-ci-run.sh <run-id>` 与 `.dsh/skills/release/scripts/wait-npm-version.sh` in `.dsh/skills/release/SKILL.md`
- [X] T003 [P] [US1] 同步更新 `## Unreleased` 中 `release` skill 脚本调用路径描述 in `CHANGELOG.md`

**Checkpoint**: `release` skill 命令块与 `CHANGELOG.md` 均已改用仓库根目录相对路径，可独立验证。

---

## Phase 3: Polish & Cross-Cutting Concerns

**Purpose**: 宪章审查、端到端路径验证与全量门禁

- [ ] T004 对照 `.specify/constitution.md` 原则 II、III、V、VII 审查 `.dsh/skills/release/SKILL.md` 与 `CHANGELOG.md` 及测试范围合规性
- [ ] T005 按 `specs/040-release-skill-paths/quickstart.md` 验证仓库根目录直接执行 `.dsh/skills/release/scripts/wait-ci-run.sh --help` 与 `.dsh/skills/release/scripts/wait-npm-version.sh --help`，并运行 `pnpm format && pnpm run full-check`

---

## Dependencies & Execution Order

- **Phase 1**: 已在规划阶段确认文件存在，可直接进入 Phase 2。
- **Phase 2 (US1)**: `T002` 与 `T003` 修改不同文件，可并行执行。
- **Phase 3 (Polish)**: `T004`、`T005` 依赖 `T002`、`T003` 完成。

## Implementation Strategy

### MVP Scope

仅包含 Phase 2 (`T002`, `T003`) 与 Phase 3 (`T004`, `T005`)，全部完成后即可交付验收。
