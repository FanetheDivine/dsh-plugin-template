# Research: 对齐官方 Spec Kit 主流程与轻量化 Issue 分流

## Decision 1: 上游对齐基线与静态渲染规则

- **Decision**: 以 `github/spec-kit` `main` 分支 `ef49c03`（`v1.5.2.dev0`）作为 9 个核心 skill 与 5 个产物模板的权威基线，实施阶段克隆该基线到临时目录对照写入并在完成后清理临时目录。
- **Rationale**: 该提交是官方最新主线，包含 PR #5458（`tasks` 与 `analyze` 的 `data-model.md` 受约束字段引用及漂移检测）、PR #5785（`checklist` 强制 `spec.md`）与 PR #5806（`plan-template.md` 顶部相对链接 `[spec.md](./spec.md)`）。
- **Alternatives considered**: 仅手工修补当前本地 skill。手工修补容易遗漏官方 `specify`、`clarify`、`plan` 中的原始细节并留下旧门禁残余，直接以官方基线为基础做最小固定替换更可靠。

## Decision 2: 统一本地化适配规则（去 CLI 外壳与去 Hooks）

- **Decision**: 对官方 9 个核心命令模板统一应用以下固定变换，其余正文保持官方原貌：
  1. Frontmatter 使用 DSH 本地 skill 头（`name`、`description`、`metadata: { author: dsh-plugin-template, source: local }`），移除 `handoffs` 与 `scripts`。
  2. 移除所有 `Pre-Execution Checks`、`Post-Execution Checks`、`Mandatory Post-Execution Hooks` 及 `.specify/extensions.yml` hooks 相关说明与 `Done When` 中的 hooks 勾选行。
  3. 将 `{SCRIPT}` 定位步骤替换为统一的分支定位规则：运行 `git branch --show-current`，要求匹配 `<type>/<NNN>-<name>` 且最后 `/` 后匹配 `^[0-9]{3,}-`，推导 `FEATURE_DIR` 为 `specs/<that part>/`；未匹配时中止并提示运行 `/speckit-worktree-create`。
  4. 将 `/memory/constitution.md` 替换为 `.specify/constitution.md`，将模板读取替换为直接读取 `.specify/templates/<name>-template.md`。
  5. 将 `__SPECKIT_COMMAND_*__` 静态渲染为 `/speckit-*`，将 `{ARGS}` 渲染为 `$ARGUMENTS`。
  6. 仅在 `speckit-clarify` 末尾完成报告与 `Done When` 中补充一行检查点提示：澄清完成后等待用户在对话中检查并确认规格，再进入 `/speckit-plan`。
  7. 在 `speckit-implement` 完成报告末尾保留验收通过后运行 `/speckit-worktree-finish` 的收尾衔接。
- **Rationale**: 固定变换规则与官方主流程完全正交，后续跟踪上游更新只需复现同一套机械替换。
- **Alternatives considered**: 恢复 `specify` CLI 托管。已由用户在 032 与本次需求中明确排除。

## Decision 3: `speckit-intake` 轻量化结构与全仓解耦

- **Decision**:
  - `speckit-intake/SKILL.md` 仅保留：分支定位、`FEATURE_DIR/issues.md` 精简 7 列表（`ID | Date | Summary | Classification | Route | Status | Notes`）、4 种分类（`Implementation Gap` → `/speckit-converge`、`Spec Mismatch` → `/speckit-specify`、`New Requirement` → `/speckit-specify`、`Out of Scope` → 延后记录）、4 种状态（`Open`、`Routed`、`Resolved`、`Deferred`）与简洁的执行步骤。
  - 移除 `speckit-worktree-finish/SKILL.md` 的 `Deliver mode requires clean issue status` 前置检查，以及 9 个核心 skill 中全部 `issues.md`、`speckit-intake`、`Open Decisions`、`Review Record` 相关内容。
- **Rationale**: 彻底消除跨 skill 状态耦合，恢复 `speckit-intake` 作为纯记录与分流工具的初衷。
- **Alternatives considered**: 在 `worktree-finish` 保留只读提醒。用户已明确要求其余全部 skill 完全不提及 `speckit-intake` 与 `issues.md`。

## Decision 4: `AGENTS.md` 与 `docs/development.md` 的职责切分

- **Decision**:
  - `AGENTS.md` 持有流程触发顺序、两处检查点（`clarify` 完成后、`implement` 完成后）、“提问前先查代码库与文档”的通用交互习惯、轻量 `issue` 分流说明与精简后的实施阶段提交规则。
  - `docs/development.md` 持有 Spec Kit 命令产出表、本地维护方式与文件地图，不再复述 `AGENTS.md` 中的触发条件或提交细则。
- **Rationale**: 严格遵守宪章原则 III 的文档单一归属约束。
- **Alternatives considered**: 在两处同时维护完整规则。会造成重复维护和后续漂移，违反宪章原则 III。
