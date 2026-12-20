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
