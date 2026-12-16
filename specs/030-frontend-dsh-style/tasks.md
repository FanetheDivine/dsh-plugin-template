# Tasks: 前端 UI 遵循 DSH 原生风格约束

**Input**: `specs/030-frontend-dsh-style/` 下的 [plan.md](./plan.md)、[spec.md](./spec.md)、[research.md](./research.md)、[quickstart.md](./quickstart.md)

**Tests**: 仅修订约束与文档，不新增测试；每个阶段通过 `pnpm format && pnpm check` 验证。

**Organization**: 每个阶段对应一个 commit。

## Phase 1: Setup

- [X] T001 在 worktree 根目录运行 `pnpm install` 并确认 `pnpm check` 在改动前通过；提交 `specs/030-frontend-dsh-style/`

---

## Phase 2: User Story 1、2 - 宪章新增原则 VI（前端 UI 风格）(Priority: P1) 🎯 MVP

**Goal**: 在宪章新增原则 `VI. 前端 UI 风格`，覆盖 DSH 原生风格（MUST）、原组件微调与自带组件/CSS 复用（SHOULD）以及 Complexity Tracking 例外机制，并将版本升至 `2.2.0`。

**Independent Test**: 按 [quickstart.md](./quickstart.md) 第 2 步核对 `.specify/memory/constitution.md`。

- [ ] T002 [US1] 按 [research.md](./research.md#r1-宪章原则-vi-正文) R1 在 `.specify/memory/constitution.md` 新增原则 `VI. 前端 UI 风格`，更新版本号为 `2.2.0`、`Last Amended` 为 `2026-12-16` 并同步顶部 Sync Impact Report
- [ ] T003 [US2] 运行 `pnpm format && pnpm check`，提交 `.specify/memory/constitution.md` 与任务状态更新

---

## Phase 3: User Story 3 - 技术文档链接引用 (Priority: P2)

**Goal**: `docs/development.md` 的前端构建章节通过单行链接指向宪章原则 VI，保持单一归属且不复述条文。

**Independent Test**: 按 [quickstart.md](./quickstart.md) 第 3 步核对 `docs/development.md`。

- [ ] T004 [US3] 按 [research.md](./research.md#r2-技术文档链接引用) R2 在 `docs/development.md` 的 `## 前端构建` 小节末尾追加指向宪章原则 VI 的单行链接
- [ ] T005 [US3] 运行 `pnpm format && pnpm check`，提交 `docs/development.md` 与任务状态更新

---

## Phase 4: Polish & Cross-Cutting Concerns

**Goal**: 更新 `CHANGELOG.md` 并完成最终全量验证。

**Independent Test**: 按 [quickstart.md](./quickstart.md) 第 1 至 4 步逐项验收。

- [ ] T006 在 `CHANGELOG.md` 的 `Unreleased` 下记录本次宪章 v2.2.0 修订与 `docs/development.md` 链接引用
- [ ] T007 按 [quickstart.md](./quickstart.md) 校验全部修改文件与 `git diff --stat main`（确认 `src/` 与 `tests/` 无改动），运行 `pnpm format && pnpm check`，提交 `CHANGELOG.md` 与最终任务状态

---

## Dependencies

- Phase 1 → Phase 2 → Phase 3 → Phase 4。
- 全部任务按阶段顺序执行，无跨文件并行批次。
