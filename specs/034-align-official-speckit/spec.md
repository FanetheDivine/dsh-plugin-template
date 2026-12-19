# Feature Specification: 对齐官方 Spec Kit 主流程与轻量化 Issue 分流

**Feature Branch**: `refactor/034-align-official-speckit`

**Created**: 2026-12-19

**Status**: Approved

**变更类别**: 模板变更

**Input**: User description: "回归官方 Spec Kit 主流程（保留去 hook 与去 CLI 外壳改动）；clarify 必做，澄清完毕由用户检查；检查点仅限澄清完毕后与实施完成后；保留轻量级 speckit-intake 仅作记录 issues 并按 speckit-specify 与 speckit-converge 分流，其他 skill 完全不提及。"

## Open Decisions

None.

## Clarifications

### Session 2026-12-19

- [D-001] Q: 澄清完毕后的用户检查点是否仅在对话中确认放行，同时把 `spec-template.md` 与 `plan-template.md` 恢复为官方结构？ -> A: 仅在对话中确认放行，模板完全回归官方结构，移除 `Open Decisions`、`Review Record` 与计划中的 `Status: Draft` 区块。
- [D-002] Q: `speckit-specify` 是否完整沿用官方流程？ -> A: 是，100% 沿用官方 `specify` 原文（保留最多 3 个 `[NEEDS CLARIFICATION]` 交互问答）；`speckit-clarify` 保持主流程必做，但不修改 `specify` 原文强行跳过提问。
- [D-003] Q: `speckit-clarify` 的提问交互是否完整采用官方逐题单问与 5 题上限？ -> A: 是，严格沿用官方 `clarify` 原文（逐题单问、上限 5 题、完整疑问句与 Why it matters、覆盖率表），末尾提示等待用户检查规格后再进入 `/speckit-plan`，并在 `AGENTS.md` 补充提问前先查代码库的轻量习惯。
- [D-004] Q: 轻量化后的 `speckit-intake` 与 `issues.md` 边界如何界定？ -> A: `speckit-intake` 仅作记录与分流，精简 `issues.md` 表格与状态集；其余全部 skill（含 9 个核心 skill 与 `speckit-worktree-finish`）完全不提及 `issues.md` 或 `speckit-intake`。
- [D-005] Q: `AGENTS.md` 中的提交规则如何调整？ -> A: 移除三个规划门禁 commit 与冻结约束，保留按实施阶段提交（包含 `[X]` 勾选）与禁止对已提交记录做历史抹除，且不写入 `speckit-tasks` 与 `speckit-implement` 正文。

## Review Record

- 2026-12-20 | Decision: Approved | Scope: current full document | Open items: none | Risks: none

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 按官方主流程完成从规格到实施的交付 (Priority: P1)

维护者在 worktree 中启动需求开发后，按官方 Spec Kit `1.5.2.dev0` 主流程顺序推进：执行 `/speckit-specify` 与必做的 `/speckit-clarify`，澄清完成后等待用户检查规格；用户在对话中确认放行后，连续执行 `/speckit-plan`、`/speckit-tasks`、`/speckit-analyze`（按需）与 `/speckit-implement`，实施完成后等待用户验收再通过 `/speckit-worktree-finish` 交付。

**Why this priority**: 这是本次改造的核心目标，直接消除冗余状态机、恢复官方主流程并降低后续同步上游的维护成本。

**Independent Test**: 逐一比对 9 个核心 skill、5 个产物模板与 `AGENTS.md` 主流程说明，验证除分支定位、本地路径、去 hooks 与明确检查点衔接外，与官方 `1.5.2.dev0` 完全一致。

**Acceptance Scenarios**:

1. **Given** 仓库已处于 `<type>/<NNN>-<name>` 分支的 worktree，**When** 依次执行 9 个核心 skill，**Then** 每个 skill 均通过当前分支推导 `FEATURE_DIR`（`specs/<NNN>-<name>/`）并直接读取 `.specify/templates/` 与 `.specify/constitution.md`，全程不依赖 CLI 脚本或 extension hooks。
2. **Given** `/speckit-specify` 完成规格初稿，**When** 执行必做的 `/speckit-clarify`，**Then** 按官方逐题单问与 5 题上限完成澄清并更新 `checklists/requirements.md`，完成后暂停并在对话中等待用户检查确认规格再进入 `/speckit-plan`。
3. **Given** 用户在对话中放行规格，**When** 依次执行 `/speckit-plan`、`/speckit-tasks`、`/speckit-analyze`（按需）与 `/speckit-implement`，**Then** 流程连续推进至实施完成，中间不设额外审查门禁，仅在实施完成后等待用户验收再执行 `/speckit-worktree-finish`。
4. **Given** 特性包含 `data-model.md` 且存在受约束字段，**When** 执行 `/speckit-tasks` 与 `/speckit-analyze`，**Then** 任务通过显式引用 `data-model.md` 与 `Entity.field` 传递约束，一致性分析检测缺失引用与约束冲突并输出 `Constrained-Field Coverage` 表格。

