# Feature Specification: 流程途中的报告接收与分流

**Feature Branch**: `feat/028-midflow-intake`

**Created**: 2026-12-16

**Status**: Approved

**Input**: User description: "在 spec 流程途中，用户提出的缺陷与功能需求需要先记录再分流：新功能重走 speckit-specify；执行缺陷走 speckit-converge；规格与需求不符走 speckit-specify。此前没有记录环节。缺陷与新需求都要记为 issue，缺陷按「实现不符合 spec」与「spec 不符合预期」分流。"

## Open Decisions

<!--
Status values:
- Draft: the current full document is not approved or waived.
- Approved: the user approved the current full document.
- Waived: the user waived the review and accepted the recorded risks.
Record each undecided question with a stable id and its dependencies.
-->

- 无待确认决策

## Clarifications

### Session 2026-12-16

- [D-001] Q: 记录写在哪里、由谁维护？ -> A: 当前 feature 的 `specs/<NNN>-<name>/issues.md`，由本地 skill `speckit-intake` 追加维护。上游 `bug` 扩展不引入。
- [D-002] Q: 中途提出的新需求，新的 spec 何时启动？ -> A: 立即启动并暂停当前 feature。恢复时重新过门禁。（已由 D-004 取代）
- [D-003] Q: 待处理 issue 是否作为门禁？ -> A: `speckit-tasks` 生成任务前与收尾前各检查一次。
- [D-004] Q: 中途提出的新功能与「spec 与需求不符的缺陷」是否都更新当前 spec？ -> A: 两者都通过 `speckit-specify` 就地更新当前 spec，不新建目录与分支；更新后审查状态回到 `Draft`，重新经过 clarify、plan 与 tasks。
- [D-005] Q: 缺陷与新需求如何归档，缺陷如何分流？ -> A: 两者各记为一个 issue；缺陷只在「实现不符合 spec」与「spec 不符合预期」两种判定间分流。
- [D-006] Q: 误判与取消 issue 时如何处理，已产生的任务与规格改动怎么办？ -> A: 原地改判，编号不变，原判定与理由写进备注；已追加的任务由 `speckit-implement` 按最终状态跳过；已改的 spec 由用户选择保留或再次经 `speckit-specify` 回退。

## Review Record

- 2026-12-16 | Decision: Approved | Scope: current full document | Open items: none | Risks: 记录依赖 `AGENTS.md` 触发；就地更新会使 plan 与 tasks 重新生成；判定依赖 spec 文字，含糊时退化为提问；`speckit-specify` 的覆盖行为需本地补丁修正
- 2026-12-16 | Decision: Approved | Scope: current full document（含 D-006 与 FR-023 至 FR-025） | Open items: none | Risks: 撤回后 `tasks.md` 的关联任务保留，靠 implement 跳过并报告；如要彻底移除需另立机制

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 缺陷记为 issue 后二分分流 (Priority: P1)

当前 feature 处于任一阶段时用户报告一处缺陷。会话先把它记为 issue，再判定为「实现不符合 spec」或「spec 不符合预期」，转给对应命令。

**Why this priority**: 两种缺陷的修法相反。前者补实现，后者改规格。判定写进 issue 后，修法有据可查。

**Independent Test**: 在一个 feature 的 `implement` 阶段报告一处缺陷，检查 `issues.md` 新增一条 issue，判定只有一个取值，随后执行的命令与判定一致。

**Acceptance Scenarios**:

1. **Given** 一个 feature 处于 `implement` 阶段，**When** 用户报告一处缺陷，**Then** `issues.md` 新增一条 issue，且此刻代码与 spec 尚未改动。
2. **Given** 一条已记录的 issue，**When** 用户打开 `issues.md`，**Then** 能读到现象、期望、判定、去向与状态。
3. **Given** 判定为实现不符合 spec，**When** 流程继续，**Then** 执行 `speckit-converge`，追加的任务描述引用该 issue 编号。
4. **Given** 判定为 spec 不符合预期，**When** 流程继续，**Then** 执行 `speckit-specify` 修改当前 spec 中的相关需求。
5. **Given** 两种判定都无法确定，**When** 记录 issue，**Then** 判定记为待确认并向用户提问。

---

### User Story 2 - 新需求记为 issue 后就地更新当前 spec (Priority: P1)

用户在当前 feature 途中提出新的功能。会话把它记为 issue，判定为需求新增，随后 `speckit-specify` 在当前 spec 上追加用户故事与功能需求，不新建目录或分支。规格更新后审查状态回到 `Draft`，重新经过 clarify、plan 与 tasks。

**Why this priority**: 另开 spec 会同时维护两份活动规格，当前 feature 的既定决策与已完成工作被搁置。

**Independent Test**: 报告一个新功能，检查当前目录的 `spec.md` 增加对应场景与需求，`specs/` 下没有新增目录，且状态回到 `Draft`。

**Acceptance Scenarios**:

