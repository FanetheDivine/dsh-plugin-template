---
description: "Task list for 038-quiet-build-dev"
---

# Tasks: 收紧 build 与 dev 脚本输出噪音

**Input**: Design documents from `specs/038-quiet-build-dev/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `quickstart.md`

**Organization**: 按用户故事独立分阶段组织；本变更不涉及源码函数或前端 UI，无 Setup/Foundational 前置设施与独立单测新增（符合宪章原则 II）。

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 不同文件且无前置依赖，可并行执行
- **[Story]**: 对应用户故事编号（`US1`、`US2`）

---

## Phase 1: User Story 1 - `pnpm build` 正常构建保持克制输出且失败时暴露完整诊断 (Priority: P1) 🎯 MVP

**Goal**: 消除 `pnpm build` 中 `tsdown` 的 `info` 级别冗余输出，保留警告、错误与 `test:dist` 既有行为。

**Independent Test**: 执行 `pnpm run build`，正常构建时 `tsdown` 阶段零输出且退出码为 0；临时引入语法错误时完整输出构建错误并以非零退出码退出。

### Implementation & Verification for User Story 1

- [X] T001 [US1] 更新 `package.json` 的 `scripts.build`，将 `tsdown` 改为 `tsdown --logLevel warn`，保持 `tsc -p tsconfig.build.json && pnpm run test:dist --reporter=minimal --silent=passed-only` 不变
- [X] T002 [US1] 按 `specs/038-quiet-build-dev/quickstart.md` 第 1、3 步验证 `package.json` 的 `pnpm run build` 正常零 `tsdown` 噪音与语法错误非零退出（测试后还原临时改动）

**Checkpoint**: `pnpm build` 可独立验证且产物与错误语义完整。

---

## Phase 2: User Story 2 - `pnpm dev` 监听构建保持安静且异常可见 (Priority: P1)

**Goal**: 消除 `pnpm dev` 在监听启动与热重建时的 `info` 级别冗余输出与清屏动作，保留警告与错误。

**Independent Test**: 启动 `pnpm run dev`，确认首次构建与触碰源码重建阶段无启动横幅、体积表与清屏序列，且产物按最新源码更新。

### Implementation & Verification for User Story 2

- [X] T003 [US2] 更新 `package.json` 的 `scripts.dev`，将 `tsdown --watch` 改为 `tsdown --watch --logLevel warn`
- [X] T004 [US2] 按 `specs/038-quiet-build-dev/quickstart.md` 第 2 步验证 `package.json` 的 `pnpm run dev` 启动与源码保存重建均安静且产物更新（测试后还原临时改动并停止监听进程）

**Checkpoint**: `pnpm build` 与 `pnpm dev` 均已独立验证通过。

---

## Phase 3: Polish & Cross-Cutting Concerns

**Purpose**: 同步变更记录、审查合规并执行全量质量门禁。

- [ ] T005 在 `CHANGELOG.md` 的 `## Unreleased` → `### Changed` 新增一条记录，说明 `pnpm build` 与 `pnpm dev` 将 `tsdown` 日志级别设为 `warn`
- [ ] T006 复核宪章原则 II、IV、VII 合规性并执行 `pnpm format && pnpm run full-check`（参考 `specs/038-quiet-build-dev/quickstart.md` 第 4 步），确认退出码为 0

---

## Dependencies & Execution Order

- **Phase 1 (US1)** 与 **Phase 2 (US2)** 均修改 `package.json` 相邻两行，按顺序串行执行并在每阶段结束单独 commit。
- **Phase 3 (Polish)** 依赖 Phase 1 与 Phase 2 全部完成。
- **MVP Scope**: 完成 Phase 1（T001–T002）即解决 `pnpm build` 与 `full-check` 输出噪音。
