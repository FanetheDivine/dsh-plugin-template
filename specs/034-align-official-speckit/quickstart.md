# Quickstart: 对齐官方 Spec Kit 主流程与轻量化 Issue 分流

## 前置条件

- 位于特性 worktree：`worktrees/034-align-official-speckit`
- 已安装依赖：`node_modules/` 就绪

## 专项验收步骤

### 1. 核对 5 个模板与官方 `1.5.2.dev0` 对齐

检查 `.specify/templates/` 下的 5 个文件：

- `spec-template.md` 与 `plan-template.md` 不含 `Open Decisions`、`Review Record`，`plan-template.md` 顶部为 `**Spec**: [spec.md](./spec.md)` 且不含 `**Status**: Draft` 与 `**Input**` 行。
- `tasks-template.md`、`checklist-template.md`、`constitution-template.md` 与官方 `1.5.2.dev0` 一致（命令占位符渲染为 `/speckit-*`）。

### 2. 核对 9 个核心 skill 与官方主流程对齐及零耦合

运行检索确认以下条件全部成立：

1. 除 `.dsh/skills/speckit-intake/SKILL.md` 外，其余 11 个 skill 中 `issues\.md|speckit-intake|Open Decisions|Review Record` 匹配数为 0。
2. 全部 12 个 skill 中 `extensions\.yml|EXECUTE_COMMAND|check-prerequisites\.sh|setup-plan\.sh|setup-tasks\.sh|resolve-template\.sh|create-new-feature\.sh|/memory/constitution\.md` 匹配数为 0。
3. `.dsh/skills/speckit-tasks/SKILL.md` 与 `.dsh/skills/speckit-analyze/SKILL.md` 包含官方 `1.5.2.dev0` 的 `data-model.md` 受约束字段引用与 `Constrained-Field Coverage` 检查规则。
4. `.dsh/skills/speckit-clarify/SKILL.md` 包含官方逐题单问、5 题上限、提问质量规则及末尾等待用户检查规格的提示。

### 3. 核对轻量 `speckit-intake` 与文档一致性

1. `.dsh/skills/speckit-intake/SKILL.md` 仅包含分支定位、7 列 `issues.md` 表、4 状态与分流规则（`/speckit-converge`、`/speckit-specify`、范围外延后）。
2. `AGENTS.md` 与 `docs/development.md` 对主流程、两处检查点、提交规则与 `speckit-intake` 描述完全一致，且遵守公开引用规范（无本机绝对路径）。

### 4. 运行仓库质量门禁

```sh
pnpm format && pnpm check && pnpm build
```

预期结果：所有命令退出码为 `0`，`typecheck`、`lint`、`test:code`、`test:dist`（含 `tests/worktree-extension.test.ts` 与 `tests/sync-main.test.ts`）全部通过。