---

### User Story 2 - 使用完全解耦的轻量级 Issue 分流 (Priority: P2)

开发途中出现缺陷、需求偏差或新增需求时，维护者或 Agent 通过 `/speckit-intake` 在 `issues.md` 中记录问题，并按类型分流到 `/speckit-converge` 或 `/speckit-specify`；其余所有 skill 保持完全独立，不感知 `issues.md` 或 `speckit-intake`。

**Why this priority**: 保留中途问题记录与清晰分流能力，同时彻底消除对核心 skill 与收尾 skill 的侵入耦合。

**Independent Test**: 审阅 `speckit-intake` 正文与其余 11 个 skill，确认 `speckit-intake` 仅保留记录与分流职责，且其余 11 个 skill 中零处提及 `issues.md` 或 `speckit-intake`。

**Acceptance Scenarios**:

1. **Given** 开发途中收到缺陷报告、需求偏差或新增需求，**When** 调用 `/speckit-intake`，**Then** 在 `FEATURE_DIR/issues.md` 精简表格中记录该条目，并按分类分流：`Implementation Gap` 分流至 `/speckit-converge`，`Spec Mismatch` 与 `New Requirement` 分流至 `/speckit-specify`，`Out of Scope` 标记延后。
2. **Given** 当前特性目录存在 `issues.md`，**When** 执行其余 11 个 skill（9 个核心 skill、`speckit-worktree-create`、`speckit-worktree-finish`），**Then** 这些 skill 按各自既定职责独立运行，不读取、校验、过滤或提及 `issues.md`。

---

### User Story 3 - 模板、流程文档与提交规则保持简洁一致 (Priority: P3)

维护者查阅 `.specify/templates/`、`AGENTS.md` 与 `docs/development.md` 时，看到的是与官方 `1.5.2.dev0` 对齐的模板、仅含两处检查点的清晰主流程、轻量 `speckit-intake` 说明以及精简后的提交规则。

**Why this priority**: 模板与文档决定每个新会话中 Agent 的实际执行行为，必须与更新后的 skill 零偏差。

**Independent Test**: 检查 `.specify/templates/`、`AGENTS.md`、`docs/development.md` 与全部 12 个 skill 的一致性，并运行 `pnpm format && pnpm check && pnpm build` 验证仓库质量门禁。

**Acceptance Scenarios**:

1. **Given** 模板更新完成，**When** 将 `.specify/templates/` 下 5 个模板与官方 `1.5.2.dev0` 逐一 diff，**Then** 除命令占位符静态渲染为 `/speckit-*` 外，内容与官方完全一致（含 `plan-template.md` 顶部的 `**Spec**: [spec.md](./spec.md)`）。
2. **Given** `AGENTS.md` 与 `docs/development.md` 更新完成，**Then** 主流程清晰标明两处检查点（`clarify` 后、`implement` 后）、提问前先查代码库的习惯、精简后的实施阶段提交规则与轻量 `speckit-intake` 职责，且满足宪章文档单一归属规则。

---

### Edge Cases

