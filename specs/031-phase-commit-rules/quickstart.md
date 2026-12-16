# Quickstart & Verification: 阶段提交规则与中途变更的产物协同

## 前置条件

在 `worktrees/031-phase-commit-rules` 目录执行检查。

## 1. 质量门禁

```sh
pnpm format && pnpm check
```

期望结果：退出码为 0，格式化、类型检查、biome lint 与源码测试全部通过。

## 2. Manifest SHA-256 核对

```sh
sha256sum .dsh/skills/speckit-plan/SKILL.md .dsh/skills/speckit-tasks/SKILL.md .dsh/skills/speckit-implement/SKILL.md
```

期望结果：三个输出哈希与 `.specify/integrations/dsh.manifest.json` 中对应条目的值逐字一致，且其他未修改 skill 哈希未变。

## 3. 跨文档一致性与单一归属核对

1. **AGENTS.md**：
   - 明确规划文档在三个门禁节点形成独立 commit。
   - 明确实施阶段每个阶段对应一个 commit（含本阶段 `[X]` 勾选），禁止 `git reset` 或交互式 rebase 抹除已提交历史。
   - 明确任务废弃/回退四级处置规则。
2. **核心与本地 skill**：
   - `speckit-plan/SKILL.md`：保留 front matter；含 `plan.md` 已存在时的就地增量更新约束。
   - `speckit-tasks/SKILL.md`：保留 front matter；含冻结已提交阶段、未执行旧阶段可更新/替换、任务 ID 单调递增及引用 issue 约束。
   - `speckit-implement/SKILL.md`：保留 front matter；含读取 `issues.md` 过滤失效追加/原始任务、未提交阶段撤销改动与阶段 commit 含 `[X]` 勾选约束。
   - `speckit-intake/SKILL.md`：含受影响原始任务编号落点要求与整阶段 `git revert --no-commit` 留痕要求。
3. **docs/development.md**：
   - Spec Kit 流程表与 `AGENTS.md` 一致。
   - 「维护 Spec Kit 核心流程」登记 `speckit-specify`、`speckit-plan`、`speckit-tasks`、`speckit-implement` 四处本地补丁。
4. **公开引用检查**：全部修改文件不含本机盘符或仓库外相对路径。

## 4. 本分支自身 commit 结构核对

```sh
git log --oneline origin/main..HEAD
```

期望结果：

- 2 个规划文档 commit（spec 审查通过一次；plan/tasks 就绪一次）。
- 4 个实施阶段 commit（Phase 1 至 Phase 4 各对应 1 个 commit，每个 commit 包含本阶段文件改动及 `tasks.md` 对应阶段的 `[X]` 勾选）。
