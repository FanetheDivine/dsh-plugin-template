# Feature Specification: 模板测试体系、实机隔离与工作流脚本优化

**Feature Branch**: `refactor/036-tests-and-scripts`

**Created**: 2026-12-20

**Status**: Approved

**变更类别**: 模板变更

**Input**: User description: "参考 https://github.com/FanetheDivine/dsh-plugin-practical-tool-bundle/pull/59 优化当前模板项目的测试和各类脚本；改进持续输出 `Refreshing checks status every 15 seconds. Press Ctrl+C to quit.` 等刷屏信息的脚本。"

## Clarifications

### Session 2026-12-20

- Q: `tests/client.test.ts` 移除 `renderToStaticMarkup` 与静态文案断言后，剩余的前端可选服务（`ctx.inject`）测试如何处理? → A: Option B（完整删除 `tests/client.test.ts` 与 `tests/helpers.ts` 中的 `makeClientCtx`，前端入口装载与渲染全部交由隔离 DSH 实机验证，仅保留 `tests/config-form.test.ts` 与 `tests/tool-schema.test.ts`）。
- Q: 替代 `gh pr checks --watch` 与 `gh run watch` 的静默轮询逻辑应以何种形式组织? → A: Option A（在 `.specify/scripts/` 新增独立轮询脚本，在 `speckit-worktree-finish` 与 `release` 中直接调用）。
- Q: `tests/dependency-versions.test.ts` 是否引入 `yaml` 开发依赖以标准 YAML 解析替代手写正则? → A: Option A（在 `devDependencies` 新增 `yaml`，用标准 YAML 解析 `pnpm-workspace.yaml` 与 `pnpm-lock.yaml`，并兼容可选的 `peerDependencies` 下界校验）。
- 用户补充要求：将「所有脚本必须克制输出，尤其是轮询脚本，但也必须有输出以便了解情况」写入项目宪章（新增原则 VII）。

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 清理低价值测试并强化模板插件单测与发布防线 (Priority: P1)

模板维护者与基于本模板开发插件的开发者运行 `pnpm test:code` 和 `pnpm run full-check` 时，单元测试仅验证插件自身逻辑的输入输出与边界条件，最小发布防线从单一事实源派生全部构建产物，套件执行迅速且零环境假设。

**Why this priority**: 现有仓库包含多个 shell 脚本子进程测试、静态文案测试与前端产物模拟执行测试，既拖慢反馈又制造误导性信号，且产物清单与构建配置双写存在漏检风险。

**Independent Test**: 运行 `pnpm format && pnpm run full-check`，验证所有非插件脚本与静态文本测试已移除，保留的纯逻辑单测覆盖各类输入与边界，`test:dist` 从单一事实源校验全量产物与进出包边界。

**Acceptance Scenarios**:

1. **Given** 非插件脚本、静态元数据、前端伪渲染与产物模拟测试（`tests/gui-up.test.ts`、`tests/sync-main.test.ts`、`tests/worktree-extension.test.ts`、`tests/release-archive.test.mjs`、`tests/metadata.test.ts`、`tests/client-bundle.test.ts`、`tests/client.test.ts`），**When** 完成清理，**Then** 这些文件及 `tests/helpers.ts` 中的 `makeClientCtx`、`makeMessage`、`textBlock` 全部移出测试套件。 `[Unit: Function I/O]`
2. **Given** 模板示例插件的后端与前端逻辑测试（`tests/plugin.test.ts`、`tests/config-form.test.ts`、`tests/tool-schema.test.ts`、`tests/pack-report.test.ts`、`tests/dist-freshness.test.ts`），**When** 提供典型输入、空值、非法值、极值与错误分支，**Then** 单元测试精确验证函数输出、状态转换与异常处理，且 `vitest.config.ts` 启用自动 mock 清理与还原。 `[Unit: Function I/O]`
3. **Given** 构建产物与发布包校验（`tsdown.config.ts`、`tests/support/dist-freshness.ts`、`tests/package-pack.test.ts`、`tests/dependency-versions.test.ts`），**When** 运行 `pnpm run full-check`，**Then** `dist-freshness.ts` 与 `package-pack.test.ts` 从 `tsdown.config.ts` 与 `package.json` `exports` 自动派生全部构建产物，移除 `dist/client.js` 源码字符串断言，校验 tarball 进出包边界；`dependency-versions.test.ts` 使用 `yaml` 解析 `pnpm-workspace.yaml` 与 `pnpm-lock.yaml` 并校验依赖版本锁定，兼容可选的 `peerDependencies` 下界校验。 `[Unit: Function I/O]`

