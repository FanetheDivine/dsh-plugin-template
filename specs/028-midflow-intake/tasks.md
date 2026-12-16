# Tasks: 流程途中的报告接收与分流

**Input**: Design documents from `specs/028-midflow-intake/`

**Prerequisites**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [quickstart.md](./quickstart.md)

**Tests**: 不新增测试文件。本 feature 只改文档与 skill，验收走 `quickstart.md` 的手工场景与 `pnpm format && pnpm check`。

**Organization**: 按用户故事分组。每个阶段对应一个 commit（`AGENTS.md` 实施规则）。

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 可并行，指改动不同文件且无未完成依赖
- **[Story]**: 所属用户故事，仅用户故事阶段使用
- 任务描述带仓库内相对路径

## Phase 1: Setup

- [X] T001 新建 `.dsh/skills/speckit-intake/SKILL.md`，写 front matter（name、description、metadata.author、metadata.source 标明本仓库维护）与步骤骨架

---

## Phase 2: Foundational

**Purpose**: 触发与门禁。没有这一段，后续 skill 内容不会被调用

- [X] T002 在 `AGENTS.md` 的开发流程节新增「流程途中收到报告」小节：用户提出缺陷、新需求或需求更正时先执行 `speckit-intake`；只写触发与指向，不复制判定规则（FR-015）
- [X] T003 在 `AGENTS.md` 开发流程表第 4 步补「生成任务前核对待处理 issue，落进任务或记录豁免」（FR-018）
- [X] T004 在 `AGENTS.md` 开发流程表第 6 步补「执行前读取关联 issue 的最终状态，跳过已撤回或改判为无需实现的任务并在报告列出，不改写 `tasks.md`」（FR-024）
- [X] T005 在 `AGENTS.md` 开发流程表第 7 步补「收尾前核对 `issues.md`，待处理项先处理或记录豁免」（FR-014）

**Checkpoint**: 触发与门禁就位

---

## Phase 3: User Story 1 - 缺陷记为 issue 后二分分流 (Priority: P1) 🎯 MVP

**Goal**: 缺陷与新需求都能落成 issue，缺陷按两种判定分流

**Independent Test**: 在 `implement` 阶段报告一处缺陷，`issues.md` 出现一条 issue，判定唯一，随后执行 `speckit-converge` 且任务引用编号

- [X] T006 [US1] 在 `.dsh/skills/speckit-intake/SKILL.md` 写记录步骤：`specs/<NNN>-<name>/issues.md` 首次出现时创建；表格列含编号、日期、来源阶段、现象、期望、判定、去向、落点、状态、备注、关联产物；编号 `I-001` 只增不减；一条报告含两类时拆成两条；同一现象与落点重复上报时合并并更新日期，保留编号；正文只引用仓库内相对路径与公网 URL（FR-001 至 FR-003、FR-012、FR-016、FR-021、FR-022）
- [X] T007 [US1] 在同一 skill 写判定步骤：四个判定取值与「待确认」；缺陷只在「实现不符合 spec」与「spec 不符合预期」之间取值，依据是行为与 spec 文字是否一致；判不出来时提问（FR-004 至 FR-006）
- [X] T008 [US1] 在同一 skill 写路由步骤：判定为实现不符合 spec 时执行 `speckit-converge`，把落点（FR、SC、US-AC 或任务编号）作为输入，追加任务描述引用 issue 编号；判定为范围外时记录归属与处理意向，排期由用户当次决定（FR-007、FR-010）
- [X] T009 [US1] 在同一 skill 写明写入边界：`issues.md` 只由本 skill 写入，其他命令只读；记录先于路由，路由失败或暂缓时状态停在待处理（FR-011、FR-017）

**Checkpoint**: US1 可独立验收（quickstart 场景 1）

---

## Phase 4: User Story 2 - 新需求记为 issue 后就地更新当前 spec (Priority: P1)

**Goal**: 新需求不新建目录与分支，直接在当前 spec 追加

**Independent Test**: 报告新功能后，`spec.md` 增加对应需求，`specs/` 无新目录，`Status` 回到 `Draft`

- [X] T010 [US2] 在 `.dsh/skills/speckit-specify/SKILL.md` 的建目录步骤加就地更新分支：`spec.md` 已存在时读取现有内容，只改受影响章节，缺失章节追加，状态置 `Draft`，保留未涉及章节与审查记录；重新生成 plan 与 tasks 前保留仍然有效的决定与已完成任务记录（FR-009、FR-019、FR-020）
- [X] T011 [US2] 按新文件内容重算 SHA-256，更新 `.specify/integrations/dsh.manifest.json` 中 `.dsh/skills/speckit-specify/SKILL.md` 的值（plan 约束）
- [X] T012 [US2] 在 `.dsh/skills/speckit-intake/SKILL.md` 写需求新增的路由：执行 `speckit-specify` 追加用户故事与功能需求，不新建目录或分支，落点记新增需求编号（FR-009、FR-021）

