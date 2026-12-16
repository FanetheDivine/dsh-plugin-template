# Research: 前端 UI 遵循 DSH 原生风格约束

## R1 宪章原则 VI 正文

- Decision: 在 `.specify/memory/constitution.md` 的原则 V 之后新增原则 VI，版本号按 MINOR 规则由 `2.1.0` 升至 `2.2.0`，`Last Amended` 更新为 `2026-12-16`，并同步顶部 Sync Impact Report。正文如下：

  ```markdown
  ### VI. 前端 UI 风格

  涉及前端 UI 的变更 MUST 符合 DSH 原生视觉与交互风格：

  - 调整界面时 SHOULD 优先在 DSH 原有组件上进行微调。
  - 实现界面时 SHOULD 优先引用 DSH 自带的前端组件与 CSS，例如宿主平台模块提供的 `@deepseek-ai/dsh-client-ui-primitives`、`@deepseek-ai/dsh-client-schema-form` 及 `--dsw-*` 主题令牌。
  - 特殊场景无法复用 DSH 组件或需偏离本原则时，MUST 按 Governance 在 `plan.md` 的 Complexity Tracking 记录理由与风格对齐方式。

  理由：插件前端直接嵌入 DSH 界面，复用宿主组件与主题令牌能保持一致的视觉与交互体验，并自动跟随宿主明暗主题。
  ```

- Rationale:
  - 满足规格 FR-001 至 FR-006：风格要求采用 MUST，组件微调与 DSH 组件/CSS 复用采用 SHOULD 原则性指导，不设硬性禁止项，例外处理复用 Governance 的 Complexity Tracking。
  - 宿主平台模块名取自 `tsdown.config.ts` 的 `PLATFORM_MODULES`，令牌前缀 `--dsw-*` 与 `src/client/` 及 `@deepseek-ai/dsh-client-ui-primitives` 一致。
  - 写作风格遵循 `AGENTS.md` 写作规范与宪章原则 I 至 V 的行文结构。
- Alternatives considered:
  - 列出硬性禁止项（如禁止第三方 UI 库或硬编码色值）。规格 D-003 明确采用原则性指导，因此不列硬性禁止项。
  - 把完整规则写入 `docs/development.md`。规格 D-002 明确归属宪章原则 VI，以供 `/speckit-plan` 与 `/speckit-analyze` 逐条核对。

## R2 技术文档链接引用

- Decision:
  - `docs/development.md` 的 `## 前端构建` 小节末尾追加一行：`- 前端 UI 风格与组件复用约束见[宪章](../.specify/memory/constitution.md)原则 VI。`
  - `docs/development.md` 的 `## 前端 UI 链接` 保持原样。
  - `docs/how-it-works.md`、`AGENTS.md`、`README.md`、`docs/known-risks.md`、`docs/i18n.md`、`docs/template-conversion.md` 保持不变。
- Rationale:
  - 按用户决策 P-002 仅在 `docs/development.md` 添加链接引用。
  - 遵循宪章原则 III：技术文档之间仅放链接及一句话锚文本，不复述原则全文。
  - 与 `docs/development.md` 中引用原则 I、原则 II 的既有写法一致。
- Alternatives considered:
  - 同时在 `docs/how-it-works.md` 添加链接。按用户决策仅加在 `docs/development.md`。

## R3 示例代码与测试

- Decision:
  - `src/client/` 与 `tests/` 保持不变，不新增测试文件。
  - 验收时运行 `pnpm format && pnpm check`。
  - 按宪章原则 III 在 `CHANGELOG.md` 的 `Unreleased` 下记录本次宪章修订。
- Rationale:
  - 规格 D-004 明确仅修改约束与文档，不改动前端示例代码与测试。
  - 纯文档与宪章变更按 `docs/development.md` 通过 `pnpm format && pnpm check` 与 `quickstart.md` 人工验收。
