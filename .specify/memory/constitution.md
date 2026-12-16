<!--
Sync Impact Report
- Version change: 2.1.0 → 2.2.0
- Modified principles: 无
- Added sections:
  - VI. 前端 UI 风格：涉及前端 UI 的变更 MUST 符合 DSH 原生视觉与交互风格；SHOULD 优先在原有组件微调并优先引用 DSH 自带前端组件与 CSS；偏离时按 Governance 在 Complexity Tracking 记录理由与风格对齐方式
- Removed sections: 无
- Templates requiring updates: 无，plan、spec、tasks 模板在运行时读取本文件
- Follow-up TODOs: 无
-->

# dsh-plugin-template Constitution

## Core Principles

### I. 宿主依赖版本

全部 `@deepseek-ai/*` 依赖 MUST 以同版本 `@deepseek-ai/dsh` 为准：

- `@deepseek-ai/dsh-*` 依赖 MUST 锁定为同一个确切版本，版本号与对齐的 `@deepseek-ai/dsh` 相同。
- cordis 子包与其他 `@deepseek-ai/*` 依赖 MUST 使用该版本 `@deepseek-ai/dsh` 在 `dependencies` 中声明的版本。
- 每个 `@deepseek-ai/dsh-*` 依赖 MUST 以 `<包名>@<版本>` 列入 `pnpm-workspace.yaml` 的 `minimumReleaseAgeExclude`。

理由：插件与宿主共享同一份实例，版本错位会产生第二份实例或接口不匹配。`dsh-*` 处于 rc 阶段，未列入 `minimumReleaseAgeExclude` 时 `pnpm install` 失败。

### II. 测试同步（不可协商）

- 代码变更 MUST 同步新增或更新 `tests/`。
- 测试 MUST 验证真实行为，不复述默认值或文案。
- 单元测试 MUST 使用 `tests/helpers.ts` 的模拟 `ctx`。
- 发布内容 MUST 由 package-pack 测试回归：
  - 进包：`dist`、`cordis.patch.yml`、`README.md`。
  - 不进包：`src`、`tests`、`scripts`。
- 涉及宿主装载或真实对话链路的变更 SHOULD 在真实宿主上做端到端验证。
- `dsh` 版本变更后 MUST 提醒用户执行实机测试，并说明变更的版本号。

理由：插件运行在宿主内部，缺少测试的问题只会在用户环境出现。

### III. 文档结构

文档分为用户文档与技术文档，按读者归属内容：

| 文档 | 类别 | 读者 | 归属内容 |
| --- | --- | --- | --- |
| `README.md` | 用户文档 | 插件用户 | 简介、功能、使用建议 |
| `AGENTS.md` | 技术文档 | 每个会话的 Agent | 通用的信息和指令 |
| 本宪章 | 技术文档 | 执行 Spec Kit 流程的 Agent 与维护者 | 变更过程中必须遵循的硬约束 |
| `docs/` | 技术文档 | 开发者 | 工作机制、已知风险、开发说明 |
| 代码注释 | 技术文档 | 读代码的人 | 文件职责、函数与常量用途 |

引用规则：

- 技术文档中的每条信息 MUST 只有一个归属文档。
- 技术文档之间引用时 MUST 只放链接，禁止相互复述。
- 复述指完整重写另一文档已归属的规则或说明。以下不算复述：
  - 链接及其一句话锚文本。
  - `AGENTS.md` 文档索引中的条目说明。
  - 代码注释中与该代码相关的一句理由。
- `README.md` 不计入单一归属，可以复述技术文档的内容。

README 规则：

- 开头 MUST 依次包含插件名、npm 版本徽标与简介，随后是功能列表。
- npm 徽标 MUST 使用 shields.io 的版本徽标，链接到 npmjs.com 的包页。
- MUST 省略安装命令、配置表、工具表、实现细节与面向开发者的内容。
- 插件存在易混淆的功能或配置时，增加「使用建议」一节，内容限于该插件的具体功能。
- 指向仓库文件的链接 MUST 使用 GitHub 绝对 URL。

同步要求：

- 插件功能或使用建议变化 MUST 更新 `README.md`。
- 机制、风险、流程或文件结构变化 MUST 更新对应的归属文档。
- CHANGELOG MUST 按分支规则维护：
  - `main` 上每个 commit 都增加条目。
  - 其他分支在 push 或 merge 时增加。

注释规则：

- 文件顶部 MUST 用一两句话说明职责和关键导出。
- 函数与常量 MUST 用一句话说明用途。

理由：技术文档的每条信息只在一处维护，文档之间不会相互矛盾；README 面向插件用户，按用户需要组织内容。

### IV. 质量门禁

- 文件变更后 MUST 运行 `pnpm format && pnpm check`。
- 合并前 MUST 通过 `pnpm check`。

理由：`pnpm check` 与 CI 运行同一组检查，问题在提交前暴露。

### V. 公开引用

提交到 git 的全部跟踪文件 MUST 只引用公网 URL 或仓库内路径。范围包括代码、配置、文档、skill 与 `specs/`。

禁止：

- 本机绝对路径，例如盘符路径或用户主目录。
- 指向仓库外的相对路径。
- `package.json` 中指向仓库外的 `file:` 或 `link:` 依赖。
- 其他用户无权访问的 URL。

允许：

- 占位符路径，例如 `<repo>`、`file:///<repo>/dist/index.mjs`。
- 本地回环地址的运行时说明，例如 `http://127.0.0.1:<port>`。

理由：其他用户克隆仓库后，每个链接、路径与依赖都必须能在其环境中解析。

### VI. 前端 UI 风格

涉及前端 UI 的变更 MUST 符合 DSH 原生视觉与交互风格：

- 调整界面时 SHOULD 优先在 DSH 原有组件上进行微调。
- 实现界面时 SHOULD 优先引用 DSH 自带的前端组件与 CSS，例如宿主平台模块提供的 `@deepseek-ai/dsh-client-ui-primitives`、`@deepseek-ai/dsh-client-schema-form` 及 `--dsw-*` 主题令牌。
- 特殊场景无法复用 DSH 组件或需偏离本原则时，MUST 按 Governance 在 `plan.md` 的 Complexity Tracking 记录理由与风格对齐方式。

理由：插件前端直接嵌入 DSH 界面，复用宿主组件与主题令牌能保持一致的视觉与交互体验，并自动跟随宿主明暗主题。

## Governance

优先级从高到低：

1. 用户的明确要求。
2. 本宪章。
3. `AGENTS.md` 与其他文档。

冲突处理：

- 用户要求与本宪章、开发流程或其他项目要求冲突时，Agent MUST 先指出冲突的条款及影响，再按用户要求执行。
- Spec Kit 流程中偏离本宪章时，MUST 在 plan 的 Complexity Tracking 中记录：
  - 用户要求导致的偏离，理由注明「用户要求」。
  - 其他偏离写明理由，否则视为阻塞。
- 本宪章与其他文档冲突时以本宪章为准，并同步修正该文档。

修订：

- 修订通过 `/speckit-constitution` 进行，版本号按语义化规则递增：
  - MAJOR：删除或重新定义原则。
  - MINOR：新增原则或实质扩展。
  - PATCH：措辞澄清。
- `/speckit-plan` 的 Constitution Check 与 `/speckit-analyze` MUST 逐条核对本宪章。

**Version**: 2.2.0 | **Ratified**: 2026-11-17 | **Last Amended**: 2026-12-16