1. **Given** 当前 spec 已通过审查，**When** 用户提出新功能，**Then** 当前 spec 增加对应场景与需求，不新增 spec 目录与分支。
2. **Given** spec 已更新，**When** 继续流程，**Then** 重新经过 clarify、plan 与 tasks。
3. **Given** issue 已写出，**When** 用户查看 `issues.md`，**Then** issue 写明去向为当前 spec 与该需求在 spec 中的落点。
4. **Given** 重新生成 plan 与 tasks，**When** 旧产物被替换，**Then** 仍然有效的技术决定与已完成的任务记录保留。

---

### User Story 3 - spec 不符合预期时改当前 spec (Priority: P2)

实测行为符合当前 spec，但用户认为 spec 本身不符合需求。issue 判定为 spec 不符合预期，`speckit-specify` 就地修改当前 spec，之后重新经过 clarify、plan 与 tasks。

**Why this priority**: 规格是后续产物的源头。改代码不改 spec，会留下与需求不一致的规格。

**Independent Test**: 报告一处“实现正确、需求理解错误”的场景，检查 spec 被修改、审查状态回到 `Draft`，issue 去向指向当前 spec。

**Acceptance Scenarios**:

1. **Given** 行为与 spec 一致而用户不认可，**When** 判定为 spec 不符合预期，**Then** 执行 `speckit-specify` 修改当前 spec 的对应需求。
2. **Given** spec 已更新，**When** 继续流程，**Then** 重新经过 clarify、plan 与 tasks。
3. **Given** issue 已分流，**When** 用户查看 `issues.md`，**Then** 状态从待处理变为已分流。

---

### User Story 4 - 收尾前不留悬空 issue (Priority: P3)

feature 收尾前核对 `issues.md`。存在待处理 issue 时，先处理或取得用户豁免。

**Why this priority**: 记录只有被读才有价值。没有收尾检查，issue 会沉淀成无人处理的清单。

**Independent Test**: 留下一条待处理 issue 后执行收尾，检查流程停下并指出该 issue；记录用户豁免后收尾继续。

**Acceptance Scenarios**:

1. **Given** `issues.md` 存在待处理 issue，**When** 执行收尾，**Then** 流程停止并列出待处理编号。
2. **Given** 用户豁免某条 issue，**When** 再次收尾，**Then** issue 写明豁免，收尾继续。

---

### User Story 5 - 误判与取消可以纠正 (Priority: P2)

已记录的 issue 被判定错了，或者用户不想再处理。issue 原地改判或标为已撤回，编号与轨迹保留；已追加的任务与已改的 spec 按最终状态处置。

**Why this priority**: 判定由人和 Agent 共同作出，会出错。没有纠正路径时，错误判定会把代码和规格带偏。

**Independent Test**: 把一条已分流的 issue 改判为「需求新增」，检查编号不变、备注留有原判定、状态回到待处理，且对应的旧任务在 `implement` 时被跳过并列出。

**Acceptance Scenarios**:

1. **Given** 一条已分流的 issue，**When** 用户指出判定错误，**Then** 判定与去向按新结论重写，备注记录原判定、日期与理由，编号不变。
2. **Given** 一条已撤回的 issue，**When** `speckit-implement` 运行到关联任务，**Then** 该任务被跳过并在报告中列出编号，`tasks.md` 未被改写。
3. **Given** 已就地修改的 spec 对应一条被撤回的 issue，**When** 用户选择回退，**Then** 再次执行 `speckit-specify` 恢复原需求，选择与结果写入备注。

---

### Edge Cases

