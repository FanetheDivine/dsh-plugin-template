# Feature Specification: 阶段提交规则与中途变更的产物协同

**Feature Branch**: `feat/031-phase-commit-rules`

**Created**: 2026-12-17

**Status**: Approved

**变更类别**: 模板变更

**Input**: User description: "使「tasks.md 的每个阶段 MUST 对应一个 commit」与 speckit-intake 中途变更 spec/plan/tasks 的流程自洽：冻结已提交阶段并向后追加新阶段；规划文档独立 commit；明确废弃或回退 task 的分级处置规则及原始任务失效的识别方式。"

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

### Session 2026-12-17

- [D-001] Q: 规划文档独立 commit 的触发时机与粒度应如何规定？ -> A: 按关键门禁节点提交：spec 审查通过后提交一次；plan 与 tasks 就绪后提交一次；中途 `speckit-intake` 更新文档后在恢复实施前提交一次。
- [D-002] Q: 实施阶段完成时，`tasks.md` 中对应任务的 `[X]` 勾选更新归属哪个 commit？ -> A: 随对应实施阶段的 commit 一并提交。
- [D-003] Q: 中途改 spec 后重跑 `speckit-tasks` 时，尚未执行且尚未 commit 的旧阶段如何处理？ -> A: 仅冻结已 commit 的阶段；尚未执行且未 commit 的旧阶段可就地更新或替换为新的待执行阶段，任务 ID 严格只增不减。
- [D-004] Q: 极少数整阶段彻底作废且无后续依赖、允许执行 `git revert` 时，如何记录与同步产物？ -> A: 执行 `git revert` 生成一条独立回退 commit，在 `issues.md` 记录原 commit 与回退 commit，`tasks.md` 原已完成阶段保留历史记录。
- [I-001] 来源 issue `I-001`（需求新增）：新增 US5 与 FR-015 至 FR-017；重写 `.dsh/skills/speckit-intake/SKILL.md` 为英文并统一英文分类与状态值（`Open`、`Routed`、`Resolved`、`Waived`、`Withdrawn`），并将 `AGENTS.md` 的「流程途中收到报告」合并入「开发流程」节且精简语言与结构，同步修正 `docs/development.md` 锚点。
- [I-002] 来源 issue `I-002`（需求新增）：新增 FR-018 至 FR-021；精简 `AGENTS.md` 主流程表至仅保留触发条件，将 `issues.md` 的 `Open` 门禁下沉到 `speckit-tasks` 与 `speckit-worktree-finish`，明确 `speckit-analyze` 必做触发阈值（涉及广泛/改动较多、用户提出 issue 达到 2 次或 issue 总数大于 10），并将阶段内 `[P]` 任务改为 MUST 使用子代理并行完成。
- [I-003] 来源 issue `I-003`（spec 不符合预期）：修订 FR-016、FR-017、FR-020、FR-021；将 `speckit-intake` 并入 `AGENTS.md` 主流程表末的无编号行，删除 `## 中途报告` 与 `## 任务废弃与回退`（回退决策规则补全进 `speckit-intake`，跳过与工作区撤销留在 `speckit-implement`），`## 提交与实施` 精简为 `## 提交规则`，同步 `speckit-analyze` 阈值为用户提出 issue 达到 3 次、`[P]` 子代理并行恢复为允许并归属 `speckit-implement` 单一维护。
- [I-004] 来源 issue `I-004`（需求新增）：新增 FR-022 至 FR-024；显式将 `speckit-worktree-create` 置为 `AGENTS.md` 主流程步骤 1（步骤 1–8），删除 `.specify/extensions.yml` 与 `extension.yml` 的 `hooks` 声明，清理 worktree 命令/skill 的 hook 文案并同步 `docs/development.md`。

## Review Record