**Checkpoint**: US2 可独立验收（quickstart 场景 3）

---

## Phase 5: User Story 3 - spec 不符合预期时改当前 spec (Priority: P2)

**Goal**: 规格本身错了就改规格，不动代码，也不新建目录

**Independent Test**: 行为符合 spec 而用户不认可时，spec 对应需求被修改，`Status` 为 `Draft`

- [X] T013 [US3] 在 `.dsh/skills/speckit-intake/SKILL.md` 写 spec 不符合预期的路由：执行 `speckit-specify` 修改既有需求与场景，落点记受影响章节与需求编号（FR-008、FR-021）
- [X] T014 [US3] 在同一 skill 写明两条 specify 路线的区别：修改既有需求走「spec 不符合预期」，追加需求走「需求新增」；判定与写法错配时先改判定（FR-007 至 FR-009）

**Checkpoint**: US3 可独立验收（quickstart 场景 2）

---

## Phase 6: User Story 5 - 误判与取消可以纠正 (Priority: P2)

**Goal**: 判定错了或用户不处理了，都能纠正且留痕

**Independent Test**: 改判后编号不变、备注有原判定；撤回后状态为已撤回；关联任务被跳过并报告

- [X] T015 [US5] 在 `.dsh/skills/speckit-intake/SKILL.md` 写改判步骤：编号不变，重写判定与去向，原判定、日期与理由追加到备注，状态回「待处理」后重新分流（FR-023）
- [X] T016 [US5] 在同一 skill 写撤回步骤：状态置「已撤回」，备注写日期与理由，不删行（FR-013）
- [X] T017 [US5] 在同一 skill 写已改 spec 的处置：由用户选择保留或再次经 `speckit-specify` 回退，选择与结果写入备注（FR-025）

**Checkpoint**: US5 可独立验收（quickstart 场景 5）

---

## Phase 7: User Story 4 - 收尾前不留悬空 issue (Priority: P3)

**Goal**: 收尾前不留下无人处理的 issue

**Independent Test**: 留一条待处理 issue 执行收尾，流程停止并列出编号；豁免后继续

- [X] T018 [US4] 在 `.dsh/skills/speckit-intake/SKILL.md` 写豁免入口与收尾核对：记录豁免理由与日期，输出待处理编号清单；收尾以最终状态判定（FR-014）

**Checkpoint**: US4 可独立验收（quickstart 场景 4）

---

## Phase 8: Polish

- [X] T019 在 `docs/development.md` 的 Spec Kit 流程表加 `/speckit-intake` 一行（命令与产出），并在维护小节写明 `speckit-intake` 由本仓库手写、`speckit-specify` 有本地补丁，需同步 manifest 哈希（宪章 III）
- [X] T020 [P] 在 `CHANGELOG.md` 的 `## Unreleased` 增加条目：新增 `speckit-intake`、`speckit-specify` 就地更新、issue 记录与分流规则
- [X] T021 按 `specs/028-midflow-intake/quickstart.md` 的六个场景手工验收，把结果写进本文件的验收记录
- [X] T022 运行 `pnpm format && pnpm check`，通过后提交

---

## Dependencies & Execution Order

- Phase 1 → Phase 2 → 各用户故事阶段 → Phase 8
- T011 依赖 T010
- T012 依赖 T007 与 T010
- T014 依赖 T013
- T019 依赖 T001 至 T018
- 所有 skill 任务改同一两个文件，按阶段顺序执行，不并行

## Parallel Opportunities

- T003、T004、T005 改同一文件 `AGENTS.md`，顺序执行
- T020 与 T019 改不同文件，可并行
- 其余任务改同一 skill 文件，顺序执行

## Implementation Strategy

1. 完成 Phase 1 与 Phase 2，触发与门禁先就位。
2. 依次完成 US1、US2，P1 两段做完即为可用 MVP：缺陷能归档并分流，新需求能就地并入规格。
3. US3、US5、US4 补齐判定纠错与收尾约束。
4. Phase 8 收尾：文档、CHANGELOG、手工验收、质量门禁。

## 验收记录

2026-12-16 按 `quickstart.md` 逐条核对文件内容：

| 场景 | 结果 | 依据 |
| --- | --- | --- |
| 1 缺陷走 converge | 规则就位 | `speckit-intake` 步骤 3 至 5 |
| 2 spec 不符合预期 | 规则就位 | `speckit-intake` 步骤 5 |
| 3 新需求 | 规则就位 | `speckit-intake` 步骤 5 与 `speckit-specify` 的就地更新分支 |
| 4 收尾门禁 | 规则就位 | `AGENTS.md` 第 7 步与 `speckit-intake` 的豁免节 |
| 5 改判与撤回 | 规则就位 | `speckit-intake` 步骤 7 至 9 |
| 6 质量门禁 | 通过 | `pnpm format && pnpm check`，11 个测试文件、142 个用例 |

运行时行为在首次中途报告时验证。
