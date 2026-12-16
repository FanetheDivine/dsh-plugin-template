# Feature Specification: 前端 UI 遵循 DSH 原生风格约束

**Feature Branch**: `docs/030-frontend-dsh-style`

**Created**: 2026-12-16

**Status**: Approved

**Input**: User description: "改一下本项目的约束，涉及到前端的ui都必须符合dsh原本的风格 尽量在原本的组件上进行微调、尽量引用dsh自带的前端组件或者css"

**变更类别**: 模板变更

## Open Decisions

无。

## Clarifications

### Session 2026-12-16

- [D-001] Q: 本次约束修订的变更类别是什么？ -> A: 模板变更。
- [D-002] Q: 前端 UI 风格约束应归属到哪个文档？ -> A: 在宪章（`.specify/memory/constitution.md`）新增原则 VI，版本号按 MINOR 规则由 `2.1.0` 升至 `2.2.0`；`docs/` 相关章节通过链接引用，遵循单一归属。
- [D-003] Q: 组件复用、微调与自定义 CSS 的约束边界应如何界定？ -> A: 涉及前端 UI 的变更 MUST 符合 DSH 原生风格；组件微调与复用以原则性指导（SHOULD）表述，尽量在原有组件上微调，尽量引用 DSH 自带的前端组件与 CSS，不设硬性禁止项。
- [D-004] Q: 是否同步改造模板现有前端示例以符合新约束？ -> A: 仅修改约束与相关文档，保持 `src/client/` 现有示例与测试不变。
- [D-005] Q: 遇到 DSH 未提供对应组件的特殊 UI 场景时，如何处理例外？ -> A: 沿用宪章 Governance 的偏离流程，在 `plan.md` 的 Complexity Tracking 中记录原因与风格对齐方式。

## Review Record

- 2026-12-16 | Decision: Approved | Scope: current full document | Open items: none | Risks: 现有 src/client/demo-dock.tsx 暂保持原生 button；SHOULD 条款依赖规划与评审人工核对，无自动 lint 校验

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 开发者与 Agent 按宪章设计插件前端 UI (Priority: P1)

开发者或 Agent 为插件新增或修改前端界面时，按宪章原则 VI 保持 DSH 原生风格，优先在原有组件上微调并引用 DSH 自带的前端组件与 CSS。

**Why this priority**: 前端界面直接嵌入 DSH 宿主，保持原生风格是插件体验一致性的核心。

**Independent Test**: 阅读 `.specify/memory/constitution.md` 原则 VI，能够确认风格要求为 MUST，组件微调与 DSH 组件/CSS 复用为 SHOULD，并清楚例外处理入口。

**Acceptance Scenarios**:

1. **Given** 开发者准备实现新的前端界面元素，**When** 查阅宪章原则 VI，**Then** 明确界面 MUST 符合 DSH 原生风格。
2. **Given** DSH 自带组件或样式已覆盖基础形态，**When** 开发者按宪章原则 VI 实现前端 UI，**Then** 尽量在原有组件上进行微调，并尽量引用 DSH 自带的前端组件或 CSS。

---

### User Story 2 - Spec Kit 流程逐条核对前端 UI 原则 (Priority: P1)

执行 `/speckit-plan` 与 `/speckit-analyze` 时，流程对照宪章原则 VI 核对涉及前端 UI 的设计方案；需要偏离时通过 Complexity Tracking 留痕。

**Why this priority**: 原则进入宪章后，规划与分析门禁会自动覆盖全部前端变更。

**Independent Test**: 对照 `.specify/memory/constitution.md` 原则 VI 与 Governance，能确认 Constitution Check 的核对项与偏离登记规则。

**Acceptance Scenarios**:

1. **Given** 某个变更计划包含前端 UI 改动，**When** 执行 Constitution Check，**Then** 计划逐条核对原则 VI，确认风格对齐与 DSH 组件/CSS 复用方案。
2. **Given** 某个特殊前端场景无法复用 DSH 组件，**When** 编写计划，**Then** 在 `plan.md` 的 Complexity Tracking 中记录理由与风格对齐方式。

---

### User Story 3 - 技术文档保持单一归属与链接引用 (Priority: P2)