---

### User Story 2 - 规范全仓脚本克制输出并消除轮询刷屏与发版脚本缺陷 (Priority: P1)

开发者与 Agent 执行 `/speckit-worktree-finish` 等待 PR CI 与合并、执行 `/release` 跟踪 CI 运行或执行其他仓库脚本时，脚本输出保持克制且信息完整：启动有简明提示，状态变化时输出单行变更，终态输出简洁摘要，等待期间零重复刷屏；执行 `pnpm run release` 时先完成格式化与全量质量门禁再递增版本号。

**Why this priority**: `gh pr checks --watch` 与 `gh run watch` 在非 TTY 后台任务中每轮刷新重复打印完整表格与 `Refreshing ... Press Ctrl+C to quit.`，污染日志与上下文；完全静默又会让使用者无法判断当前阶段；`package.json` 的 `release` 脚本顺序存在脏工作区失败与跳过产物校验的隐患。

**Independent Test**: 在非 TTY 管道下验证 `.specify/scripts/` 的轮询脚本在启动、状态变化与终态各输出简洁单行信息，重复 pending 轮询期间零重复刷屏，退出码准确对应通过/失败；核对 `package.json` 的 `release` 脚本执行顺序。

**Acceptance Scenarios**:

1. **Given** 一个包含等待中 CI 检查的 PR，**When** 在非 TTY 环境运行 `.specify/scripts/wait-pr-checks.sh "<PR>"`，**Then** 脚本启动时输出一条开始等待信息，仅在检查状态集合发生变化时输出一条简洁单行更新，等待期间零重复 `pending` 表格或 `Refreshing checks status` 刷屏；全部通过或跳过时输出最终通过摘要并退出 0；任一检查失败或取消时立即快速失败，输出失败检查名称与链接并退出非 0。
2. **Given** PR 刚推送且 GitHub Actions 尚未注册检查的初始窗口，**When** 启动 `.specify/scripts/wait-pr-checks.sh "<PR>"`，**Then** 脚本输出一次等待检查注册的状态后继续轮询，待检查出现后进入完成判定。
3. **Given** PR 处于等待合并与评审反馈阶段，**When** 运行 `.specify/scripts/wait-pr-merge.sh "<PR>"`，**Then** 脚本启动时输出一条开始等待信息，等待期间状态未变化时保持静默，出现 `MERGED`、`CLOSED`、`CONFLICTING` 或 `FEEDBACK` 时输出终态结果并退出。
4. **Given** 一个运行中的 GitHub Actions workflow run，**When** 在 `/release` 流程中运行 `.specify/scripts/wait-ci-run.sh "<run-id>"`，**Then** 脚本启动时输出一条开始等待信息，仅在运行状态变化时输出简洁单行更新，结束后输出最终结论与链接，成功退出 0，失败退出非 0。
5. **Given** 开发者运行 `pnpm run release`，**When** 执行发布脚本，**Then** 脚本先运行 `pnpm format && pnpm run full-check`，再依次执行 `npm version patch`、`node scripts/release-archive.mjs`、`git push` 与 `git push --tags`。

---

### User Story 3 - 重构实机测试脚本为四重隔离并修复现有脚本缺陷 (Priority: P1)

维护者在真实 DSH 宿主上执行 `.dsh/skills/real-device-test/` 端到端验证模板示例（`demo_echo` 工具、热重载、前端示例行与配置面板）时，全程与本机 DSH 及项目仓库严格隔离，支持跨平台端口探测与一键停止测试 GUI 进程。

**Why this priority**: 现有实机脚本读写用户 `~/.dsh`、复用全局 `dsh`、将仓库目录本身注册为测试工作区、依赖 Windows 专属 `netstat` 且缺少进程停止脚本，`run-test.mjs` 的异常分支还存在重复运行 B5 的缺陷。