- 在主工作区或非 `<type>/<NNN>-<name>` 分支调用任意核心 skill 或 `speckit-intake` 时，中止并提示先运行 `/speckit-worktree-create`。
- 特性目录缺少 `data-model.md` 或不含受约束字段时，`/speckit-tasks` 与 `/speckit-analyze` 正常跳过受约束字段检查。
- `/speckit-clarify` 扫描后无关键歧义需要提问时，仍输出覆盖率摘要并暂停，等待用户在对话中确认规格后再进入 `/speckit-plan`。
- `/speckit-intake` 收到无法立即分类的报告时，向用户提一个简短澄清问题后再分流。
- 仓库既有 `demo_echo` 示例、测试套件、`worktree` 脚本测试与 `.specify/constitution.md`（v2.2.0）均不受影响。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 9 个核心 skill（`speckit-specify`、`speckit-clarify`、`speckit-plan`、`speckit-tasks`、`speckit-analyze`、`speckit-implement`、`speckit-checklist`、`speckit-constitution`、`speckit-converge`）MUST 完整回归官方 Spec Kit `1.5.2.dev0` 的主流程正文与步骤。
- **FR-002**: 全部 skill MUST 保留去 CLI 外壳与去 extension hooks 的本地形态：通过当前 git 分支 `<type>/<NNN>-<name>` 推导 `FEATURE_DIR`（`specs/<NNN>-<name>/`），直接读取 `.specify/templates/` 与 `.specify/constitution.md`，静态渲染 `/speckit-*` 命令名。
- **FR-003**: 5 个产物模板（`spec-template.md`、`plan-template.md`、`tasks-template.md`、`checklist-template.md`、`constitution-template.md`）MUST 与官方 `1.5.2.dev0` 对齐，移除自定义 `Open Decisions`、`Review Record` 与计划中的 `Status: Draft` 区块，并将 `plan-template.md` 顶部链接更新为 `**Spec**: [spec.md](./spec.md)`。
- **FR-004**: `/speckit-clarify` MUST 在主流程中保持必做，并在完成报告末尾明确暂停等待用户在对话中检查确认规格后再进入 `/speckit-plan`（不在 `spec.md` 中添加额外审查状态字段）。
- **FR-005**: 主流程人工检查点 MUST 仅保留两处：`/speckit-clarify` 完成后（进入 `/speckit-plan` 前）与 `/speckit-implement` 完成后（执行 `/speckit-worktree-finish` 前）；`/speckit-plan`、`/speckit-tasks`、`/speckit-implement` 之间不设额外门禁或审查流程。
- **FR-006**: `/speckit-tasks` 与 `/speckit-analyze` MUST 包含官方 `1.5.2.dev0` 的 `data-model.md` 受约束字段显式引用（`Entity.field`）与漂移检测规则。
- **FR-007**: `/speckit-intake` MUST 精简为轻量级 skill，负责在 `FEATURE_DIR/issues.md` 中使用精简表格（`ID`、`Date`、`Summary`、`Classification`、`Route`、`Status`、`Notes`）与精简状态集（`Open`、`Routed`、`Resolved`、`Deferred`）记录问题，并按分类分流至 `/speckit-converge`（`Implementation Gap`）或 `/speckit-specify`（`Spec Mismatch`、`New Requirement`），以及登记范围外事项（`Out of Scope`）。
- **FR-008**: 其余全部 11 个 skill（9 个核心 skill、`speckit-worktree-create`、`speckit-worktree-finish`）MUST 完全不提及 `issues.md` 或 `speckit-intake`，移除所有跨 skill 的 `issues.md` 读取、门禁校验、任务过滤、阶段冻结与回滚耦合。
- **FR-009**: `AGENTS.md` MUST 同步更新：
  - 主流程标明两处检查点（`clarify` 完成后、`implement` 完成后）及 `clarify` 必做；
  - 补充“提问前先检查代码库与文档”的轻量交互习惯；
  - 精简「提交规则」为按实施阶段提交（包含 `[X]` 勾选）与禁止对已提交记录做历史抹除，移除规划三节点门禁 commit 条款；
  - 说明 `speckit-intake` 的轻量记录与分流定位。
- **FR-010**: `docs/development.md` MUST 同步更新 Spec Kit 流程表、维护说明与文件地图，与更新后的 skill、模板和 `AGENTS.md` 保持一致且不违背宪章单一归属规则。
- **FR-011**: `.specify/constitution.md`（v2.2.0）保持不变，本次变更遵守其全部 6 条核心原则（含公开引用、质量门禁与模板变更要求）。

### Key Entities

- **核心 Spec Skill**：`.dsh/skills/speckit-{specify,clarify,plan,tasks,analyze,implement,checklist,constitution,converge}/SKILL.md`。
- **产物模板**：`.specify/templates/{spec,plan,tasks,checklist,constitution}-template.md`。
- **轻量 Issue 记录**：`specs/<NNN>-<name>/issues.md`，由 `speckit-intake` 独占维护。
- **流程引导文档**：`AGENTS.md` 与 `docs/development.md`。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 9 个核心 skill 除分支定位、本地模板/宪章路径、去 hooks 及 `speckit-clarify` 末尾检查点提示外，与官方 `1.5.2.dev0` 原文 100% 一致。
- **SC-002**: 5 个模板除 `/speckit-*` 命令名静态渲染外，与官方 `1.5.2.dev0` 逐行一致。
- **SC-003**: 除 `speckit-intake/SKILL.md` 外，其余 11 个 skill 中 `issues.md`、`speckit-intake`、`Open Decisions`、`Review Record` 出现次数均为 0。
- **SC-004**: `AGENTS.md`、`docs/development.md` 与全部 12 个 skill 对主流程、两处检查点、提交规则与 `speckit-intake` 职责的描述完全一致。
- **SC-005**: `pnpm format && pnpm check` 与 `pnpm build` 全部通过（退出码 0），既有源码测试、产物测试与 worktree 脚本测试全部通过。

## Assumptions

- 官方 `github/spec-kit` `main`（`ef49c03`，`v1.5.2.dev0`）作为本次对齐基线。
- `speckit-worktree-create` 与 `.specify/scripts/` 全部脚本保持不变。
- `README.md` 面向插件用户，不涉及内部开发流程，本次无需修改。
- 历史 `specs/001-*` 至 `specs/033-*` 保持原样。