- 2026-12-17 | Decision: Approved | Scope: current full document | Open items: none | Risks: 受管核心 skill 新增本地补丁后，上游 Spec Kit 刷新时需对照 `docs/development.md` 登记表手动复核并重应用
- 2026-12-17 | Decision: Waived | Scope: current full document（含 I-001、US5 与 FR-015 至 FR-017，沿用用户本次直接重写指令，待最终交付一并验收） | Open items: none | Risks: `issues.md` 状态与列名改为英文后，下游若沿用旧中文表头需兼容识别
- 2026-12-17 | Decision: Waived | Scope: current full document（含 I-002 与 FR-018 至 FR-021，用户已确认推荐下沉方案并明确追加要求，待最终交付一并验收） | Open items: none | Risks: `speckit-tasks` 本地补丁增加 `issues.md` 检查，需在 `docs/development.md` 与 `dsh.manifest.json` 保持同步
- 2026-12-17 | Decision: Waived | Scope: current full document（含 I-003 与 FR-016/FR-017/FR-020/FR-021 修订，用户确认「都按推荐」） | Open items: none | Risks: 无新增风险；规则单一归属度进一步提高
- 2026-12-17 | Decision: Waived | Scope: current full document（含 I-004 与 FR-022 至 FR-024，用户明确选择方案 A 移除 hooks） | Open items: none | Risks: 9 个核心 skill 仍保留上游的「无 extensions.yml 时静默跳过」检查语句，不改动以避免上游同步负担

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 规划文档与实施阶段分离提交 (Priority: P1)

开发者在 feature 分支中编写与修订规格、计划、任务与 issue 记录，并在各实施阶段交付变更。规划文档按关键门禁节点形成独立 commit；实施阶段中每个阶段与本阶段 `tasks.md` 的 `[X]` 勾选共同形成一个独立 commit。

**Why this priority**: 分离两类提交后，规则边界清晰；规格审查快照可独立回溯，代码回退不会连带抹除 `spec.md`、`plan.md` 与 `issues.md` 的决策轨迹。

**Independent Test**: 走完一次含 spec、plan、tasks 与两阶段实施的流程，检查 git log：spec 审查通过与 plan/tasks 就绪各自对应独立规划 commit，两个实施阶段各对应一个包含代码与对应 `[X]` 勾选的 commit。

**Acceptance Scenarios**:

1. **Given** 一个 feature 的完整规格通过审查（`Approved` 或 `Waived`），**When** 进入计划阶段前，**Then** `spec.md` 与 `checklists/requirements.md` 形成独立规划 commit。
2. **Given** `plan.md` 通过审查且 `tasks.md` 生成完成，**When** 进入实施阶段前，**Then** `plan.md`、设计产物与 `tasks.md` 形成独立规划 commit。
3. **Given** 流程途中通过 `speckit-intake` 修订了文档，**When** 恢复 `speckit-implement` 前，**Then** 修订后的 `issues.md`、`spec.md`、`plan.md`、`tasks.md` 形成独立规划 commit。
4. **Given** `speckit-implement` 完成一个实施阶段，**When** 提交本阶段改动，**Then** 实施产出与该阶段 `tasks.md` 的 `[X]` 勾选形成且仅形成一个 commit。

---

### User Story 2 - 中途变更时冻结已提交阶段并增量演进 (Priority: P1)

前若干个阶段已经实施并提交 commit。用户中途报告「spec 不符合预期」或「需求新增」，流程依次更新 `spec.md`、`plan.md` 并重跑 `speckit-tasks`。已提交的旧阶段保持原样；尚未执行的旧阶段可就地更新或替换；新增、修改以及移除既有实现的工作落入待执行的新阶段，任务 ID 严格递增。

**Why this priority**: 重写已提交阶段会破坏 git 历史与 `tasks.md` 的一一映射；仅冻结已提交阶段既保全历史映射，又避免未开工的失效任务堆积。

