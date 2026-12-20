# Research: Spec Kit Skill 护栏补齐与研究产物约定

## Repository Findings

### 1. 涉及的 Skill 文件现状（`.dsh/skills/speckit-*/SKILL.md`）

| Skill | 当前路径推导与前置检查 | 缺失或需补齐项 |
| --- | --- | --- |
| `speckit-specify` | Step 1 仅写 `Derive FEATURE_DIR=... from the current branch <type>/<NNN>-<name>` | 补齐分支格式校验与中止提示；初始化 `research.md` 时读取 `.specify/templates/research-template.md`；缓存外部来源与记录 URL 时声明遵守宪章原则 V |
| `speckit-plan` | Step 1 仅做路径推导；Step 3 复用并补充 `research.md` 与 `references/` | 补齐分支格式校验与缺少 `spec.md` 时的中止提示；沿用 `research-template.md` 结构补充 `Technical Decisions`；新增外部缓存时声明遵守宪章原则 V |
| `speckit-tasks` | Step 1 仅做路径推导 | 补齐分支格式校验与缺少 `spec.md` / `plan.md` 时的中止提示 |
| `speckit-analyze` | Step 1 仅做路径推导 | 补齐分支格式校验与缺少 `spec.md` / `plan.md` / `tasks.md` 时的中止提示 |
| `speckit-implement` | Step 1 仅做路径推导；Step 2 读取 `tasks.md`、`plan.md` 等（缺 `spec.md`）；Step 3 未提阶段 commit，亦未约束禁止提交敏感文件 | 补齐分支格式校验与缺少 `spec.md` / `plan.md` / `tasks.md` 时的中止提示；Step 2 显式读取 `spec.md`；Step 3 明确每阶段完成后按 `AGENTS.md` 提交规则 commit，且禁止暂存或提交 `.env*` 等环境变量文件、密钥、令牌与敏感凭证 |
| `speckit-converge` | Step 1 仅做路径推导 | 补齐分支格式校验与缺少 `spec.md` / `plan.md` / `tasks.md` 时的中止提示 |
| `speckit-intake` | Step 1 仅做路径推导 | 补齐分支格式校验与中止提示 |
| `speckit-worktree-finish` | Deliver Mode 仅写 `run inside WORKTREE_PATH`；Cleanup 未说明 deliver 模式下拒绝强删 | 补齐 `WORKTREE_PATH == MAIN_WORKTREE` 拦截、分支格式校验，以及 deliver 模式下 `finish-worktree.sh` 拒绝执行时停止且禁止强删的约束 |

无需分支推导的 skill：`speckit-worktree-create`、`speckit-clarify`、`speckit-constitution`。

### 2. 模板与文档现状

- `.specify/templates/` 当前包含 4 个产物模板：`spec-template.md`、`plan-template.md`、`tasks-template.md`、`constitution-template.md`。
- `research.md` 在 `speckit-specify` 与 `speckit-plan` 两阶段共享，目前缺少统一模板文件。
- `specs/036-tests-and-scripts/research.md` 已采用 `External References`、`Repository Findings`、`Technical Decisions` 三段结构，可作为 `research-template.md` 的标准骨架。
- `docs/development.md` 的「维护 Spec Kit 流程」节说明 `.specify/templates/` 与 `research.md` 复用方式；文件地图以目录级列出 `.specify/templates/`。

### 3. 宪章与流程约束

- **原则 II（测试原则）**：禁止测试提示词原文、静态文案与仓库工作流脚本；本变更仅涉及 `.dsh/skills/`、`.specify/templates/` 与 `docs/`，不改动 `src/` 插件逻辑，交付前执行 `pnpm format && pnpm run full-check` 验证仓库门禁与发布包边界（`.dsh/` 与 `.specify/` 保持排除在发布包外）。
- **原则 III（文档结构）**：技术文档每条信息保持单一归属；`research.md` 结构约定集中在 `.specify/templates/research-template.md`，提交规则与公开引用约束分别链接或引用 `AGENTS.md` 与 `.specify/constitution.md`，避免全文复述。
- **原则 V（公开引用）**：全部 git 跟踪文件只允许公网 URL 或仓库内相对路径，禁止本机绝对路径、仓库外相对路径及其他用户无权访问的私有 URL。
- **`docs/template-conversion.md`**：本需求属于「模板变更」，保持 `demo_echo` 示例、`README.md` 与现有测试可用。

## Technical Decisions

### Decision 1: 分支格式校验与前置产物缺失守卫的统一口径

