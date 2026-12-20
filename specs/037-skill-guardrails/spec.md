# Feature Specification: Spec Kit Skill 护栏补齐与研究产物约定

**Feature Branch**: `refactor/037-skill-guardrails`

**Created**: 2026-12-20

**Status**: Draft

**变更类别**: 模板变更

**Input**: User description: "补齐 speckit skill 精简后缺失的 5 项护栏与约定：worktree-finish 主工作区拦截与 deliver 模式禁止强删；核心 skill 分支格式校验与前置文件缺失中止条件；implement 读取 spec.md、提醒每阶段收口 commit 且禁止提交环境变量与关键密钥；外部缓存遵循公开引用约束；补充 research.md 结构约定。"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 收尾与核心流程阶段具备明确的安全与前置护栏 (Priority: P1)

开发者与 Agent 执行 Spec Kit 流程时，每个依赖特性分支的 skill 在进入主步骤前校验分支格式与前置产物，`speckit-worktree-finish` 额外校验当前不在主工作区且在 deliver 模式下禁止强删 worktree。

**Why this priority**: 缺少前置守卫时，误在 `main` 或缺少 `spec.md`/`plan.md`/`tasks.md` 的环境下继续执行，会引发错误目录写入或误删未提交变更。

**Independent Test**: 逐一核查 8 个依赖特性分支的 `speckit-*` skill，验证分支格式校验、前置文件缺失中止条件，以及 `speckit-worktree-finish` 的主工作区拦截与 deliver 模式禁止强删规则均清晰可执行。

**Acceptance Scenarios**:

1. **Given** `speckit-worktree-finish` 启动（deliver 或 abandon 模式），**When** 当前 `WORKTREE_PATH` 等于 `MAIN_WORKTREE` 或分支不符合 `<type>/<NNN>-<name>`（`/` 后段匹配 `^[0-9]{3,}-`），**Then** skill 明确要求停止执行并报告原因。
2. **Given** `speckit-worktree-finish` 在 deliver 模式执行清理，**When** `finish-worktree.sh --merged` 因未提交改动、未推送提交或状态不满足而拒绝移除，**Then** skill 明确要求报告拒绝原因并停止，禁止强制删除 worktree。
3. **Given** 依赖特性分支的 7 个核心 skill（`speckit-specify`、`speckit-plan`、`speckit-tasks`、`speckit-analyze`、`speckit-implement`、`speckit-converge`、`speckit-intake`），**When** 当前分支不符合 `<type>/<NNN>-<name>`（`/` 后段匹配 `^[0-9]{3,}-`），**Then** 每个 skill 明确要求停止并指示先运行 `/speckit-worktree-create`。
4. **Given** 依赖上游产物的 skill（`speckit-plan` 依赖 `spec.md`；`speckit-tasks` 依赖 `spec.md` 与 `plan.md`；`speckit-analyze`、`speckit-implement`、`speckit-converge` 依赖 `spec.md`、`plan.md` 与 `tasks.md`），**When** 任一必需前置产物缺失，**Then** skill 明确要求停止并指向对应的前置命令。

---

### User Story 2 - 实施阶段读取完整规格、落实分阶段提交并防止敏感信息入库 (Priority: P1)

Agent 执行 `/speckit-implement` 时，在实施前完整读取 `spec.md`、`plan.md` 与 `tasks.md`，在每个阶段结束后按项目提交规则完成独立 commit，并在提交前确保环境变量文件与密钥、令牌等敏感凭证不会进入 git 历史。

**Why this priority**: `speckit-implement` 验收步骤要求核对实现是否匹配 `spec.md`，`AGENTS.md` 强制要求每个实施阶段对应一个包含 `[X]` 勾选的 commit，且一旦环境变量或密钥被提交到 git 历史将引发严重安全风险。

**Independent Test**: 核查 `.dsh/skills/speckit-implement/SKILL.md`，确认上下文读取列表显式包含 `spec.md`，阶段执行规则显式要求按 `AGENTS.md` 提交规则逐阶段提交，且明确禁止提交环境变量文件、密钥、令牌与敏感凭证。

