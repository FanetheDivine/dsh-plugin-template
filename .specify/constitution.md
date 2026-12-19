<!--
Sync Impact Report
- Version change: 2.2.0 → 3.0.0
- Modified principles:
  - II. 测试同步（不可协商） → II. 测试原则（不可协商）：重构为五项核心测试原则（只测试插件行为、函数单测聚焦输入输出与边界、零环境假设、前端与前后端通信由四重隔离 DSH 实机验证、发布内容回归与宿主升级提醒）
  - IV. 质量门禁：日常验证用 `pnpm format && pnpm check`，交付与合并门禁统一为 `pnpm format && pnpm run full-check`
  - Governance：增加「Spec 阶段测试门禁」对照表
- Added sections:
  - VII. 脚本输出克制：所有脚本 MUST 克制输出并在启动、状态变化与终态提供清晰进展，严禁非 TTY 轮询刷屏
  - Governance / Spec 阶段测试门禁
- Removed sections: 无
- Templates & Skills requiring updates: `.specify/templates/tasks-template.md`、`.dsh/skills/speckit-tasks/SKILL.md`、`.dsh/skills/speckit-worktree-finish/SKILL.md`、`.dsh/skills/release/SKILL.md`
- Follow-up TODOs: 无
-->

# dsh-plugin-template Constitution

## Core Principles

### I. 宿主依赖版本

全部 `@deepseek-ai/*` 依赖 MUST 以同版本 `@deepseek-ai/dsh` 为准：

- `package.json` 的 `dependencies`、`devDependencies` 与 `optionalDependencies` 中的 `@deepseek-ai/dsh-*` 依赖 MUST 锁定为同一个确切版本，版本号与对齐的 `@deepseek-ai/dsh` 相同。
- 声明 `peerDependencies` 时，其中的 `@deepseek-ai/dsh-*` 依赖 MUST 使用 `>=<锁定版本>` 的兼容范围，下界与上述锁定版本一致。
- cordis 子包与其他 `@deepseek-ai/*` 依赖 MUST 使用该版本 `@deepseek-ai/dsh` 在 `dependencies` 中声明的版本。
- 每个 `@deepseek-ai/dsh-*` 依赖 MUST 以 `<包名>@<版本>` 列入 `pnpm-workspace.yaml` 的 `minimumReleaseAgeExclude`。

理由：插件与宿主共享同一份实例，版本错位会产生第二份实例或接口不匹配。`dsh-*` 处于 rc 阶段，未列入 `minimumReleaseAgeExclude` 时 `pnpm install` 失败。

### II. 测试原则（不可协商）

- **只测试插件行为**：代码变更 MUST 同步维护对应测试。测试范围严格限于本插件自身行为与最小发布防线（`package-pack`、`dependency-versions`）。禁止将 `README.md`、仓库或工作流 shell 脚本、静态文案与标点风格、CSS 源码字面值、提示词与配置默认值原文复述以及历史已删功能名否定断言纳入测试。
- **函数单测聚焦输入输出与边界**：单元测试（`pnpm test:code`）MUST 在纯 Node 环境下针对插件后端与前端纯逻辑函数编写，验证各类输入下的输出结果与边界处理（空值、非法输入、极值、冲突、重复调用与错误分支）。改坏核心逻辑时，对应测试 MUST 明确失败。禁止编写假 DOM、`renderToStaticMarkup` 静态 HTML 冒充交互、假 HTTP 路由胶水、自指断言与测 mock 自身逻辑的用例。
- **零环境假设**：单元测试 MUST 脱离宿主机环境确定性运行，依赖外部能力时通过显式依赖注入或隔离临时目录驱动，并发与定时逻辑使用显式异步栅栏或假时钟控制，并在每条用例结束后彻底还原临时文件与全局状态。禁止以下做法：
  - 探测本机已安装软件或外部可执行文件。
  - 因操作系统或权限差异静默跳过核心断言。
  - 使用真实短延时控制并发时序。
- **前端与前后端通信实机验证**：涉及前端 UI 展示、用户交互、DOM 行为、宿主装载或前后端 HTTP 通信的变更，MUST 由真实 DSH 加载当前插件执行端到端实机测试（流程见 `.dsh/skills/real-device-test/SKILL.md`）。实机测试 MUST 满足四项隔离约束：
  - 采用与插件 `package.json` 锁定版本一致的独立 `@deepseek-ai/dsh` 包。
  - 使用独立 `DSH_HOME`，严禁读写用户电脑内已安装的 DSH 及其配置与数据目录。
  - 每次测试建立专门的隔离 profile 与专门的隔离 workspace。
  - 严禁将本项目仓库或 worktree 作为测试工作区。
