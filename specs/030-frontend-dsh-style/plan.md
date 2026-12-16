# Implementation Plan: 前端 UI 遵循 DSH 原生风格约束

**Branch**: `docs/030-frontend-dsh-style` | **Date**: 2026-12-16 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `specs/030-frontend-dsh-style/spec.md`

**Status**: Approved

**变更类别**: 模板变更

## Open Decisions

无。

## Clarifications

### Session 2026-12-16

- 规格阶段的决策见 [spec.md](./spec.md#clarifications)。
- [P-001] Q: 宪章原则 VI 正文是否采用 `research.md` R1 的草稿？ -> A: 采用。
- [P-002] Q: 技术文档链接引用采用哪种范围？ -> A: 仅在 `docs/development.md` 的「前端构建」小节末尾加一句指向宪章原则 VI 的链接。

## Review Record

- 2026-12-16 | Decision: Approved | Scope: current full document | Open items: none | Risks: SHOULD 条款依赖规划与评审人工核对，无自动 lint 校验；`src/client/demo-dock.tsx` 维持原生 button 现状

## Summary

- 在 `.specify/memory/constitution.md` 新增原则 `VI. 前端 UI 风格`：
  - 涉及前端 UI 的变更 MUST 符合 DSH 原生视觉与交互风格。
  - 调整与实现界面时 SHOULD 优先在 DSH 原有组件上微调，优先引用 DSH 自带前端组件与 CSS（含平台模块组件包与 `--dsw-*` 主题令牌）。
  - 无法复用或需偏离时，按 Governance 在 `plan.md` 的 Complexity Tracking 记录理由与风格对齐方式。
- 宪章版本号由 `2.1.0` 递增至 `2.2.0`，更新 `Last Amended` 与 Sync Impact Report。
- 在 `docs/development.md` 的「前端构建」小节添加指向宪章原则 VI 的单行链接，不复述条文。
- `CHANGELOG.md` 的 `Unreleased` 下补充本次修订条目。

## Technical Context

**Language/Version**: Markdown

**Primary Dependencies**: 无

**Storage**: N/A

**Testing**: `pnpm format && pnpm check`；按 `quickstart.md` 逐项人工核对

**Target Platform**: DSH 插件模板仓库与 Spec Kit 工作流

**Project Type**: DSH 插件模板

**Performance Goals**: N/A

**Constraints**:

- 遵守宪章原则 III 单一归属规则，技术文档间仅放链接不复述。
- 遵守宪章原则 V 公开引用规则，仅使用仓库内相对路径。
- 遵循 `AGENTS.md` 写作规范。
- 保持 `src/client/` 与 `tests/` 不变。

**Scale/Scope**: 3 份 Markdown 文档（`.specify/memory/constitution.md`、`docs/development.md`、`CHANGELOG.md`）

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

按宪章 2.1.0 逐条核对：

| 原则 | 结论 | 说明 |
| --- | --- | --- |
| I 宿主依赖版本 | 通过 | 不改依赖与锁文件 |
| II 测试同步 | 通过 | 无代码变更；不新增测试；无 `dsh` 版本变更 |
| III 文档结构 | 通过 | 前端 UI 风格约束唯一归属宪章原则 VI；`docs/` 仅放链接引用；`CHANGELOG.md` 同步记录 |
| IV 质量门禁 | 通过 | 实施阶段运行 `pnpm format && pnpm check` |
| V 公开引用 | 通过 | 仅使用仓库内相对路径 |
| Governance | 通过 | 修订遵循 `/speckit-constitution` 语义化版本规则，新增原则按 MINOR 由 `2.1.0` 升至 `2.2.0` |

Phase 1 设计后复核：草稿见 [research.md](./research.md)，结论不变。

## Project Structure

### Documentation (this feature)

```text
specs/030-frontend-dsh-style/
├── spec.md
├── plan.md
├── research.md
├── quickstart.md
├── checklists/
│   └── requirements.md
└── tasks.md             # 由 /speckit-tasks 生成
```

纯文档与宪章修订，无数据模型与外部接口，不生成 `data-model.md` 与 `contracts/`。

### Source Code (repository root)

```text
.specify/memory/constitution.md    # 新增原则 VI、版本号 2.2.0 与 Sync Impact Report
docs/development.md                # 「前端构建」小节增加指向宪章原则 VI 的链接
CHANGELOG.md                       # Unreleased 记录宪章 v2.2.0 修订
```

**Structure Decision**: 仅修订上述 3 份文档，`src/`、`tests/` 与构建配置保持不变。

## Complexity Tracking

无偏离。