**Acceptance Scenarios**:

1. **Given** Agent 启动 `/speckit-implement`，**When** 执行上下文加载步骤，**Then** 读取列表显式包含 `spec.md`、`plan.md`、`tasks.md`、`.specify/constitution.md` 与已存在的辅助设计产物。
2. **Given** Agent 完成 `tasks.md` 的一个实施阶段，**When** 该阶段全部任务完成并勾选 `[X]`，**Then** skill 明确指示按 `AGENTS.md` 提交规则为本阶段创建独立 commit，再进入下一阶段。
3. **Given** Agent 在实施与提交阶段暂存变更，**When** 工作区存在 `.env*` 等环境变量文件、私钥、API key、token 或其他敏感凭证，**Then** skill 明确禁止将其暂存或提交到 git，并要求通过 `.gitignore` 排除或移出跟踪范围。

---

### User Story 3 - 外部参考缓存遵循公开引用约束且研究产物有统一结构 (Priority: P2)

Agent 在 `/speckit-specify` 初始化并在 `/speckit-plan` 复用 `research.md` 与 `references/` 时，按统一模板组织 `research.md` 的章节结构，并确保提交到 git 的缓存文件与索引严格遵守公开引用原则。

**Why this priority**: 两阶段共用 `research.md` 缺少统一骨架容易产生格式漂移；直接缓存私有 Figma 或内部文档链接会违反宪章原则 V。

**Independent Test**: 核查 `.specify/templates/research-template.md`、`.dsh/skills/speckit-specify/SKILL.md`、`.dsh/skills/speckit-plan/SKILL.md` 与 `docs/development.md`，验证模板章节完整覆盖两阶段需求，且两个 skill 对公开引用与模板引用的口径一致。

**Acceptance Scenarios**:

1. **Given** `.specify/templates/research-template.md`，**When** `/speckit-specify` 初始化 `research.md` 且 `/speckit-plan` 在 Phase 0 补充技术调研，**Then** 模板提供清晰的 `External References`（可选）、`Repository Findings` 与 `Technical Decisions`（含 `Decision`、`Rationale`、`Alternatives considered`）三段结构。
2. **Given** 用户提供外部文档、Figma 链接或截图，**When** `/speckit-specify` 或 `/speckit-plan` 将资料写入 `references/` 并在 `research.md` 建立索引，**Then** skill 明确要求遵守 `.specify/constitution.md` 原则 V（公开引用）：仅记录公网 URL 与仓库内相对路径；遇到私有或受限访问来源时，仅在跟踪文件中保留脱敏摘要并省略私有 URL，避免将私有资产提交到 git。

---

### Edge Cases

- 当特性分支包含多层斜杠（如 `feat/scope/037-name` 或 `refactor/037-skill-guardrails`）时，分支格式校验统一取最后一个 `/` 之后的片段校验 `^[0-9]{3,}-`，与现有 worktree 脚本口径一致。
- 当需求无任何外部文档或 UI 来源时，`research.md` 应移除可选的 `External References` 章节，不保留空表。
- 当 `speckit-worktree-finish` 运行在 abandon 模式时，允许按用户确认调用 `finish-worktree.sh --abandon` 放弃未提交工作，不受 deliver 模式禁止强删条款阻碍。
- 本次变更仅涉及 `.dsh/skills/`、`.specify/templates/` 与 `docs/`，保持 `src/` 示例、`README.md` 与现有测试完整通过（遵循宪章原则 II，不为提示词与模板文本编写静态文案单元测试）。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `.dsh/skills/speckit-worktree-finish/SKILL.md` MUST 在前置校验中要求识别 `WORKTREE_PATH`、`BRANCH_NAME` 与 `MAIN_WORKTREE`，当 `WORKTREE_PATH` 等于 `MAIN_WORKTREE` 或分支末段不匹配 `^[0-9]{3,}-` 时停止执行并报告原因。
- **FR-002**: `.dsh/skills/speckit-worktree-finish/SKILL.md` MUST 在 Cleanup 步骤明确声明：deliver 模式下当 `finish-worktree.sh --merged` 拒绝移除时，报告拒绝原因并停止，禁止强制删除 worktree；并在 Deliver Mode 第 5 步明确仅在当前分支尚无已打开 PR 时执行 `gh pr create --fill --base main`，从第 6、7 步重启回第 2 步后直接 `git push` 并复用已记录的 `<PR>`。
- **FR-003**: 依赖特性分支的 7 个 skill（`speckit-specify`、`speckit-plan`、`speckit-tasks`、`speckit-analyze`、`speckit-implement`、`speckit-converge`、`speckit-intake`）MUST 明确校验当前分支格式 `<type>/<NNN>-<name>`（末段匹配 `^[0-9]{3,}-`），不匹配时停止并提示先运行 `/speckit-worktree-create`。
- **FR-004**: 依赖前置产物的 skill MUST 在启动校验中声明必需文件及缺失时的中止提示：
  - `speckit-plan`：`spec.md`（指向 `/speckit-specify`）。
  - `speckit-tasks`：`spec.md`、`plan.md`（指向 `/speckit-specify` 或 `/speckit-plan`）。
  - `speckit-analyze`、`speckit-implement`、`speckit-converge`：`spec.md`、`plan.md`、`tasks.md`（指向对应前置命令）。
