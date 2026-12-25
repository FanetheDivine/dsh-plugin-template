# Tasks: 脚本调用示例改为直接执行

**Input**: Design documents from `/specs/041-direct-script-invocation/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `quickstart.md`

**Organization**: 按用户故事分阶段，便于独立验收。原则 II 禁止测试 shell 脚本与静态文案，本任务列表不包含单元测试任务，验证方式为 `quickstart.md` 的 grep、可执行位检查、脚本直接执行与交付门禁。

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: 工作区与规格文档已由前置步骤准备。

本阶段无文件变更任务，不单独提交。

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: 补齐脚本可执行位，保证两个用户故事的直接调用在 POSIX 上成立。

- [X] T001 [P] 将 `.dsh/skills/real-device-test/scripts/gui-down.sh` 的 Git 索引 mode 设为 `100755`
- [X] T002 [P] 将 `.dsh/skills/release/scripts/wait-ci-run.sh` 的 Git 索引 mode 设为 `100755`
- [X] T003 [P] 将 `.dsh/skills/release/scripts/wait-npm-version.sh` 的 Git 索引 mode 设为 `100755`
- [X] T004 [P] 将 `.specify/scripts/sync-baseline.sh` 的 Git 索引 mode 设为 `100755`
- [X] T005 [P] 将 `.specify/scripts/wait-pr-checks.sh` 的 Git 索引 mode 设为 `100755`
- [X] T006 [P] 将 `.specify/scripts/wait-pr-merge.sh` 的 Git 索引 mode 设为 `100755`

**Checkpoint**: 全部 `.sh` 脚本索引 mode 为 `100755`，两个用户故事可开始实现。

---

## Phase 3: User Story 1 - 文档中的脚本示例直接执行 (Priority: P1) 🎯 MVP

**Goal**: skill、参考文档与历史 spec quickstart 中的 `bash <script>.sh` 示例改为直接调用脚本路径。

**Independent Test**: `git grep` 确认文档与 skill 中无 `bash <script>.sh` 调用示例，直接执行示例脚本成功。

- [X] T007 [P] [US1] 修改 `.dsh/skills/real-device-test/SKILL.md` 中 3 处 `bash` 调用示例为直接执行脚本路径
- [X] T008 [P] [US1] 修改 `.dsh/skills/real-device-test/references/pitfalls.md` 中 1 处 `eval "$(bash ...)"` 示例为直接执行
- [X] T009 [P] [US1] 修改 `specs/005-upgrade-dsh-deps/quickstart.md` 中 `setup-env.sh` 示例为直接执行
- [X] T010 [P] [US1] 修改 `specs/008-web-client-example/quickstart.md` 中 `setup-env.sh` 与 `gui-up.sh` 示例为直接执行
- [X] T011 [P] [US1] 修改 `specs/011-plugin-config-panel/quickstart.md` 中 `setup-env.sh` 与 `gui-up.sh` 示例为直接执行
- [X] T012 [P] [US1] 修改 `specs/013-i18n-metadata/quickstart.md` 中 `setup-env.sh` 示例为直接执行
- [X] T013 [P] [US1] 修改 `specs/020-hot-plugin-update/quickstart.md` 中 `setup-env.sh` 与 `gui-up.sh` 示例为直接执行
- [X] T014 [P] [US1] 修改 `specs/033-gui-port-fallback/quickstart.md` 中 `gui-up.sh` 示例为直接执行
- [X] T015 [P] [US1] 修改 `specs/036-tests-and-scripts/quickstart.md` 中 6 处 `setup-env.sh`、`gui-up.sh`、`gui-down.sh`、`wait-pr-checks.sh`、`wait-pr-merge.sh`、`wait-ci-run.sh` 示例为直接执行，保留 `WORKTREE_GH="<mock-gh>"` 环境变量前缀
- [X] T016 [P] [US1] 修改 `specs/040-release-skill-paths/quickstart.md` 中 `wait-ci-run.sh` 与 `wait-npm-version.sh` 示例为直接执行

**Checkpoint**: 文档与 skill 示例中不再出现 `bash <script>.sh`。

---

## Phase 4: User Story 2 - 脚本帮助与输出给出直接调用命令 (Priority: P1)

**Goal**: 脚本用法注释、错误提示、输出命令与脚本内部调用改为直接执行。

**Independent Test**: 触发脚本用法与环境错误提示，输出中的命令使用 `./<script>.sh`；`setup-env.sh` 输出的后续命令不带 `bash`。

- [X] T017 [P] [US2] 修改 `.dsh/skills/real-device-test/scripts/gui-down.sh` 用法注释与参数错误提示为 `./gui-down.sh`
- [X] T018 [P] [US2] 修改 `.dsh/skills/real-device-test/scripts/gui-up.sh` 用法注释与参数错误提示为 `./gui-up.sh`，并将两处内部 `bash "$SCRIPTS_DIR/gui-down.sh"` 改为直接执行
- [X] T019 [P] [US2] 修改 `.dsh/skills/real-device-test/scripts/setup-env.sh` 顶部用法、参数错误与输出命令为 `./setup-env.sh`、`"$SCRIPTS_DIR/gui-up.sh"`、`"$SCRIPTS_DIR/gui-down.sh"`
- [X] T020 [P] [US2] 修改 `.dsh/skills/real-device-test/scripts/browser-test.mjs` 中 `RDT_GUI_URL` 错误提示为 `eval "$(./gui-up.sh <profile名>)"`

**Checkpoint**: 脚本提示与输出不再出现 `bash` 前缀，脚本内部直接调用 `gui-down.sh`。

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: 全仓验证与交付门禁。

- [X] T021 按 `specs/041-direct-script-invocation/quickstart.md` 执行 grep、索引 mode 与直接执行验证
- [X] T022 运行 `pnpm format && pnpm run full-check` 并确认退出码为 0

---

## Phase 6: PR Feedback

**Purpose**: 修复 PR 评审反馈，确保每个受影响示例可直接执行。

- [X] T023 修改 `specs/036-tests-and-scripts/quickstart.md` 中失效的 `.specify/scripts/wait-ci-run.sh` 路径为 `.dsh/skills/release/scripts/wait-ci-run.sh`
- [X] T024 修改 `.dsh/skills/real-device-test/scripts/gui-up.sh`、`gui-down.sh`、`setup-env.sh` 的用法注释为仓库相对路径，参数错误提示使用 `$0`
- [X] T025 修改 `.dsh/skills/real-device-test/scripts/browser-test.mjs` 的 `RDT_GUI_URL` 错误提示为仓库相对路径，并直接执行验证 setup-env、gui-up 与 gui-down 调用链路

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: 无任务。
- **Foundational (Phase 2)**: 无前置任务，阻塞 US1 与 US2 的直接执行验证。
- **User Story 1 (Phase 3)**: 依赖 Phase 2。
- **User Story 2 (Phase 4)**: 依赖 Phase 2，与 US1 文件不重叠。
- **Polish (Phase 5)**: 依赖 Phase 3 与 Phase 4。
- **PR Feedback (Phase 6)**: 依赖 Phase 5，处理 PR 评审反馈。

### Parallel Opportunities

- T001 至 T006 可并行处理不同脚本的索引 mode。
- T007 至 T016 可并行处理不同文档。
- T017 至 T020 可并行处理不同脚本与消息文件。

### Within Each User Story

- 按任务完成对应文件修改后，统一执行该用户故事的独立验证。
- 每个实施阶段完成后提交，包含本阶段产出与对应任务勾选。

---

## Implementation Strategy

1. 完成 Phase 2 并提交可执行位变更。
2. 完成 Phase 3 并提交文档示例变更。
3. 完成 Phase 4 并提交脚本提示与内部调用变更。
4. 执行 Phase 5 验证与 `pnpm format && pnpm run full-check`，提交收尾结果。