**Independent Test**: 按 `.dsh/skills/real-device-test/SKILL.md` 执行 `setup-env.sh --export`、`run-test.mjs`、`gui-up.sh`、`browser-test.mjs`、`gui-down.sh`，验证四项隔离约束全部强制生效、模板示例前后端用例全通、浏览器控制台零报错且 GUI 进程干净退出。

**Acceptance Scenarios**:

1. **Given** 运行 `.dsh/skills/real-device-test/scripts/setup-env.sh`，**When** 初始化实机环境，**Then** 脚本自动从 `package.json` 读取全部 `@deepseek-ai/dsh-*` 锁定的唯一版本并在临时缓存目录独立安装同版本 `@deepseek-ai/dsh`，创建独立临时 `DSH_HOME`、独立 profile 与预置样本文件的独立 `test-workspace`，硬校验拒绝任何与 `~/.dsh`、插件仓库或主仓库重叠的路径，并支持 `--export` 直接导出全部隔离环境变量。 `[Real-Device: DSH]`
2. **Given** 隔离环境已初始化，**When** 运行 `run-test.mjs`，**Then** 强制使用隔离 `RDT_DSH_PKG` 与独立 `RDT_WORKSPACE`（不回退全局 `dsh`，不使用仓库作会话工作区），验证插件装载与 `demo_echo` 工具调用及热重载用例，异常路径正确落盘错误并退出而不重复执行用例。 `[Real-Device: DSH]`
3. **Given** 隔离环境已初始化，**When** 运行 `gui-up.sh`、`browser-test.mjs` 与 `gui-down.sh`，**Then** `gui-up.sh` 校验 `DSH_HOME` 与隔离 `dsh` 路径、跨平台检测端口占用、剥离 ANSI 转义序列提取 URL/token 并写入真实 PID 到 `gui.pid`；`browser-test.mjs` 跑通模板 C1-C5 浏览器交互用例并断言控制台 `console.error` 与 `pageerror` 为零；`gui-down.sh` 按 `gui.pid` 精确停止测试 GUI 进程树并清理 `gui.pid`。 `[Real-Device: DSH]`

---

### User Story 4 - 升级项目宪章至 v3.0.0 并同步模板、技能与文档 (Priority: P2)

模板维护者与基于本模板创建的插件项目在执行 Spec Kit 流程时，项目宪章、模板、技能与文档形成单一归属的测试治理闭环，消除规则冲突与失效引用。

**Why this priority**: 现行宪章 v2.2.0 原则 II 仍强制模拟 `ctx`，原则 IV 仍为 `pnpm check`，`tasks-template.md` 与 `speckit-tasks` 保留 `Tests are OPTIONAL` 冲突表述，文档仍引用已删除的测试文件与旧实机路径。

**Independent Test**: 逐文件核查 `.specify/constitution.md`、`.specify/templates/tasks-template.md`、`.dsh/skills/speckit-*`、`.dsh/skills/release/SKILL.md`、`docs/development.md`、`docs/i18n.md`、`docs/known-risks.md`，确认全部口径一致、无冲突表述且遵守文档单一归属原则。

**Acceptance Scenarios**:

1. **Given** `.specify/constitution.md`，**When** 升级至 v3.0.0，**Then** 原则 II 重定义为五项核心测试原则；原则 IV 明确日常验证为 `pnpm format && pnpm check`、交付与合并门禁为 `pnpm format && pnpm run full-check`；新增原则 VII「脚本输出克制」（要求所有脚本克制输出、严禁轮询刷屏与非 TTY 刷新垃圾信息，同时在启动、关键状态变化与终态输出简洁明确的信息以便了解进展）；Governance 补充「Spec 阶段测试门禁」对照表。
2. **Given** `.specify/templates/tasks-template.md`、`.dsh/skills/speckit-tasks/SKILL.md`、`.dsh/skills/speckit-worktree-finish/SKILL.md` 与 `.dsh/skills/release/SKILL.md`，**When** 完成同步，**Then** 清除 `Tests are OPTIONAL` 与按需写测试的冲突表述，交付门禁统一引用宪章原则 IV 与原则 II，CI 与合并等待改用 `.specify/scripts/` 轮询脚本。
3. **Given** `docs/development.md`、`docs/i18n.md`、`docs/known-risks.md` 与 `.dsh/skills/real-device-test/references/`，**When** 完成同步，**Then** 清除失效引用，更新测试分层、脚本清单、文件地图、实机流程与命令说明。