**Independent Test**: 在 Phase 1 与 Phase 2 已提交、Phase 3 未执行的分支上中途修改 `spec.md` 并重跑 `speckit-plan`、`speckit-tasks`，检查 Phase 1 与 Phase 2 原样保留，Phase 3 按新需求更新或替换，新增变更落入后续阶段且任务 ID 延续递增。

**Acceptance Scenarios**:

1. **Given** Phase 1 与 Phase 2 已完成并提交，**When** 因 `speckit-intake` 更新 `spec.md` 并重跑 `speckit-plan`，**Then** `plan.md` 就地增量更新受影响部分，保留仍有效的技术决策与既有 `Review Record`，状态置回 `Draft`。
2. **Given** `plan.md` 重新通过审查，**When** 重跑 `speckit-tasks`，**Then** 已提交的 Phase 1 与 Phase 2 编号、内容与 `[X]` 勾选原样保留。
3. **Given** 存在尚未执行且尚未 commit 的旧阶段，**When** 重跑 `speckit-tasks`，**Then** 未执行旧阶段按最新规格更新或替换，所有新任务使用大于历史最大值的任务 ID，且标注关联 issue。
4. **Given** 新阶段包含移除或回改既有代码的工作，**When** `speckit-implement` 执行该阶段，**Then** 完成后形成一个新的正向实施 commit。

---

### User Story 3 - 废弃或回退任务的分级处置 (Priority: P1)

流程途中某个任务被证明应当废弃或回退。系统按该任务所处的提交状态采取唯一对应处置：未执行任务跳过，未提交改动在工作区撤销，已提交的局部任务走正向新阶段修改，仅整阶段彻底作废且无后续依赖时允许 `git revert`。

**Why this priority**: 明确四种状态的唯一处置，避免误用 `git revert` 破坏同阶段有效改动，也避免只回退代码导致规格漂移。

**Independent Test**: 分别核验四种状态（未执行、已改未提交、已提交局部废弃、已提交整阶段废弃），确认文档与 skill 给出的步骤互相一致且无歧义。

**Acceptance Scenarios**:

1. **Given** 一个尚未执行的任务因关联 issue 撤回、改判或落点失效，**When** `speckit-implement` 运行到该任务，**Then** 跳过该任务并在报告中列出编号，`tasks.md` 原文不改写。
2. **Given** 当前实施阶段尚未提交且其中某个任务作废，**When** 在工作区撤销该任务改动并完成本阶段其余任务，**Then** 本阶段结束仍只产生一个实施 commit。
3. **Given** 已提交的阶段中某个任务被证明应当废弃，**When** 通过 `speckit-intake` 修订需求或收敛实现，**Then** 通过新追加阶段的正向 commit 移除或回改对应代码，不回退原阶段 commit。
4. **Given** 某个已提交阶段整体作废且无后续阶段依赖，**When** 用户确认回退，**Then** 执行 `git revert --no-commit <sha>` 保留 `tasks.md` 原已完成阶段勾选以及 `issues.md`、`spec.md` 记录后提交独立回退 commit，并在 `issues.md` 记录原 commit 与回退 commit。

---

### User Story 4 - 识别中途变更导致的原始任务失效 (Priority: P2)

中途报告使原 `tasks.md` 中尚未执行的原始任务失效（例如在重跑 `speckit-tasks` 前已记录撤回或需求取消）。流程确保 `issues.md` 的落点记录受影响的原始任务编号，`speckit-implement` 启动前同时识别并跳过这类失效原始任务。

**Why this priority**: 补齐 `speckit-implement` 过滤范围，避免因仅检查追加任务而误执行失效的原始任务。

**Independent Test**: 在 `issues.md` 落点中写入某个未执行原始任务编号并标注相应状态，检查 `speckit-implement` 的过滤规则覆盖该原始任务并在报告中列出编号。

**Acceptance Scenarios**:

1. **Given** 一条 issue 导致原 `tasks.md` 中某未执行原始任务失效，**When** 通过 `speckit-intake` 记录该 issue，**Then** 落点列包含受影响的原始任务编号。
2. **Given** `speckit-implement` 启动前读取 `issues.md` 与 `tasks.md`，**When** 发现未执行原始任务对应的 issue 已撤回或改判为无需实现，**Then** 跳过该任务并在完成报告中列出编号。

---

### User Story 5 - 统一 speckit-intake 英文规范与精简开发流程结构 (Priority: P2)

维护者与 Agent 查阅 `.dsh/skills/speckit-intake/SKILL.md` 与 `AGENTS.md` 的开发流程说明。`speckit-intake` 使用与其他 `speckit-*` skill 一致的英文与英文状态值；`AGENTS.md` 将中途报告整合进「开发流程」节，结构清晰且语言简明。

**Why this priority**: 所有 Spec Kit skill 使用统一的英文术语与状态枚举，可消除中英文混用带来的理解成本；中途报告本属开发流程，合并后结构更紧凑。

**Independent Test**: 审读重写后的 `speckit-intake/SKILL.md` 与 `AGENTS.md`，确认全部 skill 正文与状态枚举均为英文，`AGENTS.md` 不再独立保留 `# 流程途中收到报告` 一级标题，且仓库内无失效锚点链接。

**Acceptance Scenarios**:

1. **Given** 重写后的 `.dsh/skills/speckit-intake/SKILL.md`，**When** 查阅其结构、列名、判定取值与状态枚举，**Then** 全部为简明英文，与其他 `speckit-*` skill 风格一致。
2. **Given** 重写后的 `AGENTS.md`，**When** 阅读 `# 开发流程` 节，**Then** 流程入口、步骤表、中途报告处理、提交规则与废弃回退处置组织在同一章节下，逻辑层次清晰。
3. **Given** 仓库文档中的交叉引用，**When** 检查 `docs/development.md`，**Then** 指向 `AGENTS.md` 的锚点链接全部有效。

---

### Edge Cases

- **历史不可改写**：已提交的规划 commit 与实施阶段 commit 禁止使用 `git reset --hard` 或交互式 rebase 抹除。
- **整阶段 revert 保留历史记录**：实施阶段 commit 包含该阶段 `tasks.md` 的 `[X]` 勾选，执行整阶段 `git revert` 时 MUST 使用 `--no-commit` 还原 `tasks.md` 原已完成阶段的 `[X]` 状态与任何规划/issue 文档变更后再提交。
- **无代码变更的纯文档/撤回改动**：用户中途取消尚未实现的功能且无需改动代码时，仅产生规划文档 commit，不产生空的实施阶段 commit。
- **连续多次中途变更**：同一 feature 多次触发 `speckit-converge` 与 `speckit-specify → tasks` 时，已提交阶段始终冻结，阶段号接在最后一个已冻结阶段之后，任务 ID 始终单调递增且永不复用。
- **与 `speckit-worktree-finish` 收尾 commit 的关系**：收尾阶段的基线合并、CHANGELOG 补充与收尾提交属于交付收尾步骤，独立于实施阶段。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 开发流程 MUST 明确「`tasks.md` 的每个阶段 MUST 对应一个 commit」约束的是实施阶段。
- **FR-002**: 规划与跟踪文档（`spec.md`、`plan.md`、`tasks.md`、`issues.md` 及设计产物）的变更 MUST 按关键门禁节点形成独立 commit：
  1. 完整规格审查通过（`Approved` 或 `Waived`）后提交一次。
  2. 完整计划审查通过且 `tasks.md` 就绪后提交一次。
  3. 中途经 `speckit-intake` 更新任意规划或 issue 文档后、恢复实施前提交一次。
