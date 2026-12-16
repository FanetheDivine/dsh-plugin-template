# Implementation Plan: 流程途中的报告接收与分流

**Branch**: `feat/028-midflow-intake` | **Date**: 2026-12-16 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/028-midflow-intake/spec.md`

**Status**: Approved

## Open Decisions

- 无待确认决策

## Clarifications

### Session 2026-12-16

- [P-001] Q: `issues.md` 的条目形态？ -> A: 表格，一条一行，含备注列。
- [P-002] Q: `issues.md` 何时创建？ -> A: 首次出现 issue 时创建。
- [P-003] Q: 两处门禁写在哪里？ -> A: 只写 `AGENTS.md` 开发流程表的执行条件列，不改 `speckit-tasks` 与 `speckit-worktree-finish` 的正文。
- [P-004] Q: `speckit-specify` 的本地补丁范围？ -> A: 只加「`spec.md` 已存在则就地更新并保留未涉及章节」一条分支。

## Review Record

- 2026-12-16 | Decision: Approved | Scope: current full document | Open items: none | Risks: 已知分析发现 U1（数据模型未写拆分规则，由 skill 步骤覆盖）与 U2（implement 过滤的落点将在任务里点名 `AGENTS.md` 第 6 步）

## Summary

- 新增本地 skill `speckit-intake`：把用户提出的缺陷与新需求记为 `specs/<NNN>-<name>/issues.md` 中的 issue，判定后分流。
- 误判与撤回：issue 原地改判或标为已撤回，备注留痕；已追加的任务由 implement 按最终状态跳过，`tasks.md` 不改；已改的 spec 由用户选择保留或回退。
- 判定与去向：实现不符合 spec → `speckit-converge`；spec 不符合预期 → `speckit-specify` 就地改当前 spec；spec 未提及 → 需求新增 → `speckit-specify` 追加需求；与当前 feature 无关 → 范围外，由用户排期。
- `speckit-specify` 增加就地更新分支，避免覆盖已有规格。
- 门禁：`speckit-tasks` 生成任务前与收尾前核对待处理 issue。
- 文档分工：`AGENTS.md` 放触发与门禁，`docs/development.md` 放命令与产物，skill 放步骤与格式。

## Technical Context

**Language/Version**: Markdown；仓库源码为 TypeScript 5 与 Node 24，本次改动不涉及源码

**Primary Dependencies**: 无新增。依赖 DSH 按目录加载 skill（`.dsh/skills/<name>/SKILL.md`）与 Spec Kit 脚本

**Storage**: 文件。`specs/<NNN>-<name>/issues.md`

**Testing**: `pnpm format && pnpm check`（宪章 IV）。纯文档与流程变更，不新增测试文件

**Target Platform**: DSH 会话，以及使用本模板的下游仓库

**Project Type**: DSH 插件模板，本次只改文档与 skill

**Performance Goals**: N/A

**Constraints**: 文档单一归属（宪章 III）；公开引用（宪章 V）；核心 skill 改动同步 `.specify/integrations/dsh.manifest.json` 的 SHA-256

**Scale/Scope**: 1 个新 skill、1 个核心 skill 补丁、3 个文档、1 条 CHANGELOG 条目

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 结果 | 依据 |
| --- | --- | --- |
| I 宿主依赖版本 | PASS | 不改 `@deepseek-ai/*` 依赖 |
| II 测试同步 | PASS | 纯文档流程变更，不涉及代码；实现阶段运行 `pnpm format && pnpm check` |
| III 文档结构 | PASS | 触发与门禁归 `AGENTS.md`，命令与产物归 `docs/development.md`，步骤与格式归 skill；文档间只放链接 |
| IV 质量门禁 | PASS | 提交前运行 `pnpm format && pnpm check` |
| V 公开引用 | PASS | 新增文档只引用仓库内相对路径与公网 URL |

复核（设计后）：结论不变。设计不新增依赖、不改源码、不加测试文件。

## Project Structure

### Documentation (this feature)

```text
specs/028-midflow-intake/
├── spec.md              # 已完成并批准
├── plan.md              # 本文件
├── research.md          # 关键判断与依据
├── data-model.md        # issue 字段、枚举与状态转换
├── quickstart.md        # 手工验收场景
└── checklists/requirements.md
```

### Changed Files (repository root)

```text
AGENTS.md                                   # 触发小节与两处门禁条件
docs/development.md                         # 命令与产物表、维护说明
.dsh/skills/speckit-intake/SKILL.md          # 新增：记录、判定、分流
.dsh/skills/speckit-specify/SKILL.md         # 就地更新分支
.specify/integrations/dsh.manifest.json      # 更新 specify 的 SHA-256
CHANGELOG.md                                # 新增条目
```

**Structure Decision**: 只改文档与 skill，不新增源码目录与测试文件。验收靠 `quickstart.md` 的手工场景与质量门禁。

## Complexity Tracking

无。宪章无偏离。