---

### Edge Cases

- 当插件处于嵌套 git worktree（如 `worktrees/<NNN>-<name>`）中运行 `setup-env.sh` 时，隔离路径校验必须同时拒绝与当前 worktree 及主仓库根目录重叠的路径。
- 当 `gui-up.sh` 启动隔离 GUI 失败或超时时，必须自动调用 `gui-down.sh` 回收后台进程，避免残留占口孤儿进程。
- 当 PR CI 轮询期间发生瞬时 `gh` 网络错误时，等待脚本应容忍有限次瞬时查询失败并在下一轮重试，连续失败超过阈值后报错退出，避免偶发网络波动中断无人值守等待。
- 当模板尚未转化为具体插件时，`demo_echo` 示例工具、前端示例行、配置页与 `README.md` 必须保持完整可用。
- 当 `package.json` 尚未声明 `peerDependencies` 时，`tests/dependency-versions.test.ts` 仅校验已声明的依赖字段，不因缺少 `peerDependencies` 而误报失败。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 测试套件 MUST 只测试插件行为与最小发布防线，移除 `tests/gui-up.test.ts`、`tests/sync-main.test.ts`、`tests/worktree-extension.test.ts`、`tests/release-archive.test.mjs`、`tests/metadata.test.ts`、`tests/client-bundle.test.ts` 与 `tests/client.test.ts`。
- **FR-002**: `tests/helpers.ts` MUST 移除 `makeClientCtx`、`makeMessage`、`textBlock` 与所有前端客户端桩类型，仅保留后端最小 `makeCtx`、`volatile` 与 `makeConfigFormScope`；`tests/support/primitives.ts` 仅保留 `config-form.test.ts` 所需的最小导出。
- **FR-003**: 单元测试（`pnpm test:code`）MUST 覆盖模板插件核心函数的正常输出与边界处理（`src/config.ts`、`src/demo-tool.ts`、`src/utils.ts`、`src/index.ts`、`src/client/config-form.ts`、`tests/support/lossless-json.ts`、`tests/support/pack-report.ts`、`tests/support/dist-freshness.ts`），并在 `vitest.config.ts` 开启 `clearMocks: true` 与 `restoreMocks: true`。
- **FR-004**: `tsdown.config.ts` MUST 导出 `HOST_ENTRIES` 与 `CLIENT_BUNDLE_FILES`，`tests/support/dist-freshness.ts` 与 `tests/package-pack.test.ts` MUST 从 `tsdown.config.ts` 与 `package.json` `exports` 动态派生全量构建产物并校验 tarball 进出包边界，移除 `tests/package-pack.test.ts` 中的 `dist/client.js` 源码字符串断言。
- **FR-005**: `package.json` MUST 在 `devDependencies` 添加 `yaml`；`tests/dependency-versions.test.ts` MUST 使用 `yaml` 解析 `pnpm-workspace.yaml` 与 `pnpm-lock.yaml`，校验 `@deepseek-ai/dsh-*` 直接依赖锁定同一确切版本、`minimumReleaseAgeExclude` 无缺失与陈旧条目，并在存在 `peerDependencies` 时校验其下界为 `>=<锁定版本>`。
- **FR-006**: `.specify/scripts/` MUST 新增独立轮询脚本 `wait-pr-checks.sh`、`wait-pr-merge.sh` 与 `wait-ci-run.sh`，替代 `gh pr checks --watch`、`gh run watch` 与内联循环；脚本 MUST 满足启动提示、状态变化单行输出、等待期零重复刷屏、瞬时错误重试与终态简洁摘要要求。
- **FR-007**: `package.json` 的 `release` 脚本与 `.dsh/skills/release/SKILL.md` MUST 在 `npm version patch` 之前执行 `pnpm format && pnpm run full-check`。
- **FR-008**: `.dsh/skills/real-device-test/` MUST 强制实施四项隔离约束（锁定同版本独立 `@deepseek-ai/dsh`、独立临时 `DSH_HOME` 不触碰 `~/.dsh`、独立 profile 与独立样本 `test-workspace`、禁止仓库与 worktree 作为工作区），新增 `gui-down.sh`，升级 `setup-env.sh`（支持 `--export` 且安装输出克制）、`gui-up.sh`（跨平台端口检测、`gui.pid` 记录、ANSI 剥离、失败清理）、`register-workspace.mjs`、`mock-provider.mjs`、`run-test.mjs`（修复 `catch` 块重复 B5 缺陷并改用独立工作区）与 `browser-test.mjs`（增加控制台零报错断言）。
- **FR-009**: `.specify/constitution.md` MUST 升级至 v3.0.0：重构原则 II 为五项测试原则；升级原则 IV 交付门禁为 `pnpm format && pnpm run full-check`；新增原则 VII「脚本输出克制」（所有脚本必须克制输出且在启动、状态变化与终态给出清晰进展，严禁轮询刷屏与非 TTY 刷新垃圾信息）；在 Governance 增加「Spec 阶段测试门禁」对照表。
- **FR-010**: `.specify/templates/tasks-template.md`、`.dsh/skills/speckit-tasks/SKILL.md`、`.dsh/skills/speckit-worktree-finish/SKILL.md`、`.dsh/skills/release/SKILL.md`、`docs/development.md`、`docs/i18n.md`、`docs/known-risks.md` 与 `.dsh/skills/real-device-test/references/` MUST 同步更新，消除冲突表述与失效引用，保持单一文档归属。