- **Decision**: 在 7 个核心 skill（`speckit-specify`、`speckit-plan`、`speckit-tasks`、`speckit-analyze`、`speckit-implement`、`speckit-converge`、`speckit-intake`）的 Step 1 使用统一的一句守卫：从当前分支推导 `FEATURE_DIR=specs/<NNN>-<name>/`，要求最后一个 `/` 后的片段匹配 `^[0-9]{3,}-`，否则停止并提示先运行 `/speckit-worktree-create`。对有必需前置产物的 skill（`plan`、`tasks`、`analyze`、`implement`、`converge`），在同一条 Step 1 补充前置文件存在性检查与缺失时指向的前置命令。
- **Rationale**: 在不回退到冗长样板的前提下恢复硬性拦截，避免在 `main`、非法分支或跳过前置阶段时继续执行。
- **Alternatives considered**: 抽取成外部校验脚本并在每个 skill 调用（会增加无关脚本执行开销，且与 `032-drop-specify-shell` 确立的无外壳脚本原则相悖）。

### Decision 2: `speckit-worktree-finish` 前置校验与 deliver 防强删

- **Decision**: 在 `speckit-worktree-finish` 顶部增加简短的 `## Preconditions` 节，明确推导 `WORKTREE_PATH`（`git rev-parse --show-toplevel`）、`BRANCH_NAME`（`git rev-parse --abbrev-ref HEAD`）和 `MAIN_WORKTREE`（`git worktree list --porcelain` 首条 `worktree` 行），当 `WORKTREE_PATH` 等于 `MAIN_WORKTREE` 或分支末段不匹配 `^[0-9]{3,}-` 时立即停止并报告原因。在 `## Cleanup` 第 3 步明确：deliver 模式下 `finish-worktree.sh --merged` 拒绝移除时报告原因并停止，禁止强制删除 worktree。
- **Rationale**: `Deliver Mode` 与 `Abandon Mode` 共用同一前置校验，放在顶部一次声明即可消除重复并防止主工作区误操作；Cleanup 中仅对 deliver 模式限制强删，保留 abandon 模式经用户确认后丢弃本地改动的能力。
- **Alternatives considered**: 仅依赖脚本本身报错（Agent 在看到脚本拒绝时若无明确约束，容易擅自改用 `git worktree remove --force` 绕过）。

### Decision 3: 新增 `.specify/templates/research-template.md` 统一两阶段研究结构

- **Decision**: 新增 `.specify/templates/research-template.md`，包含三个顶层章节：`## External References`（标注可选，无外部资料时移除，表格列为 `| Source | Public URL | Cached Path |`）、`## Repository Findings`（`speckit-specify` 阶段记录仓库探索事实与约束）、`## Technical Decisions`（`speckit-plan` Phase 0 阶段以 `Decision`、`Rationale`、`Alternatives considered` 格式记录技术决策）。`speckit-specify` 初始化 `research.md` 时读取该模板，`speckit-plan` 在已有 `research.md` 基础上按模板补充。
- **Rationale**: 与 `.specify/templates/` 现有 4 个模板保持一致的架构模式，符合宪章原则 III 的单一信息归属，避免在两个 skill 中重复描述同一份文件结构。
- **Alternatives considered**: 在 `speckit-specify` 与 `speckit-plan` 各自用正文描述章节格式（容易产生双写漂移）。

### Decision 4: 外部缓存遵守宪章原则 V（公开引用）

- **Decision**: 在 `speckit-specify` 的 Explore and cache 步骤与 `speckit-plan` 的 Phase 0 步骤中明确引用 `.specify/constitution.md` 原则 V：提交到 git 的 `references/` 文件与 `research.md` 索引只允许公网 URL 与仓库内相对路径；若用户提供私有或受限访问来源（如私有 Figma 或内部文档），仅在跟踪文件中写入脱敏摘要并省略私有 URL，避免将私有资产提交到 git。
- **Rationale**: 直接引用宪章原则 V 保持单一归属，同时给出处理私有来源的可执行做法，兼顾探索留痕与仓库安全。
- **Alternatives considered**: 将 `specs/*/references/` 整体加入 `.gitignore`（会丢失公开参考资料与 PR 摘要的协作复现能力，且与 `specs/036-tests-and-scripts/references/` 既有实践冲突）。

### Decision 5: `speckit-implement` 补读 `spec.md`、分阶段 commit 与敏感信息防提交

- **Decision**: 在 `speckit-implement` Step 2 读取列表中显式加入 `spec.md`；在 Step 3 补充两条执行规则：每个实施阶段完成并勾选 `[X]` 后按 `AGENTS.md` 提交规则创建该阶段的独立 commit；提交前核查暂存区与 `.gitignore`，禁止暂存或提交环境变量文件（如 `.env*`）、私钥、API key、token 或其他敏感凭证。
- **Rationale**: 读取 `spec.md` 使 Step 4 的规格一致性核查闭环；引用 `AGENTS.md` 避免复述提交规则细节；在实施与提交的直接入口明确敏感信息红线，防止凭证进入 git 历史。
- **Alternatives considered**: 将敏感信息禁令仅写入 `AGENTS.md`（实际产生和提交代码与配置文件的核心环节在 `speckit-implement`，放在此处约束最贴近动作点）。

