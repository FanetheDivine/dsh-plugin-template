# Implementation Plan: 对齐官方 Spec Kit 主流程与轻量化 Issue 分流

**Branch**: `refactor/034-align-official-speckit` | **Date**: 2026-12-20 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/034-align-official-speckit/spec.md`

**Status**: Approved

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Open Decisions

None.

## Clarifications

### Session 2026-12-20

无新增实现决策；所有技术边界已在规格澄清与研究阶段确定。

## Review Record

- 2026-12-20 | Decision: Approved | Scope: current full document | Open items: none | Risks: none

## Summary

将本仓库的 5 个 `.specify/templates/` 模板与 9 个 `.dsh/skills/speckit-*` 核心 skill 完整对齐至官方 Spec Kit `1.5.2.dev0`（`ef49c03`），同时保留去 CLI 外壳、去 hooks 与按 git 分支定位的本地架构；把人工检查点收敛为两处（`speckit-clarify` 完成后与 `speckit-implement` 完成后）；将 `speckit-intake` 精简为纯记录与分流 skill 并从其余 11 个 skill 中彻底解耦；同步更新 `AGENTS.md` 与 `docs/development.md`。

## Technical Context

**Language/Version**: Markdown / Shell（仓库运行环境 Node.js >= 24.9、pnpm 11）

**Primary Dependencies**: 无新增依赖；对齐上游 `github/spec-kit` `ef49c03`（`v1.5.2.dev0`）文档与模板

**Storage**: 仓库内 Markdown 文件（`.specify/templates/`、`.dsh/skills/`、`AGENTS.md`、`docs/development.md`）

**Testing**: `pnpm format && pnpm check && pnpm build`（biome、tsc、vitest `code` 与 `dist` 项目），辅以 `quickstart.md` 中的文本 diff 与零残留校验

**Target Platform**: DeepSeek Harness（DSH）skills 运行环境（`.dsh/skills/<name>/SKILL.md`）

**Project Type**: DSH 插件模板（模板变更：开发流程与文档）

**Performance Goals**: N/A（纯流程与文档变更）

**Constraints**: 保留去 CLI 外壳与去 hooks 的本地形态；不修改 `.specify/constitution.md`、`.specify/scripts/`、`src/` 与 `tests/`；遵守公开引用规范与文档单一归属规则

**Scale/Scope**: 修改 2 个模板、9 个核心 skill、1 个轻量 `speckit-intake` skill、1 个 `speckit-worktree-finish` skill 以及 2 份文档（共 15 个文件）

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 检查结果 | 说明 |
| --- | --- | --- |
| I. 宿主依赖版本 | PASS | 不涉及任何依赖变更 |
| II. 测试同步 | PASS | 纯文档与流程变更，不改动 `src/` 与 `.specify/scripts/`；专项验收见 `quickstart.md`，运行 `pnpm check` 与 `pnpm build` 回归全部现有测试 |
| III. 文档结构 | PASS | 同步更新 `AGENTS.md` 与 `docs/development.md`，遵循单一归属不相互复述；交付前更新 `CHANGELOG.md` |
| IV. 质量门禁 | PASS | 变更完成后运行 `pnpm format && pnpm check && pnpm build` |
| V. 公开引用 | PASS | 全部文件仅含仓库内相对路径与公网 URL，无本机绝对路径 |
| VI. 前端 UI 风格 | PASS (N/A) | 不涉及前端 UI |

Phase 1 设计后复核：上述 6 条原则全部通过，无偏离项。

## Project Structure

### Documentation (this feature)

```text
specs/034-align-official-speckit/
├── plan.md              # 本文件
├── research.md          # Phase 0 上游对齐与本地化适配规则
├── quickstart.md        # Phase 1 专项验收步骤
├── checklists/
│   └── requirements.md  # 规格质量检查清单
└── tasks.md             # Phase 2 任务清单（由 /speckit-tasks 生成）
```

### Source Code (repository root)

```text
.specify/
├── constitution.md                       # 保持不变（v2.2.0）
├── scripts/                              # 保持不变
└── templates/
    ├── checklist-template.md             # 核对一致（无改动）
    ├── constitution-template.md          # 核对一致（无改动）
    ├── plan-template.md                  # 回归官方 1.5.2.dev0（[spec.md](./spec.md)）
    ├── spec-template.md                  # 回归官方 1.5.2.dev0（移除自定义审查区块）
    └── tasks-template.md                 # 核对一致（无改动）

.dsh/skills/
├── speckit-specify/SKILL.md              # 回归官方 1.5.2.dev0 + 本地分支定位
├── speckit-clarify/SKILL.md              # 回归官方 1.5.2.dev0 + 本地分支定位 + 末尾检查点提示
├── speckit-plan/SKILL.md                 # 回归官方 1.5.2.dev0 + 本地分支定位
├── speckit-tasks/SKILL.md                # 回归官方 1.5.2.dev0（含 #5458 字段引用）+ 本地分支定位
├── speckit-analyze/SKILL.md              # 回归官方 1.5.2.dev0（含 #5458 约束漂移检测）+ 本地分支定位
├── speckit-implement/SKILL.md            # 回归官方 1.5.2.dev0 + 本地分支定位 + 收尾衔接
├── speckit-checklist/SKILL.md            # 核对并同步官方 1.5.2.dev0（含 #5785）+ 本地分支定位
├── speckit-constitution/SKILL.md         # 核对与官方 1.5.2.dev0 + 本地路径一致
├── speckit-converge/SKILL.md             # 核对与官方 1.5.2.dev0 + 本地分支定位一致
├── speckit-intake/SKILL.md               # 精简为纯记录（7 列 4 状态）与分流 skill
├── speckit-worktree-create/SKILL.md      # 保持不变
└── speckit-worktree-finish/SKILL.md      # 移除 issues.md 前置检查

AGENTS.md                                 # 更新主流程、两处检查点、交互习惯、轻量 intake 与提交规则
docs/development.md                       # 同步 Spec Kit 命令表、维护说明与文件地图
```

**Structure Decision**: 沿用仓库既有的 `.specify/` 与 `.dsh/skills/` 扁平布局，仅修改涉及流程与模板的既有文件，不新增任何脚本或目录。

## Complexity Tracking

无宪章偏离项。
