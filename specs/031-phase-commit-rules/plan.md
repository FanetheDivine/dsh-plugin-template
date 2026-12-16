# Implementation Plan: 阶段提交规则与中途变更的产物协同

**Branch**: `feat/031-phase-commit-rules` | **Date**: 2026-12-17 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/031-phase-commit-rules/spec.md`

**Status**: Waived

## Open Decisions

- 无待确认决策

## Clarifications

### Session 2026-12-17

- [P-001] Q: 规则在文档与 skill 之间如何按单一归属切分？ -> A: `AGENTS.md` 负责全局提交边界、任务四级处置总则与流程门禁；各 `speckit-*` skill 负责自身执行时的具体动作；`docs/development.md` 负责命令表与本地补丁登记；文档间只放链接不互相复述。
- [P-002] Q: 哪些核心 skill 需要加本地补丁？ -> A: `speckit-plan`、`speckit-tasks`、`speckit-implement` 三处加最小化本地补丁并更新 `.specify/integrations/dsh.manifest.json`；`speckit-converge` 已有 append-only 约束无需改动；`speckit-intake` 为本地手写 skill 直接更新。
- [P-003] Q: `speckit-tasks` 如何区分已冻结阶段与待执行阶段？ -> A: 以 `tasks.md` 中已完成并已形成实施 commit 的阶段（全部任务 `[X]` 或已提交的既有阶段）作为冻结边界，只读保留；尚未提交的待执行阶段允许就地更新或替换，且所有新任务 ID 严格大于历史最大值。
- [P-004] Q: 本次变更如何执行自身提交？ -> A: 自本计划起严格执行新规：规划文档（plan、research、quickstart、tasks）形成独立规划 commit；随后 4 个实施阶段各形成 1 个实施 commit（包含对应 `[X]` 勾选）。
- [P-005] Q: `I-001` 重写 `speckit-intake/SKILL.md` 的英文枚举与 `AGENTS.md` 的章节结构如何设计？ -> A: `issues.md` 列名采用 `ID | Date | Phase | Observed | Expected | Classification | Route | Target | Status | Notes | Artifacts`；Classification 取 `Implementation Gap`、`Spec Mismatch`、`New Requirement`、`Out of Scope`、`Pending`；Status 取 `Open`、`Routed`、`Resolved`、`Waived`、`Withdrawn`；`AGENTS.md` 在 `# 开发流程` 下按步骤表、中途报告、提交规则、废弃或回退处置分节平铺，同步更新 `docs/development.md` 链接到 `#中途报告`。
- [P-006] Q: `I-002` 下沉门禁与精简 `AGENTS.md` 的具体落点是什么？ -> A: `AGENTS.md` 主流程表改为「步骤 | skill | 触发条件」，仅保留跨 skill 编排与 `speckit-analyze` 必做阈值；`Open` issue 门禁直接写入 `speckit-tasks/SKILL.md` 与 `speckit-worktree-finish`（同步改 `.specify/extensions/worktree/commands/speckit.worktree.finish.md` 和 `.dsh/skills/speckit-worktree-finish/SKILL.md`，保留 front matter）；`[P]` 子代理并行要求同步写入 `AGENTS.md` 与 `speckit-implement/SKILL.md`。
- [P-007] Q: `I-003` 进一步消除 `AGENTS.md` 复述后的最终归属是什么？ -> A: `AGENTS.md` 的 `# 开发流程` 只保留 `## 主流程`（末行无编号行收口 `speckit-intake`）、`## 关于 speckit-analyze 的说明`（3 次用户 issue 阈值）与 `## 提交规则`（全局 Git 规则）；已提交任务的废弃与回退分级处置补全到 `speckit-intake/SKILL.md`；未执行跳过、工作区撤销与 `[P]` 允许子代理并行归属 `speckit-implement/SKILL.md`；`docs/development.md` 锚点更新为 `#主流程`。
- [P-008] Q: `I-004` 移除 hook 机制时是否需要改 9 个核心 skill？ -> A: 不需要。9 个核心 skill 均内置「无 `.specify/extensions.yml` 时静默跳过」规则；只需删除 `.specify/extensions.yml`、移除 `extension.yml` 的 `hooks` 节、清理 worktree 命令/skill 的 hook 文案、在 `AGENTS.md` 与 `docs/development.md` 显式列出步骤 1 `speckit-worktree-create`。

## Review Record

- 2026-12-17 | Decision: Waived | Scope: current full document（用户批准完整规格时明确授权「后续自行实现即可」） | Open items: none | Risks: 受管核心 skill 本地补丁增至 4 个（specify、plan、tasks、implement），上游 Spec Kit 刷新时需对照 `docs/development.md` 登记表逐条复核并重应用
- 2026-12-17 | Decision: Waived | Scope: current full document（增量纳入 I-001 与 P-005，保留 Phase 1–4 冻结并追加 Phase 5） | Open items: none | Risks: `speckit-intake` 改为英文枚举后与旧中文 `issues.md` 格式不同，新 feature 统一按英文格式创建
- 2026-12-17 | Decision: Waived | Scope: current full document（增量纳入 I-002 与 P-006，保留 Phase 1–5 冻结并追加 Phase 6） | Open items: none | Risks: 同步更新 worktree 扩展源码与渲染后 skill 时须保持正文一致且保留 front matter
- 2026-12-17 | Decision: Waived | Scope: current full document（增量纳入 I-003 与 P-007，保留 Phase 1–6 冻结并追加 Phase 7） | Open items: none | Risks: 无新增风险
- 2026-12-17 | Decision: Waived | Scope: current full document（增量纳入 I-004 与 P-008，保留 Phase 1–7 冻结并追加 Phase 8） | Open items: none | Risks: 无新增风险；不增加受管核心 skill 补丁数量