- **发布内容回归与宿主升级提醒**：
  - 发布包内容 MUST 由 `package-pack` 测试结合全量产物新鲜度校验回归：进包 `dist`、`cordis.patch.yml`、`locale/*.json`、`README.md` 与 `package.json` `exports` 声明资产；不进包 `src`、`tests`、`scripts`、`specs`、`.specify`、`.dsh`。
  - `dsh` 版本变更后 MUST 提醒用户执行隔离实机测试，并说明变更的版本号。

理由：纯函数单测速度快、确定性强且零环境假设；前端交互与前后端通信强依赖真实宿主运行时，唯有在完全隔离的同版本 DSH 中加载插件运行才能暴露真实缺陷并保护本机与仓库安全。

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

- 日常局部验证使用 `pnpm format && pnpm check`。
- 交付与合并前 MUST 通过 `pnpm format && pnpm run full-check`（覆盖类型检查、lint、源码单元测试、构建与产物测试，与 CI 一致）。

理由：`full-check` 与 CI 运行同一组完整检查，确保源码逻辑与构建打包产物在提交合并前全部暴露问题。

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

### VII. 脚本输出克制

仓库内全部脚本（含 `.specify/scripts/`、`scripts/`、`.dsh/skills/*/scripts/` 与 skill 中的命令片段）MUST 保持克制且可读的输出：

- 所有脚本 MUST 在非 TTY 管道与后台任务下安全输出，严禁周期性重复打印相同状态表、进度条或 `Refreshing ... Press Ctrl+C to quit.` 等刷屏信息（禁止在非 TTY 自动化流程中使用 `gh pr checks --watch`、`gh run watch` 等交互刷新模式）。
- 轮询脚本 MUST 在三个时机输出简洁单行信息，便于调用方掌握当前进展：
  - 启动时输出 1 行开始等待说明（含目标标识与轮询间隔）。
  - 观测状态发生变化时输出 1 行紧凑状态摘要；状态未变化周期输出 0 行。
  - 到达终态或连续查询失败超限时输出明确结论与定位链接或错误原因。
- 安装、打包等冗长子命令 SHOULD 将详细日志写入隔离日志文件，正常执行仅打印简明阶段行，失败时输出关键错误或日志尾部。

理由：刷屏输出会污染后台日志与 Agent 上下文；完全无输出则会让调用方无法判断脚本所处阶段与卡点。克制而有信息量的输出兼顾可观测性与信噪比。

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

Spec 阶段测试门禁（执行各 `speckit-*` 技能时直接按本表核对）：

| 阶段 | 强制检查项 |
| --- | --- |
| `specify` / `clarify` | 验收场景明确区分纯函数单测（`[Unit: Function I/O]`）与隔离 DSH 实机验证（`[Real-Device: DSH]`），功能需求不包含原则 II 禁止的静态检查 |
| `plan` | 逐条核对原则 II 五项条款与原则 VII 脚本输出约束（禁止合并为单行 PASS），并在计划中列出函数输入输出边界清单与必要的隔离 DSH 实机验证场景 |
| `tasks` | 每个行为变更 User Story 绑定对应函数边界单测任务，涉及前端交互或前后端通信时绑定隔离 DSH 实机验证任务，收尾阶段包含测试质量审查与 `pnpm format && pnpm run full-check` |
| `analyze` / `converge` | 逐条对照原则 II、原则 IV 与原则 VII 审查测试设计与脚本输出，违规或缺失必要验证一律判 `CRITICAL` |
| `implement` | 函数单测随行为实现同步完成；收口前逐项核查新增与修改的测试符合原则 II、脚本符合原则 VII，运行 `pnpm format && pnpm run full-check` 取得退出码 0，涉及前端或前后端通信时完成隔离 DSH 实机验证 |
| `worktree-finish` | 交付前通过 `pnpm format && pnpm run full-check`，涉及前端交互或前后端通信时确认隔离 DSH 实机验证结论 |

**Version**: 3.0.0 | **Ratified**: 2026-11-17 | **Last Amended**: 2026-12-20
