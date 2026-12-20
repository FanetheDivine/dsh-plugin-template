# Implementation Plan: Spec Kit Skill 护栏补齐与研究产物约定

**Branch**: `refactor/037-skill-guardrails` | **Date**: 2026-12-20 | **Spec**: [spec.md](./spec.md)

## Summary

补齐 `1b35c59` 精简后缺失的 Spec Kit skill 护栏与产物约定：在 8 个依赖特性分支的 skill 中恢复分支格式校验与前置产物缺失中止条件；在 `speckit-worktree-finish` 中恢复主工作区拦截、deliver 模式禁止强删约束，以及交付重启回第 2 步时第 5 步复用已有 PR 避免重复 `gh pr create`；在 `speckit-implement` 中显式读取 `spec.md`、提醒每阶段按 `AGENTS.md` 提交并禁止提交环境变量与密钥等敏感凭证；在 `speckit-specify` 与 `speckit-plan` 中要求外部缓存遵守宪章原则 V；新增 `.specify/templates/research-template.md` 统一两阶段 `research.md` 结构，并同步 `docs/development.md` 与 `CHANGELOG.md`。

## Technical Context

**Language/Version**: Markdown（Skill 指令、模板与开发者文档）；验证工具链为 Node.js >= 24.9 / TypeScript / pnpm / Vitest / Biome

**Primary Dependencies**: 无新增运行时或开发依赖

**Storage**: N/A（仓库内静态 Markdown 产物）

**Testing**: `pnpm format && pnpm run full-check`（遵循宪章原则 II，不为提示词与模板静态文本新增单元测试；仅回归现有插件单测、依赖锁定与打包边界）

**Target Platform**: 跨平台（Git Bash on Windows / Linux / macOS 的 DSH Agent 运行环境）

**Project Type**: DSH 插件模板（Spec Kit 流程配置与文档）

**Performance Goals**: 保持各 skill 精简定位，每个修改后的 `SKILL.md` 行数增幅不超过 10 行

**Constraints**: 严格遵守 `.specify/constitution.md` 原则 II、III、IV、V 与 `AGENTS.md` 写作规范

**Scale/Scope**: 8 个 `.dsh/skills/speckit-*/SKILL.md`、1 个新增模板 `.specify/templates/research-template.md`、`docs/development.md` 与 `CHANGELOG.md`

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 检查项 | 结论 |
| --- | --- | --- |
| I. 宿主依赖版本 | 未修改 `package.json`、`pnpm-workspace.yaml` 或锁文件 | PASS |
| II. 测试原则 | 未修改 `src/` 插件逻辑、前端 UI 或工作流脚本；按原则 II 禁止为提示词与静态模板编写测试；交付前运行 `pnpm format && pnpm run full-check` 回归插件单测与 `package-pack` 排除规则（`.dsh/`、`.specify/` 均不进包）；无需隔离实机测试 | PASS |
| III. 文档结构 | `research.md` 结构归属 `.specify/templates/research-template.md`，提交规则引用 `AGENTS.md`，公开引用约束引用 `.specify/constitution.md`，同步更新 `docs/development.md` 与 `CHANGELOG.md` | PASS |
| IV. 质量门禁 | 交付前通过 `pnpm format && pnpm run full-check` | PASS |
| V. 公开引用 | 所有改动文件仅含仓库内相对路径或公开引用，且本次变更在 `speckit-specify` / `speckit-plan` 中强化原则 V 执行 | PASS |
| VI. 前端 UI 风格 | 不涉及前端 UI | PASS |
| VII. 脚本输出克制 | 不新增或修改任何 shell / Node 脚本 | PASS |

Post-Design Re-check：Phase 1 设计产物均符合上述全部条款，无偏离项。

## Project Structure

### Documentation (this feature)

```text
specs/037-skill-guardrails/
├── spec.md              # Feature specification (/speckit-specify)
├── research.md          # Exploration & technical research (/speckit-specify, /speckit-plan)
├── issues.md            # Mid-flow issue log (I-001)
├── plan.md              # This file (/speckit-plan command output)
├── quickstart.md        # Validation checklist (/speckit-plan command output)
└── tasks.md             # Task breakdown (/speckit-tasks command)
```

### Source Code (repository root)

```text
.dsh/skills/
├── speckit-specify/SKILL.md          # 分支校验、读取 research-template.md、外部缓存原则 V 约束
├── speckit-plan/SKILL.md             # 分支与 spec.md 校验、沿用 research-template.md、外部缓存原则 V 约束
├── speckit-tasks/SKILL.md            # 分支与 spec.md/plan.md 校验
├── speckit-analyze/SKILL.md          # 分支与 spec.md/plan.md/tasks.md 校验
├── speckit-implement/SKILL.md        # 分支与前置产物校验、补读 spec.md、阶段 commit、禁止提交环境变量与密钥
├── speckit-converge/SKILL.md         # 分支与 spec.md/plan.md/tasks.md 校验
├── speckit-intake/SKILL.md           # 分支校验
└── speckit-worktree-finish/SKILL.md  # 主工作区与分支校验、deliver 模式禁止强删

.specify/templates/
└── research-template.md              # 新增：research.md 统一结构模板

docs/
└── development.md                    # 同步维护 Spec Kit 流程说明（引用 research-template.md 与护栏要点）

AGENTS.md                             # 提交规则限定为产生文件变更的步骤结束后 MUST commit
CHANGELOG.md                          # Unreleased 新增本次变更条目
```

**Structure Decision**: 复用仓库既有 `.dsh/skills/speckit-*/` 与 `.specify/templates/` 布局，新增 `.specify/templates/research-template.md` 作为两阶段研究产物的单一模板源；不涉及数据模型（`data-model.md`）或外部接口契约（`contracts/`），故省略这两个可选产物。

## Complexity Tracking

无宪章偏离项，无需填写。