## Summary

- 在 `AGENTS.md` 明确规划文档 commit（三处关键门禁节点）与实施阶段 commit（每阶段一个 commit，含本阶段 `[X]` 勾选）的分离规则、历史不可改写约束，以及任务废弃/回退的四级处置规则。
- 在 `speckit-plan`、`speckit-tasks`、`speckit-implement` 增加最小化本地补丁，使中途重跑 plan/tasks 冻结已提交阶段并仅更新待执行阶段，使 implement 同时过滤失效的追加任务与原始任务并按阶段提交。
- 在 `speckit-intake` 补齐受影响原始任务编号的落点要求与整阶段 `git revert --no-commit` 的留痕步骤。
- 在 `docs/development.md` 登记全部核心 skill 本地补丁，同步 `.specify/integrations/dsh.manifest.json` 的 SHA-256，更新 `CHANGELOG.md` 并通过 `pnpm format && pnpm check`。

## Technical Context

**Language/Version**: Markdown 与 JSON；仓库源码为 TypeScript 5 与 Node 24，本次变更不涉及运行时源码

**Primary Dependencies**: 无新增依赖；沿用 DSH 按目录加载 `.dsh/skills/<name>/SKILL.md` 与 Spec Kit 清单校验

**Storage**: 文件系统（仓库内文档、`specs/` 与 `.specify/integrations/dsh.manifest.json`）

**Testing**: `pnpm format && pnpm check`（宪章原则 IV）；纯文档与流程变更不新增测试文件，专项核验见 [quickstart.md](./quickstart.md)

**Target Platform**: DSH 会话及本模板的下游插件仓库

**Project Type**: DSH 插件模板，本次变更类别为「模板变更」

**Performance Goals**: N/A

**Constraints**: 文档单一归属（宪章原则 III）；公开引用（宪章原则 V）；修改核心 skill 须保留 front matter 并更新 `.specify/integrations/dsh.manifest.json` SHA-256

**Scale/Scope**: 4 个 skill（3 个核心受管 + 1 个本地手写）、3 个文档（`AGENTS.md`、`docs/development.md`、`CHANGELOG.md`）、1 个 manifest 文件

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 结果 | 依据 |
| --- | --- | --- |
| I 宿主依赖版本 | PASS | 不修改任何 `@deepseek-ai/*` 依赖与锁文件 |
| II 测试同步 | PASS | 纯文档与流程变更，不改动运行时源码；实现阶段运行 `pnpm format && pnpm check`，并通过 `quickstart.md` 核验 |
| III 文档结构 | PASS | 全局规则与门禁归 `AGENTS.md`，执行步骤归对应 `speckit-*` skill，命令表与补丁登记归 `docs/development.md`，文档间只放链接不互相复述；同步更新 `CHANGELOG.md` |
| IV 质量门禁 | PASS | 变更完成后运行 `pnpm format && pnpm check` |
| V 公开引用 | PASS | 全部新增与修改文档只引用仓库内相对路径或公网 URL |
| VI 前端 UI 风格 | PASS | 不涉及前端 UI 变更 |

复核（设计后）：6 条原则全部 PASS，无宪章偏离。

## Project Structure

### Documentation (this feature)

```text
specs/031-phase-commit-rules/
├── spec.md              # 已批准的完整规格
├── plan.md              # 本文件
├── research.md          # 现有流程缺口分析与补丁方案依据
├── quickstart.md        # 手工核验与门禁检查清单
├── tasks.md             # 分阶段实施任务
└── checklists/
    └── requirements.md  # 需求质量检查清单（12/12）
```

### Changed Files (repository root)

```text
AGENTS.md                                                        # 主流程表（含 speckit-intake 行）、analyze 说明与全局提交规则
.dsh/skills/speckit-plan/SKILL.md                                # 本地补丁：plan.md 已存在时就地增量更新
.dsh/skills/speckit-tasks/SKILL.md                               # 本地补丁：冻结已提交阶段、更新待执行阶段、Open issue 门禁
.dsh/skills/speckit-implement/SKILL.md                           # 本地补丁：过滤失效任务、工作区撤销、[P] 子代理并行与阶段提交
.dsh/skills/speckit-intake/SKILL.md                              # 英文重写：分类/状态枚举、原始任务落点与已提交任务回退规则
.specify/extensions.yml                                          # 删除：移除未在 DSH 生效的扩展钩子配置
.specify/extensions/worktree/extension.yml                       # 移除 hooks 声明
.specify/extensions/worktree/commands/speckit.worktree.create.md # 扩展源码：清理 before_specify hook 文案
.dsh/skills/speckit-worktree-create/SKILL.md                     # 渲染同步：清理 before_specify hook 文案
.specify/extensions/worktree/commands/speckit.worktree.finish.md # 扩展源码：Deliver 模式 Open issue 门禁与清理 hook 文案
.dsh/skills/speckit-worktree-finish/SKILL.md                     # 渲染同步：Deliver 模式 Open issue 门禁与清理 hook 文案
docs/development.md                                              # 流程表、锚点更新与核心 skill 本地补丁登记
.specify/integrations/dsh.manifest.json                          # 同步 plan/tasks/implement 的 SHA-256
CHANGELOG.md                                                     # 新增 Unreleased 条目
```

**Structure Decision**: 仅修改现有文档、skill 与 manifest，不新增源码目录、脚本或测试文件。

## Complexity Tracking

无。宪章无偏离。