- **FR-003**: 每个实施阶段完成时，`tasks.md` 中该阶段任务的 `[X]` 勾选更新 MUST 随对应实施阶段的 commit 一并提交。
- **FR-004**: `tasks.md` 中已完成并提交 commit 的阶段 MUST 视为冻结历史；重跑 `speckit-tasks` 或 `speckit-converge` 时 MUST 保留这些阶段的编号、任务 ID、内容与 `[X]` 勾选原样，禁止向已提交阶段插入新任务。
- **FR-005**: 中途经 `speckit-intake` 触发 `speckit-specify` → `clarify` → `plan` 后重跑 `speckit-tasks` 时，系统 MUST 保留全部已提交阶段，将新增、修改及移除既有实现的工作组织为后续待执行阶段，任务 ID 延续历史最大值递增且永不复用，受 issue 影响的阶段或任务 MUST 引用关联 issue 编号。
- **FR-006**: 中途重跑 `speckit-tasks` 时，尚未执行且尚未 commit 的旧阶段 MAY 就地更新或替换为新的待执行阶段；新阶段编号紧接在最后一个已冻结阶段之后，任务 ID 严格大于 `tasks.md` 中出现过的最大编号。
- **FR-007**: `speckit-plan` 在 `plan.md` 已存在时 MUST 就地增量更新受影响部分，保留仍然有效的技术决策与既有 `Review Record`，并将状态置回 `Draft` 等待完整计划复审。
- **FR-008**: 已提交阶段中的单个或部分任务被证明应当废弃或回退时，系统 MUST 走 `speckit-intake` 修订需求/计划或走 `speckit-converge`，并通过新阶段的正向 commit 完成移除或回改，禁止对原阶段 commit 执行 `git revert`。
- **FR-009**: 仅当某个已提交阶段整体作废且无后续阶段依赖时，系统 MAY 执行整阶段回退：使用 `git revert --no-commit <sha>`，恢复 `tasks.md` 原已完成阶段的历史记录及任何 `issues.md`/`spec.md` 记录后提交独立回退 commit，并在 `issues.md` 的备注与关联产物中记录原 commit 与回退 commit。
- **FR-010**: 流程禁止通过 `git reset` 或交互式 rebase 抹除已提交的规划或实施 commit。
- **FR-011**: 当前未提交的实施阶段内出现废弃任务时，系统 MUST 直接在工作区撤销该任务改动，确保本阶段完成时仅产生一个实施 commit。
- **FR-012**: `speckit-intake` 记录导致既有未执行任务失效的 issue 时，落点 MUST 包含受影响的原始任务编号；`speckit-implement` 执行前 MUST 同时过滤因 issue 撤回或改判而失效的追加任务与原始任务，跳过并在报告中列出编号。
- **FR-013**: 规则落地 MUST 遵守[宪章](../../.specify/memory/constitution.md)原则 III 的单一归属：`AGENTS.md` 写全局提交规则与流程门禁，`docs/development.md` 写命令与维护说明，具体执行步骤归属对应 `speckit-*` skill，文档间仅放链接。
- **FR-014**: 修改受管的核心 `.dsh/skills/speckit-*/SKILL.md` 后，MUST 同步更新 `.specify/integrations/dsh.manifest.json` 中对应条目的 SHA-256，并在 `docs/development.md` 登记本地补丁以便上游同步时保留。
- **FR-015**: `.dsh/skills/speckit-intake/SKILL.md` MUST 使用简明英文重写，与其他 `speckit-*` skill 保持一致，包括 `issues.md` 表格列名、Classification 取值与 Status 取值（`Open`、`Routed`、`Resolved`、`Waived`、`Withdrawn`）。
- **FR-016**: `AGENTS.md` 的 `# 开发流程` MUST 仅保留 `## 主流程` 表（末行以无编号行收口 `speckit-intake`）、`## 关于 speckit-analyze 的说明` 与精简后的 `## 提交规则`；任务废弃与回退规则归属 `speckit-intake` 与 `speckit-implement`，阶段内 `[P]` 并行规则归属 `speckit-implement`。
- **FR-017**: `docs/development.md` 中指向 `AGENTS.md` 中途报告触发条件的链接 MUST 指向有效锚点 `#主流程`。
- **FR-018**: `AGENTS.md` 的主流程表 MUST 仅保留步骤、skill 与触发条件，删除已在对应 skill 内定义的单步执行细则复述。
- **FR-019**: `issues.md` 中的 `Open` issue 门禁 MUST 直接写入 `.dsh/skills/speckit-tasks/SKILL.md` 的 `Review gate` 与 `speckit-worktree-finish`（含扩展源码 `.specify/extensions/worktree/commands/speckit.worktree.finish.md` 与渲染文件 `.dsh/skills/speckit-worktree-finish/SKILL.md`）的 Deliver 模式 `Preconditions`。
- **FR-020**: `AGENTS.md` MUST 明确 `speckit-analyze` 为可选流程，在以下任一情形满足时应当执行：用户要求执行、变更涉及范围广或改动较多、用户提出 issue 达到 3 次、`issues.md` 中 issue 总数大于 10。
- **FR-021**: `.dsh/skills/speckit-implement/SKILL.md` MUST 明确阶段内标记 `[P]` 的任务允许使用子代理并行完成，并作为该规则的单一归属。
- **FR-022**: `AGENTS.md` 主流程表 MUST 将 `speckit-worktree-create` 作为步骤 1 显式编排（原步骤顺延为 2–8），首句指向按主流程从 `speckit-worktree-create` 起推进。
- **FR-023**: 仓库 MUST 删除 `.specify/extensions.yml`，移除 `.specify/extensions/worktree/extension.yml` 中的 `hooks` 配置，并清理 `speckit-worktree-create` 与 `speckit-worktree-finish`（源码与渲染 skill）中关于 `before_specify` / `after_implement` hook 的文案引用。
- **FR-024**: `docs/development.md` 的 Spec Kit 流程表与文件地图 MUST 同步反映显式步骤 1–8 及已移除 `extensions.yml` 的状态。

