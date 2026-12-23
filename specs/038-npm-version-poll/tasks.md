# Tasks: 发布流程轮询 npm 版本

**Input**: Design documents from `specs/038-npm-version-poll/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, quickstart.md

## Phase 1: User Story 1 - 发布后自动等待 npm 版本与本地版本一致 (Priority: P1)

**Goal**: 新增 `.specify/scripts/wait-npm-version.sh`，轮询 `npm view` 直到版本一致、超时或连续错误。

**Independent Test**: 按 quickstart.md 用桩 `npm` 验证版本一致、延迟发布、超时与连续失败四类场景的输出与退出码。

- [X] T001 [US1] 创建可执行脚本 `.specify/scripts/wait-npm-version.sh`，从仓库根目录 `package.json` 读取 `Inputs.package` 与 `Inputs.targetVersion`，支持 `--package`、`--version`、`--interval`、`--timeout`、`--max-errors` 参数与 `NPM_BIN` 环境变量，非法参数或缺失字段输出错误并退出非 0
- [X] T002 [US1] 在 `.specify/scripts/wait-npm-version.sh` 实现轮询状态 `PollState.startedAt`、`PollState.lastVersion`、`PollState.errorCount`：匹配目标版本退出 0；版本变化输出摘要；未变化周期零输出；查询失败或空输出按 `errorCount` 重试并在超限时退出非 0；达到 `timeout` 输出含最后观测版本的超时行并退出非 0
- [X] T003 [US1] 按 `specs/038-npm-version-poll/quickstart.md` 用桩 `npm` 验证版本一致、延迟发布、超时与连续失败四类场景的输出与退出码

**Checkpoint**: 脚本可独立运行并满足 FR-001 至 FR-005。

---

## Phase 2: User Story 2 - `release` skill 与文档统一引用轮询脚本 (Priority: P2)

**Goal**: `release` skill、脚本清单与变更日志引用新脚本。

**Independent Test**: 核对 `.dsh/skills/release/SKILL.md`、`docs/development.md` 与 `CHANGELOG.md` 的引用与说明。

- [ ] T004 [P] [US2] 更新 `.dsh/skills/release/SKILL.md` 第 5 步为运行 `.specify/scripts/wait-npm-version.sh`，并将失败处理表中 npm 版本未更新条目改为轮询超时处理
- [ ] T005 [P] [US2] 在 `docs/development.md` 脚本清单增加 `wait-npm-version.sh` 条目
- [ ] T006 [P] [US2] 在 `CHANGELOG.md` 的 `## Unreleased` 增加本次变更条目

**Checkpoint**: skill 与文档指向新脚本，无残留单次 `npm view dsh-plugin-template version` 调用。

---

## Phase 3: Polish & Cross-Cutting Concerns

- [ ] T007 运行 `pnpm format && pnpm run full-check`，确认退出码为 0
- [ ] T008 复核 `specs/038-npm-version-poll/quickstart.md` 命令与脚本实际参数一致

---

## Dependencies & Execution Order

- 阶段 1 先于阶段 2；阶段 2 的三个任务可并行。
- 阶段 3 在阶段 1、2 完成后执行。
- 按宪章原则 II 不为 shell 脚本新增单元测试，T003 为手动桩验证。
