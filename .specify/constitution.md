# dsh-plugin-template Constitution

## Core Principles

### I. 宿主依赖版本

全部 `@deepseek-ai/*` 依赖 MUST 以同版本 `@deepseek-ai/dsh` 为准：

- `package.json` 的 `dependencies`、`devDependencies` 与 `optionalDependencies` 中，`@deepseek-ai/dsh-*` 依赖 MUST 锁定为同一个确切版本，与对齐的 `@deepseek-ai/dsh` 相同。
- 声明 `peerDependencies` 时，`@deepseek-ai/dsh-*` 依赖 MUST 使用 `>=<锁定版本>`。
- cordis 子包与其他 `@deepseek-ai/*` 依赖 MUST 与该版本 `@deepseek-ai/dsh` 的 `dependencies` 一致。
- 每个 `@deepseek-ai/dsh-*` 依赖 MUST 以 `<包名>@<版本>` 列入 `pnpm-workspace.yaml` 的 `minimumReleaseAgeExclude`。

理由：插件与宿主共享实例，版本一致才能匹配接口。`dsh-*` 处于 rc 阶段，列入 `minimumReleaseAgeExclude` 后 `pnpm install` 才能通过。

### II. 测试原则

范围：

- 代码变更 MUST 同步维护对应测试。
- 测试范围限于插件自身行为、`package-pack` 与 `dependency-versions`。
- 禁止测试 `README.md`、仓库或工作流 shell 脚本、静态文案、标点风格、CSS 源码字面值、提示词与配置默认值原文及历史已删功能名。

单元测试：

- `pnpm test:code` MUST 在纯 Node 环境下针对插件后端与前端纯逻辑函数编写。
- 用例 MUST 验证正常输出与边界处理，覆盖空值、非法输入、极值、冲突、重复调用与错误分支。
- 核心逻辑出错时，对应测试 MUST 失败。
- 禁止编写假 DOM、`renderToStaticMarkup` 静态 HTML 断言、假 HTTP 路由胶水、自指断言与测 mock 自身的用例。

确定性：

- 单元测试 MUST 脱离宿主机环境确定性运行。
- 外部能力通过显式依赖注入或隔离临时目录驱动。
- 并发与定时逻辑使用显式异步栅栏或假时钟控制。
- 每条用例结束后 MUST 还原临时文件与全局状态。
- 禁止探测本机软件、按系统或权限静默跳过断言、使用真实短延时控制时序。

实机验证：

- 涉及前端 UI、用户交互、DOM、宿主装载或前后端 HTTP 通信的变更，MUST 执行隔离实机测试。
- 流程见 [real-device-test](../.dsh/skills/real-device-test/SKILL.md)。
- 实机测试 MUST 满足四项隔离约束：
  - 使用与 `package.json` 锁定版本一致的独立 `@deepseek-ai/dsh` 包。
  - 使用独立 `DSH_HOME`，与本机 `~/.dsh` 隔离。
  - 每次测试建立独立 profile 与独立 workspace。
  - 测试工作区位于仓库与 worktree 之外。

发布回归与升级提醒：

- `package-pack` 测试 MUST 结合全量产物新鲜度校验回归发布内容。
- 进包：`dist`、`cordis.patch.yml`、`locale/*.json`、`README.md` 与 `package.json` `exports` 声明资产。
- 排除：`src`、`tests`、`scripts`、`specs`、`.specify`、`.dsh`。
- `dsh` 版本变更后 MUST 提醒用户执行隔离实机测试，并说明目标版本号。

理由：纯函数单测速度快、确定性强。前端交互与前后端通信依赖真实宿主运行时，隔离实机测试既能暴露真实缺陷又能保护本机与仓库安全。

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
- 以下引用形式合规：
  - 链接及其一句话锚文本。
  - `AGENTS.md` 文档索引中的条目说明。
  - 代码注释中与该代码相关的一句理由。
- `README.md` 属于用户文档，可以复述技术文档的内容。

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

理由：技术文档的每条信息只在一处维护，保持口径一致。README 面向插件用户，按用户需要组织内容。

### IV. 质量门禁

- 日常局部验证使用 `pnpm format && pnpm check`。
- 交付与合并前 MUST 通过 `pnpm format && pnpm run full-check`。
- `full-check` 覆盖类型检查、lint、源码单元测试、构建与产物测试，与 CI 一致。