### Key Entities

- **函数边界单元测试（`test:code`）**: 纯 Node 环境下的确定性插件逻辑测试与依赖版本锁定校验。
- **最小发布防线（`test:dist`）**: 基于 `tsdown.config.ts` 与 `package.json` 单一事实源的产物新鲜度与 `npm pack` 进出包回归校验。
- **克制输出轮询脚本（`.specify/scripts/wait-*.sh`）**: 无刷屏且具备启动/状态变化/终态清晰反馈的 PR 检查、PR 合并与 Actions run 等待脚本。
- **四重隔离实机测试套件（`real-device-test`）**: 独立宿主版本缓存、独立 `DSH_HOME`、独立 profile 与非仓库 `test-workspace` 的端到端验证脚本集。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 测试套件中非插件 shell 脚本测试、静态元数据/文案测试、`renderToStaticMarkup` 静态 HTML 断言、`makeClientCtx` 前端假上下文与 `dist/client.js` 源码字符串断言数量为 0。
- **SC-002**: 构建产物新鲜度与 `package-pack` 校验对 `tsdown.config.ts` 及 `package.json` `exports` 声明产物的覆盖率为 100%，零硬编码双写。
- **SC-003**: 在非 TTY 环境下运行 `wait-pr-checks.sh`、`wait-pr-merge.sh` 与 `wait-ci-run.sh` 时，产生 `Refreshing ...` 刷屏行数为 0，状态未变轮询期间输出为 0 行，启动、每次状态变化与终态各有 1 行可读输出，退出码准确反映结果。
- **SC-004**: 四重隔离实机测试在独立 `DSH_HOME`、独立同版本 `@deepseek-ai/dsh` 与非仓库 `test-workspace` 下完整通过模板后端与浏览器用例（含控制台 0 error），本机 `~/.dsh` 与项目仓库零改动，且 `gui-down.sh` 停止后无残留测试 GUI 进程。
- **SC-005**: 宪章 v3.0.0（含原则 II、IV、VII 与 Governance 门禁表）、Spec 模板、技能与 `docs/` 零冲突、零失效引用，且 `pnpm format && pnpm run full-check` 以退出码 0 通过。

## Assumptions

- 本次变更属于「模板变更」，保持 `demo_echo` 示例、前端示例行、配置页与 `README.md` 功能完整可用。
- 本次不升级 `package.json` 中 `@deepseek-ai/dsh-*` 的锁定版本号（保持当前 `0.2.2-rc.5`），仅优化测试、脚本与治理文档。
- 单元测试保持纯 Node 环境，不引入任何 DOM 模拟依赖。