维护者查阅 `docs/` 下的前端相关文档时，通过链接跳转到宪章原则 VI，同一约束只在宪章维护。

**Why this priority**: 遵循宪章原则 III，避免前端 UI 约束在宪章与开发者文档之间产生多份复述。

**Independent Test**: 检索 `.specify/memory/constitution.md` 与 `docs/`，确认前端 UI 风格原则仅归属宪章，`docs/` 中只放链接引用。

**Acceptance Scenarios**:

1. **Given** 维护者查阅 `docs/how-it-works.md` 的前端样式说明，**When** 需要了解前端 UI 风格约束，**Then** 通过链接跳转到宪章原则 VI。

### Edge Cases

- 明暗主题切换：引用 DSH 自带组件与 `--dsw-*` 主题令牌时，界面随宿主明暗主题自动切换。
- 宿主缺少对应组件：尽量在现有组件上组合微调；确需自建或偏离时，在 `plan.md` 的 Complexity Tracking 中记录理由与风格对齐方式。
- 非前端变更：在 Constitution Check 中将原则 VI 标记为不适用。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `.specify/memory/constitution.md` MUST 新增原则 VI（前端 UI 风格）。
- **FR-002**: 原则 VI MUST 声明：所有涉及前端 UI 的变更 MUST 符合 DSH 原生风格。
- **FR-003**: 原则 VI MUST 以原则性指导（SHOULD）声明：尽量在原有组件上进行微调，尽量引用 DSH 自带的前端组件与 CSS（含平台提供的 UI 组件包与 `--dsw-*` 主题令牌）。
- **FR-004**: 原则 VI MUST 保持原则性指导定位，列出清晰理由，避免设置硬性禁止项。
- **FR-005**: 原则 VI MUST 说明：当特殊场景无法复用 DSH 组件或需偏离本原则时，按宪章 Governance 在 `plan.md` 的 Complexity Tracking 记录理由与风格对齐方式。
- **FR-006**: 宪章修订 MUST 将版本号按 MINOR 规则由 `2.1.0` 递增至 `2.2.0`，更新 `Last Amended` 日期，并同步顶部 Sync Impact Report。
- **FR-007**: 相关技术文档（`docs/` 前端相关章节）MUST 遵守宪章原则 III，仅通过链接引用原则 VI，禁止复述原则全文。
- **FR-008**: 本次变更 MUST 仅修改约束与相关文档，保持 `src/client/` 现有示例代码与测试不变。
- **FR-009**: 变更完成后 MUST 通过仓库质量门禁 `pnpm format && pnpm check`。

### Key Entities

- **宪章原则 VI**：`.specify/memory/constitution.md` 中关于前端 UI 遵循 DSH 原生风格的约束条款。
- **DSH 平台前端资源**：宿主通过平台模块表提供的 UI 组件包（如 `@deepseek-ai/dsh-client-ui-primitives`、`@deepseek-ai/dsh-client-schema-form`、`@deepseek-ai/dsh-client-ui-attachment`）及宿主提供的 CSS 与 `--dsw-*` 主题令牌。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `.specify/memory/constitution.md` 包含原则 VI，明确 MUST 符合 DSH 原生风格、SHOULD 尽量在原有组件上微调并引用 DSH 自带组件与 CSS，以及 Complexity Tracking 例外说明。
- **SC-002**: 宪章版本号为 `2.2.0`，`Last Amended` 与 Sync Impact Report 均已同步。
- **SC-003**: `docs/` 中涉及前端样式的章节通过链接指向宪章原则 VI，与宪章之间无规则复述。
- **SC-004**: `src/client/` 与 `tests/` 文件无变动。
- **SC-005**: `pnpm format && pnpm check` 执行通过。

## Assumptions

- 宪章 Governance 规定新增原则属于 MINOR 版本递增（`2.1.0` → `2.2.0`），并由 `/speckit-plan` 的 Constitution Check 与 `/speckit-analyze` 逐条核对。
- `docs/development.md` 中的「前端 UI 链接」规范针对 Desktop 链接行为，保留在原位置。
- `src/client/demo-dock.tsx` 保持当前实现，如需同步改用官方 `Button` 可在后续单独需求中处理。
