# Quickstart Validation: Spec Kit Skill 护栏补齐与研究产物约定

## Prerequisites

- 当前位于特性 worktree：`worktrees/037-skill-guardrails`（分支 `refactor/037-skill-guardrails`）。
- 依赖已就绪（`node_modules/` 可用）。

## Validation Steps

### 1. 核对新增模板

检查 `.specify/templates/research-template.md` 存在且包含以下章节：

- `# Research: [FEATURE]`
- `## External References`（标注可选，表格含 `Public URL` 与 `Cached Path`，并引用宪章原则 V）
- `## Repository Findings`
- `## Technical Decisions`（含 `Decision`、`Rationale`、`Alternatives considered`）

### 2. 核对 8 个 Skill 护栏与行数增幅

执行以下命令核对改动与行数变化：

```sh
git diff --stat main -- .dsh/skills/
```

逐文件确认：

- `speckit-worktree-finish/SKILL.md`：包含 `WORKTREE_PATH == MAIN_WORKTREE` 停止条件、分支末段 `^[0-9]{3,}-` 校验，deliver 模式下 `finish-worktree.sh --merged` 拒绝移除时停止且禁止强删，以及第 5 步仅在尚无 PR 时执行 `gh pr create`、重启流程复用已有 `<PR>`。
- `speckit-specify/SKILL.md`、`speckit-intake/SKILL.md`：校验分支末段 `^[0-9]{3,}-`，不匹配时停止并提示 `/speckit-worktree-create`。
- `speckit-plan/SKILL.md`：校验分支格式及 `spec.md` 存在性。
- `speckit-tasks/SKILL.md`：校验分支格式及 `spec.md`、`plan.md` 存在性。
- `speckit-analyze/SKILL.md`、`speckit-implement/SKILL.md`、`speckit-converge/SKILL.md`：校验分支格式及 `spec.md`、`plan.md`、`tasks.md` 存在性。
- `speckit-implement/SKILL.md`：Step 2 显式包含 `spec.md`；Step 3 明确每阶段按 `AGENTS.md` 提交规则 commit，且禁止暂存或提交 `.env*`、私钥、API key、token 等敏感凭证。
- `speckit-specify/SKILL.md` 与 `speckit-plan/SKILL.md`：引用 `.specify/templates/research-template.md` 与 `.specify/constitution.md` 原则 V。
- 每个被修改的 `SKILL.md` 相对 `main` 行数增幅不超过 10 行。

### 3. 核对文档同步与公开引用

- 检查 `AGENTS.md`、`docs/development.md` 与 `CHANGELOG.md` 已同步更新，无失效相对链接与本机绝对路径。

### 4. 运行仓库质量门禁

```sh
pnpm format && pnpm run full-check
```

## Expected Outcomes

- 所有 8 个 skill、新增模板与文档均通过人工核查。
- `pnpm format && pnpm run full-check` 退出码为 `0`，类型检查、lint、源码单测、构建与 `package-pack` 产物测试全部通过（`.dsh/` 与 `.specify/` 不进入发布包）。
