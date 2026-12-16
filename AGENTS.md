# 项目说明

DSH 插件模板，用 TypeScript 开发，用 tsdown 构建，用 biome 检查代码质量，用 vitest 运行测试。

- 常用 pnpm 脚本：`dev`、`build`、`check`、`full-check`、`release`、`test:code`、`test:dist`、`lint`、`lint:fix`、`format`。
- 命令说明见 [development.md](./docs/development.md#命令)。

# 文档索引

- [README.md](./README.md)：插件简介与功能。
- [how-it-works.md](./docs/how-it-works.md)：插件的构造方式与运行流程。
- [known-risks.md](./docs/known-risks.md)：已知风险与宿主限制。
- [development.md](./docs/development.md)：本地开发、命令、测试、Spec Kit 命令一览、worktree 扩展维护与文件地图。
- [i18n.md](./docs/i18n.md)：插件元数据与前端字典的国际化规范。
- [template-conversion.md](./docs/template-conversion.md)：变更类别、模板变更要求与模板转化步骤。

# 模板说明

本仓库是 DSH 插件模板。

- 每个 spec 按 [template-conversion.md](./docs/template-conversion.md#变更类别) 声明变更类别。
- 把模板改造成插件前，先读 [template-conversion.md](./docs/template-conversion.md#模板转化)，按其中的顺序执行。

# 主工作区

主工作区指仓库根目录的检出，即 `git worktree list` 的第一项。

- 主工作区 MUST 位于 `main` 分支，并保持干净：`git status --porcelain` 输出为空。
- 状态不满足上述约束时，先恢复再继续：未提交变更存入 stash，其他分支切回 `main`，未推送的提交保存在临时分支。
- 在主工作区只运行 `git fetch`、`git pull` 与可恢复的操作。可恢复的操作指不丢失已提交内容与未提交变更的操作：
  - `git stash`
  - `git switch`
  - `git branch`
  - `git reset --hard`，只在目标提交已保存到临时分支时使用
  - `git worktree remove`
  - `git branch -D`
- 任何变更 MUST 在 worktree 中进行，文档、配置、spec 与代码同样适用。

# 开发流程

收到需求、缺陷或其他变更要求时，立刻加载 `speckit-specify` 并按下列步骤推进。

## 主流程

| 步骤 | skill | 要求 |
| --- | --- | --- |
| 1 | `speckit-specify` | 必做。生成规格草稿与待确认决策，随后进入 clarify |
| 2 | `speckit-clarify` | 必做。先探索代码库与文档，再按依赖分批确认全部需求；完整规格获得 `Approved` 或 `Waived` 后才能计划 |
| 3 | `speckit-plan` | 必做。核验规格门禁后完成技术探索并分批确认实现细节；Constitution Check 逐条通过且完整计划获得 `Approved` 或 `Waived` 后才能生成任务 |
| 4 | `speckit-tasks` | 必做。核验规格、计划、全部待确认决策及 `issues.md` 中的 `Open` issue；中途重跑时冻结已提交阶段，仅更新待执行阶段并递增任务 ID |
| 5 | `speckit-analyze` | 按需。检查跨产物一致性 |
| 6 | `speckit-implement` | 必做。复核门禁并读取 `issues.md`，跳过状态为 `Withdrawn` 或已改判为无需实现的任务并在报告中列出编号；出现新未决项时暂停受影响工作，返回对应访谈与审查 |
| 7 | `speckit-worktree-finish` | 用户验收或放弃后执行。收尾前核对 `issues.md`，所有 `Open` issue 须先解决或标记 `Waived` |

## 中途报告

流程途中收到缺陷、新需求或需求更正时，先执行 `speckit-intake` 记录到 `issues.md` 并判定去向。判定与记录细则见 [speckit-intake](./.dsh/skills/speckit-intake/SKILL.md)。

## 提交与实施

- 规划文档在三个门禁节点形成独立 commit，范围包含 `spec.md`、`plan.md`、`tasks.md`、`issues.md` 与设计产物：
  1. 完整规格获得 `Approved` 或 `Waived` 后提交一次。
  2. 完整计划获得 `Approved` 或 `Waived` 且 `tasks.md` 就绪后提交一次。
  3. 中途经 `speckit-intake` 更新文档后、恢复实施前提交一次。
- `tasks.md` 的每个实施阶段 MUST 对应一个 commit，包含本阶段产出与对应任务的 `[X]` 勾选。
- 阶段内标记 `[P]` 的任务可交给子代理并行。
- 已提交的规划与实施 commit 禁止使用 `git reset` 或交互式 rebase 抹除。

## 任务废弃与回退

| 任务状态 | 处置方式 |
| --- | --- |
| 未执行 | `speckit-implement` 按 `issues.md` 跳过并列出编号，`tasks.md` 保持原样 |
| 已改未提交 | 在工作区撤销改动，本阶段完成时仅产生一个实施 commit |
| 已提交且局部作废 | 经 `speckit-intake` 更新需求或走 `speckit-converge`，由后续新阶段的正向 commit 移除或回改 |
| 已提交且整阶段作废且无后续依赖 | 运行 `git revert --no-commit <sha>`，保留 `tasks.md` 原已完成阶段勾选与 `issues.md`、`spec.md` 记录后提交独立回退 commit，并在 `issues.md` 留痕 |

# 写作规范

适用于所有由 AI 产出的文档、注释、spec、plan、提交说明与回复。

- 简洁优先。只写必要信息，删除铺垫、重复和流水账。
- 用读者熟悉的词。沿用代码、宿主文档和业界的现有名称，不自造术语。
- 一句话只讲一件事。内容超过一行时拆成有序列表、无序列表或表格。
- 直接写结论。少用括号和破折号补充解释，需要补充时另起一句。
- 用肯定句描述应该怎样做。
- 禁用两类句式：
  - 堆叠否定，例如「A，不 B，不 C」。仅写A。
  - 「不是 A，而是 B」。直接写 B。
- 只描述当前状态，不写新旧对比或变更过程。