### Key Entities

- **规划文档 commit**: 按门禁节点提交的独立 commit，包含 `specs/<NNN>-<name>/` 下的规格、计划、任务、issue 与设计产物。
- **实施阶段 commit**: 与 `tasks.md` 中一个实施阶段一一对应的提交，包含本阶段代码/文档产出及 `tasks.md` 对应阶段的 `[X]` 勾选。
- **冻结阶段**: 已完成实施并形成实施阶段 commit 的 `tasks.md` 阶段，后续只读。
- **待执行阶段**: 尚未完成实施且尚未提交 commit 的 `tasks.md` 阶段，重跑 `speckit-tasks` 时可就地更新或替换。
- **回退 commit**: 整阶段作废且无后续依赖时通过 `git revert --no-commit` 生成的独立回退提交，记录在 `issues.md` 中。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 在任何包含中途变更的 feature 分支中，每个已提交的实施阶段与对应实施 commit 保持 1:1 映射。
- **SC-002**: 每次规格定稿、计划与任务就绪及中途文档变更都拥有独立规划文档 commit。
- **SC-003**: `AGENTS.md`、`docs/development.md` 与受影响的 `speckit-*` skill 之间无互相矛盾的阶段重写、过滤或提交指令。
- **SC-004**: 面对四种状态的废弃/回退任务，开发者与 Agent 按规则能得出唯一处置动作。
- **SC-005**: 仓库质量门禁 `pnpm format && pnpm check` 全部通过，且 `.specify/integrations/dsh.manifest.json` 中的 SHA-256 与磁盘文件一致。

## Assumptions

- 本次变更为纯文档与 Spec Kit skill 流程改进，不改动插件运行时源码，不新增测试文件，质量门禁仍运行 `pnpm format && pnpm check`。
- `speckit-converge` 现有的「仅末尾追加 `## Phase N: Convergence`」约束已满足冻结历史要求，无需改动该 skill。
- 本次变更本身自实施起即遵循本规格定义的规划文档 commit 与实施阶段 commit 规则。
