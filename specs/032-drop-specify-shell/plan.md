# Implementation Plan: 精简 `.specify/` 外壳，沉淀自有开发工作流

**Branch**: `refactor/032-drop-specify-shell` | **Date**: 2026-12-17 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/032-drop-specify-shell/spec.md`

**Status**: Waived

## Open Decisions

- 无待确认决策

## Clarifications

### Session 2026-12-17

用户授权自行推进 plan 至实现，以下实现决策按推荐方案执行：

- [P-001] Q: skill 如何定位 feature 目录？ -> A: 每个 skill 内联同一段步骤：读取 `git branch --show-current`，取最后一个 `/` 之后的部分，须匹配 `^[0-9]{3}-`，feature 目录为 `specs/<该部分>/`。不匹配时停止并指引执行 `speckit-worktree-create`。
- [P-002] Q: `create-worktree.sh` 用哪个文件判断 base ref 含工作流？ -> A: `.specify/scripts/create-worktree.sh`。脚本自身存在即说明 base ref 能创建 worktree。
- [P-003] Q: skill front matter 怎么写？ -> A: 删除 `compatibility` 行；`metadata` 统一为 `author: dsh-plugin-template` 与 `source: local`。
- [P-004] Q: `setup-plan.sh` 与 `setup-tasks.sh` 的副作用如何保留？ -> A: `speckit-plan` 在 `plan.md` 缺失时复制 `.specify/templates/plan-template.md`；`speckit-tasks` 直接读取 `.specify/templates/tasks-template.md`。spec、plan 缺失时停止并指引上一步。
- [P-005] Q: `docs/development.md` 的「核心 skill 本地补丁」清单如何处理？ -> A: 删除。skill 不再从上游刷新，行为只由 `SKILL.md` 自身描述。该节改为「维护 Spec Kit 流程」，只保留维护规则与各 skill 的职责链接。
- [P-006] Q: `speckit-implement` 删除 `after_implement` 钩子后如何指向收尾？ -> A: Completion Report 提示用户验收后执行 `/speckit-worktree-finish`。
- [P-007] Q: Phase 3 的 9 个 skill 如何执行？ -> A: 分给子代理并行修改，统一使用 P-001 与 P-003 的文本；主代理审查合并后的 diff。
- [P-008] Q: 中途 intake 的两条报告如何落地？ -> A: 追加 Phase 6：更新 `AGENTS.md`（intake 行、说明节、analyze 两条条件）、`speckit-intake` 描述、`docs/development.md` 流程表与 CHANGELOG，完成后把 I-001、I-002 标为 Resolved。

## Review Record

- 2026-12-17 | Decision: Waived | Scope: current full document | Open items: none | Risks: 计划未经逐项审查，P-001 至 P-007 由 Agent 按推荐方案决定；子代理并行修改 skill 可能出现措辞差异，靠主代理审查 diff 与 SC-002、SC-003 的搜索兜底

## Summary

- `.specify/` 用 `git mv` 打薄为 `constitution.md`、`worktree-config.yml`、`templates/`、`scripts/`，其余上游文件删除。
- `create-worktree.sh` 改配置路径与 base ref 校验文件；两个测试改用新路径。
- 12 个工作流 skill 删除 hook 样板与上游脚本调用，按当前分支定位 feature 目录，直接读取模板与宪章。
- `AGENTS.md` 主流程以 `speckit-worktree-create` 为步骤 1；`docs/` 与 CHANGELOG 同步新路径。

## Technical Context

**Language/Version**: Markdown、bash、TypeScript 5（仅测试）

**Primary Dependencies**: 无新增

**Storage**: 文件

**Testing**: vitest；`tests/worktree-extension.test.ts` 与 `tests/sync-main.test.ts` 覆盖脚本；`pnpm format && pnpm full-check`

**Target Platform**: DSH 会话；Windows Git Bash 与 Linux CI

**Project Type**: DSH 插件模板，本次只改流程资产、文档与测试

**Performance Goals**: N/A

**Constraints**: `src/` 不变；宪章 III 单一归属；宪章 V 公开引用

**Scale/Scope**: 约 20 个删除文件、13 个移动文件、12 个 skill、5 个文档、2 个测试

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 结果 | 依据 |
| --- | --- | --- |
| I 宿主依赖版本 | PASS | 不改依赖 |
| II 测试同步 | PASS | 脚本路径变化同步更新两个测试；行为断言不变 |
| III 文档结构 | PASS | 流程触发归 `AGENTS.md`，命令、维护与文件地图归 `docs/development.md`，步骤归 skill；删除 `development.md` 中复述 skill 行为的补丁清单 |
| IV 质量门禁 | PASS | 每阶段运行 `pnpm format && pnpm check`，收尾运行 `pnpm full-check` |
| V 公开引用 | PASS | 新路径均为仓库内相对路径 |
| VI 前端 UI 风格 | N/A | 不涉及前端 |

复核（设计后）：结论不变。

## Project Structure

### Documentation (this feature)

```text
specs/032-drop-specify-shell/
├── spec.md
├── plan.md
├── research.md
├── quickstart.md
├── tasks.md
└── checklists/requirements.md
```

### Changed Files (repository root)

```text
.specify/
├── constitution.md         # 原 memory/constitution.md
├── worktree-config.yml     # 原 extensions/worktree/worktree-config.yml
├── templates/              # 5 个产物模板，位置不变
└── scripts/                # 原 extensions/worktree/scripts/bash/*.sh
.dsh/skills/speckit-*/SKILL.md
AGENTS.md
docs/development.md
docs/how-it-works.md
docs/known-risks.md
docs/template-conversion.md
tests/worktree-extension.test.ts
tests/sync-main.test.ts
.gitignore
CHANGELOG.md
```

**Structure Decision**: 不新增目录层级；`data-model.md` 与 `contracts/` 不适用，脚本命令行接口不变。

## Complexity Tracking

无。宪章无偏离。