理由：本地交付门禁与 CI 一致，源码与打包产物的问题在提交前暴露。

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

理由：其他用户克隆仓库后，每个链接、路径与依赖都能在其环境中解析。

### VI. 前端 UI 风格

涉及前端 UI 的变更 MUST 符合 DSH 原生视觉与交互风格：

- 调整界面时 SHOULD 优先在 DSH 原有组件上进行微调。
- 实现界面时 SHOULD 优先引用 DSH 自带的前端组件与 CSS，例如宿主平台模块提供的 `@deepseek-ai/dsh-client-ui-primitives`、`@deepseek-ai/dsh-client-schema-form` 及 `--dsw-*` 主题令牌。
- 无法复用 DSH 组件或需偏离本原则时，MUST 按 Governance 在 `plan.md` 的 Complexity Tracking 记录理由与风格对齐方式。

理由：插件前端嵌入 DSH 界面，复用宿主组件与主题令牌能保持一致的视觉与交互体验，并自动跟随宿主明暗主题。

### VII. 脚本输出克制

仓库内全部脚本与 skill 命令片段 MUST 保持克制且可读的输出。范围包括 `.specify/scripts/`、`scripts/`、`.dsh/skills/*/scripts/` 与 `.dsh/skills/*/SKILL.md`。

- 脚本 MUST 在非 TTY 管道与后台任务下安全输出。
- 禁止在非 TTY 自动化流程中使用周期性全表刷新模式，例如 `gh pr checks --watch` 与 `gh run watch`。
- 轮询脚本 MUST 按以下规则输出单行信息：
  - 启动时输出 1 行等待说明，包含目标标识与轮询间隔。
  - 观测状态变化时输出 1 行状态摘要。
  - 状态未变化周期输出 0 行。
  - 到达终态或连续查询失败超限时输出最终结论与链接或错误原因。
- 安装、打包等冗长子命令 SHOULD 将详细日志写入隔离日志文件，正常执行仅输出阶段行，失败时输出关键错误或日志尾部。

理由：克制输出既避免污染后台日志与 Agent 上下文，又保证调用方随时掌握脚本阶段与失败原因。

## Governance

优先级从高到低：

1. 用户的明确要求。
2. 本宪章。
3. `AGENTS.md` 与其他文档。

冲突处理：

- 用户要求与本宪章、开发流程或其他项目要求冲突时，Agent MUST 先指出冲突的条款及影响，再按用户要求执行。
- Spec Kit 流程中偏离本宪章时，MUST 在 `plan.md` 的 Complexity Tracking 中记录：
  - 用户要求导致的偏离，理由注明「用户要求」。
  - 其他偏离写明理由，否则视为阻塞。
- 本宪章与其他文档冲突时以本宪章为准，并同步修正该文档。

修订：

- 修订通过 `/speckit-constitution` 进行，版本号按语义化规则递增：
  - MAJOR：删除或重新定义原则。
  - MINOR：新增原则或实质扩展。
  - PATCH：措辞澄清。
- `/speckit-plan` 的 Constitution Check 与 `/speckit-analyze` MUST 逐条核对本宪章。

Spec 阶段门禁：

| 阶段 | 强制检查项 |
| --- | --- |
| `specify` / `clarify` | 验收场景区分 `[Unit: Function I/O]` 与 `[Real-Device: DSH]`；需求符合原则 II |
| `plan` | 逐条核对原则 II 五项条款与原则 VII；列出函数边界清单与隔离实机场景 |
| `tasks` | 每个行为变更 Story 绑定函数边界单测；涉及前端或通信时绑定隔离实机任务；收尾含测试审查与 `pnpm format && pnpm run full-check` |
| `analyze` / `converge` | 对照原则 II、原则 IV 与原则 VII 审查测试与脚本；违规或缺失验证判 `CRITICAL` |
| `implement` | 单测随实现同步完成；收口核查测试与脚本合规；`pnpm format && pnpm run full-check` 退出码为 0；涉及前端或通信时完成隔离实机验证 |
| `worktree-finish` | 交付前通过 `pnpm format && pnpm run full-check`；涉及前端或通信时确认隔离实机结论 |

**Version**: 3.0.0 | **Ratified**: 2026-11-17 | **Last Amended**: 2026-12-20