- 报告与当前 feature 无关时，issue 记入发起报告时活动的 feature，判定为范围外。
- 一条报告同时含缺陷与需求时，拆成两条 issue 分别判定。
- 用户撤回 issue 时，保留 issue 并标注撤回。
- 同一缺陷重复上报时，合并到既有 issue 并更新日期。
- 没有活跃 feature 时收到报告，按常规从 `speckit-specify` 开始。
- 报告在 `speckit-specify` 或 `speckit-clarify` 阶段到达时尚未执行任何任务，缺陷判定只取 spec 不符合预期。
- 同一 feature 既有 spec 不符合预期又有需求新增时，两类 issue 分别落进 spec 的修改部分与追加部分。
- 已分流后改判时，原判定与新判定都留在备注里，编号不变。
- 同一条 issue 多次改判时以最后一次为准，备注保留全部轨迹。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 流程途中收到用户的缺陷、新需求或需求更正时，系统 MUST 先记为 issue，再执行任何代码或 spec 修改。
- **FR-002**: 系统 MUST 把 issue 追加到当前 feature 的 `issues.md`，按出现顺序排列，编号形如 `I-001` 并只增不减。
- **FR-003**: 每个 issue MUST 含编号、日期、来源阶段、现象、期望、判定、去向、落点、状态、备注与关联产物。
- **FR-004**: 判定 MUST 从「实现不符合 spec」「spec 不符合预期」「需求新增」「范围外」中取值；无法判定时记为待确认并向用户提问。
- **FR-005**: 缺陷的判定 MUST 只在「实现不符合 spec」与「spec 不符合预期」中取值：行为与 spec 文字不一致记为「实现不符合 spec」；行为与 spec 一致而用户认为 spec 本身不符合预期记为「spec 不符合预期」。
- **FR-006**: spec 未提及的能力 MUST 记为「需求新增」；与当前 feature 无关的报告 MUST 记为「范围外」。
- **FR-007**: 判定为实现不符合 spec 时系统 MUST 执行 `speckit-converge`，追加的任务描述 MUST 引用 issue 编号。
- **FR-008**: 判定为 spec 不符合预期时系统 MUST 执行 `speckit-specify` 就地修改当前 spec 中相关的需求与场景，之后 MUST 依次经过 clarify、plan、tasks。
- **FR-009**: 判定为需求新增时系统 MUST 执行 `speckit-specify` 在当前 spec 上追加用户故事与功能需求，MUST NOT 新建 spec 目录或分支，之后同样依次经过 clarify、plan、tasks。
- **FR-010**: 判定为范围外时系统 MUST 记录归属与处理意向，排期由用户当次决定。
- **FR-011**: 记录的写入 MUST 发生在路由之前，使路由失败或用户暂缓时报告仍然留档。
- **FR-012**: 同一现象重复上报时系统 MUST 合并到既有 issue 并更新日期，保留原编号。
- **FR-013**: 用户撤回 issue 时系统 MUST 保留该 issue 并把状态置为「已撤回」，在备注中写明撤回日期与理由。
- **FR-014**: 收尾前系统 MUST 核对当前 feature 的 `issues.md`；存在待处理 issue 时 MUST 先处理或记录用户豁免。
- **FR-015**: 触发条件 MUST 写在 `AGENTS.md`，使流程的每个阶段都能识别中途报告。
- **FR-016**: `issues.md` MUST 只引用仓库内相对路径与公网 URL。
- **FR-017**: `issues.md` 的写入与状态更新 MUST 只由 `speckit-intake` 完成；其他命令 MUST 只读取。
- **FR-018**: `speckit-tasks` 生成任务前系统 MUST 核对当前 feature 的待处理 issue，把影响本 feature 的 issue 落进任务或记录用户豁免。
- **FR-019**: 就地更新 MUST 保留这次报告未涉及的章节与决定，把文档状态置为 `Draft`，并保留既有审查记录。
- **FR-020**: 重新生成 plan 与 tasks 前系统 MUST 保留仍然有效的技术决定与已完成任务的记录。
- **FR-021**: issue MUST 记录该需求在 spec 中的落点，即受影响的章节或新增的需求编号。
- **FR-022**: 缺陷与新需求 MUST 各记为一个 issue；一条报告同时含两类时 MUST 拆成两条。
- **FR-023**: 改判时系统 MUST 保留原编号，按新结论重写判定与去向，把原判定、改判日期与理由写入备注，并把状态置回「待处理」后重新分流。
- **FR-024**: `speckit-implement` 执行任务前 MUST 读取关联 issue 的最终状态，跳过已撤回或改判为无需实现的任务，并在报告中列出被跳过的任务编号；`tasks.md` MUST NOT 因此改写。
- **FR-025**: 已就地修改的 spec 在改判或撤回后 MUST 由用户选择保留或再次经 `speckit-specify` 回退，选择与结果 MUST 写入备注。

### Key Entities *(include if feature involves data)*

- **issue**: 编号、日期、来源阶段、现象、期望、判定、去向、落点、状态、备注、关联产物。
- **判定**: 实现不符合 spec、spec 不符合预期、需求新增、范围外、待确认。
- **去向**: `speckit-converge`、更新当前 spec（改既有需求或追加需求）、延后。
- **状态**: 待处理、已分流、已解决、已豁免、已撤回。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 任意阶段收到的报告在当次会话内落到 `issues.md`。
- **SC-002**: 每个 issue 的判定与实际执行的命令一致。
- **SC-003**: 从 issue 编号能找到对应的追加任务或 spec 段落。
- **SC-004**: 收尾时不存在既无处理又无豁免的待处理 issue。
- **SC-005**: 每个 issue 都能回答发生了什么、期望什么、判定与去向，另一名读者无需追问。
- **SC-006**: 改判与撤回的轨迹都能在备注中读到，原判定不丢。

## Assumptions

- 上游 Spec Kit 没有接收流程途中报告的步骤。
- 上游 `bug` 扩展不引入；缺陷诊断在会话内完成，`converge` 补齐实现，`specify` 更新需求。
- 报告一律作用于当前活动的 feature，本流程不创建新的 feature 目录。
- `issues.md` 随 `specs/` 留在仓库，不进 npm 包。