- **FR-005**: `.dsh/skills/speckit-implement/SKILL.md` MUST 在 Step 2 读取列表中显式包含 `spec.md`，在 Step 3 明确每个实施阶段完成后按 `AGENTS.md` 提交规则创建一个包含本阶段产出与对应 `[X]` 勾选的 commit，并明确禁止暂存或提交环境变量文件（如 `.env*`）、私钥、API key、token 与其他敏感凭证（提交前核查暂存文件并确保敏感文件由 `.gitignore` 排除）。
- **FR-006**: `.dsh/skills/speckit-specify/SKILL.md` 与 `.dsh/skills/speckit-plan/SKILL.md` MUST 在缓存 `references/` 与索引 `research.md` 的步骤中引用 `.specify/constitution.md` 原则 V（公开引用），要求提交到 git 的文件只含公网 URL 与仓库内相对路径，私有来源仅记录脱敏摘要并省略私有 URL。
- **FR-007**: 仓库 MUST 新增 `.specify/templates/research-template.md`，定义 `External References`（可选）、`Repository Findings` 与 `Technical Decisions` 结构，并由 `speckit-specify`（初始化）与 `speckit-plan`（复用并补充）直接读取。
- **FR-008**: `AGENTS.md`（提交规则限定为产生文件变更的步骤结束后 MUST commit）、`docs/development.md` 与 `CHANGELOG.md` MUST 同步反映上述模板与流程护栏调整，遵守宪章原则 III（单一文档归属）与 `AGENTS.md` 写作规范。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 8 个依赖特性分支的 `speckit-*` skill 的分支格式校验、前置文件缺失中止条件与 `speckit-worktree-finish` 安全护栏 100% 落盘且表述一致。
- **SC-002**: `.specify/templates/research-template.md` 存在且被 `speckit-specify` 与 `speckit-plan` 共同引用，无重复章节定义。
- **SC-003**: 所有修改后的 skill 保持精炼定位（单文件行数增幅控制在 10 行以内），符合 `AGENTS.md` 写作规范与宪章原则 III、原则 V。
- **SC-004**: `pnpm format && pnpm run full-check` 退出码为 0，模板示例与发布包边界测试（排除 `.dsh/` 与 `.specify/`）全部通过。

## Assumptions

- 本变更不修改 `src/` 代码、shell 脚本行为或前端界面，无需执行实机测试；按宪章原则 II 禁止为提示词或模板静态文本新增单元测试。
- `speckit-worktree-create`、`speckit-clarify` 与 `speckit-constitution` 不依赖已有特性分支推导 `FEATURE_DIR`，不在本次分支格式校验改动范围内。
- `docs/development.md` 文件地图以 `.specify/templates/` 目录级展示，新增 `research-template.md` 无需展开目录内单个模板文件，仅需在「维护 Spec Kit 流程」节保持准确说明。
