# Tasks: 模板测试体系、实机隔离与工作流脚本优化

**Input**: Design documents from `specs/036-tests-and-scripts/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `quickstart.md`

**Organization**: 按实施阶段与用户故事组织，每阶段独立可验证并对应一次 commit。

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 可并行执行（涉及不同文件，前置依赖已满足）
- **[Story]**: 所属用户故事（`US1`–`US4`）
- 每条任务包含精确文件路径，并引用 `data-model.md` 中的受约束字段

## Phase 1: Setup & Foundational（依赖与构建单一事实源）

**Purpose**: 安装 `yaml` 开发依赖、导出 `tsdown.config.ts` 单一事实源并调整 `vitest.config.ts` 与 `package.json` 发版脚本，为全部后续阶段提供基础。

- [X] T001 更新 `package.json`：在 `devDependencies` 添加 `"yaml": "^2.9.1"`，将 `scripts.release` 调整为 `pnpm format && pnpm run full-check && npm version patch && node scripts/release-archive.mjs && git push && git push --tags`，运行 `pnpm install` 同步 `pnpm-lock.yaml`
- [X] T002 [P] 更新 `tsdown.config.ts`：导出 `HOST_ENTRIES`（`{ index: 'src/index.ts' }`）与 `CLIENT_BUNDLE_FILES`（`['client.js']`）作为构建产物单一事实源
- [X] T003 [P] 更新 `vitest.config.ts`：`DIST_TESTS` 仅保留 `['tests/package-pack.test.ts']`，在 `test` 中启用 `clearMocks: true` 与 `restoreMocks: true`

**Checkpoint**: 依赖锁文件与构建/测试配置就绪。

---

## Phase 2: User Story 1 - 清理低价值测试并强化模板插件单测与发布防线 (Priority: P1)

**Goal**: 移除 7 个非插件脚本、静态元数据、前端伪渲染与产物模拟测试文件，精简测试辅助设施，重构产物新鲜度与最小发布防线，补强核心函数边界单测。

**Independent Test**: 运行 `pnpm format && pnpm run full-check`，确认仅剩 6 个 `test:code` 文件与 1 个 `test:dist` 文件且全量通过。

- [X] T004 [P] [US1] 删除 7 个废弃测试文件：`tests/gui-up.test.ts`、`tests/sync-main.test.ts`、`tests/worktree-extension.test.ts`、`tests/release-archive.test.mjs`、`tests/metadata.test.ts`、`tests/client-bundle.test.ts`、`tests/client.test.ts`
- [X] T005 [P] [US1] 精简 `tests/helpers.ts`：删除 `makeClientCtx`、`ClientLocaleRegistration`、`ClientSlotRegistration`、`ClientServiceName`、`ClientMockState`、`makeMessage`、`textBlock`，保留最小后端 `makeCtx`（支持逆序 `_dispose` 与真注销）、`volatile` 与 `makeConfigFormScope`
- [X] T006 [P] [US1] 精简 `tests/support/primitives.ts`：仅保留 `SettingsFormModel` 及 `src/client/config-form.ts` 所需的类型导出，删除未再引用的 React 组件导出
- [X] T007 [US1] 重构 `tests/support/dist-freshness.ts`：从 `tsdown.config.ts` 的 `HOST_ENTRIES`/`CLIENT_BUNDLE_FILES` 与 `package.json` `exports` 动态派生 `expectedBuildProducts(root)` 并导出 `BUILD_INPUT_FILES`、`exportDistTargets()`
- [X] T008 [P] [US1] 重构 `tests/package-pack.test.ts`：使用 `expectedBuildProducts(ROOT)` 与 `package.json` `exports` 动态校验 tarball 进出包边界（含禁止 `src/`、`tests/`、`scripts/`、`specs/`、`.specify/`、`.dsh/`），移除 `dist/client.js` 源码字符串断言
- [X] T009 [P] [US1] 重构 `tests/dependency-versions.test.ts`：改用 `yaml` 解析 `pnpm-workspace.yaml` 与 `pnpm-lock.yaml`，校验 `@deepseek-ai/dsh-*` 直接依赖锁定同一确切版本、`minimumReleaseAgeExclude` 无缺失与陈旧项，并在 `peerDependencies` 声明 `@deepseek-ai/dsh-*` 时校验其下界为 `>=<锁定版本>`
- [X] T010 [P] [US1] 重构并补强 `tests/dist-freshness.test.ts`：复用 `expectedBuildProducts` 与 `exportDistTargets`，补充 `exportDistTargets` 边界、嵌套源码文件过期、配置文件过期与缺失单产物边界用例
- [X] T011 [P] [US1] 补强 `tests/pack-report.test.ts`：补充空数组、空对象、多包合并、非法元素过滤与非法根输入边界用例
- [X] T012 [P] [US1] 补强 `tests/plugin.test.ts` 与 `tests/config-form.test.ts`：补充 `isRecord` 边界、`buildDemoTool` 缺失 `exec.agent` 回退、`PluginConfigForm` 非法布尔草稿、保存失败状态与多字段编辑边界用例

**Checkpoint**: `pnpm format && pnpm run full-check` 退出码为 0。

---

## Phase 3: User Story 2 - 规范全仓脚本克制输出并新增轮询脚本 (Priority: P1)

**Goal**: 在 `.specify/scripts/` 新增克制输出轮询脚本替代 `gh pr checks --watch`、`gh run watch` 与内联循环，满足启动提示、状态变化单行输出、等待期零重复刷屏与瞬时错误重试。

**Independent Test**: 在非 TTY 管道下以模拟 `WORKTREE_GH` 验证 3 个脚本在无检查初始窗口、连续重复 pending、状态变化、通过、快速失败与连续错误超限下的输出行数、内容与退出码。

- [X] T013 [P] [US2] 新建 `.specify/scripts/wait-pr-checks.sh`：遵循 `data-model.md` 的 `PollingScriptConfig.interval`（`>= 1`，默认 `15`）、`PollingScriptConfig.maxErrors`（`>= 1`，默认 `5`）、`PollingScriptConfig.ghBin`（`WORKTREE_GH:-gh`）与 `PollingScriptConfig.signature` 约束；使用 `gh pr checks <PR> --json bucket,name,state,link` 与 `node` 解析，处理 `no checks reported` 初始窗口与 `gh` 退出码 `0`/`8`，实现 fail-fast 与三点克制输出
- [X] T014 [P] [US2] 新建 `.specify/scripts/wait-pr-merge.sh`：遵循 `data-model.md` 的 `PollingScriptConfig.interval`（前 300s 为 `10`，之后为 `30`）、`PollingScriptConfig.maxErrors`（默认 `5`）、`PollingScriptConfig.ghBin`（`WORKTREE_GH:-gh`）与 `PollingScriptConfig.signature` 约束；stderr 打印启动与状态变化单行，stdout 仅输出终态令牌 `MERGED` / `CLOSED <mergedAt>` / `CONFLICTING` / `FEEDBACK`
- [X] T015 [P] [US2] 新建 `.specify/scripts/wait-ci-run.sh`：遵循 `data-model.md` 的 `PollingScriptConfig.interval`（`>= 1`，默认 `15`）、`PollingScriptConfig.maxErrors`（默认 `5`）、`PollingScriptConfig.ghBin`（`WORKTREE_GH:-gh`）与 `PollingScriptConfig.signature` 约束；使用 `gh run view <run-id> --json status,conclusion,name,url` 与 `node` 解析，实现三点克制输出与按 conclusion 退出

**Checkpoint**: 3 个轮询脚本在非 TTY 模拟测试中零 `Refreshing` 刷屏且所有分支退出码正确。

---

## Phase 4: User Story 3 - 重构实机测试脚本为四重隔离并修复缺陷 (Priority: P1)

**Goal**: 重构 `.dsh/skills/real-device-test/scripts/` 强制四重隔离、克制子命令输出、新增 `gui-down.sh`、修复 `run-test.mjs` `catch` 块重复 B5 缺陷并补强 `browser-test.mjs` 控制台零报错断言。

**Independent Test**: 按 `quickstart.md` 第 3 节运行完整隔离实机端到端测试，确认 A1、B1–B5、C1–C5 全通、控制台 0 error、GUI 进程干净停止且 `~/.dsh` 与项目仓库零污染。

- [X] T016 [US3] 重构 `.dsh/skills/real-device-test/scripts/setup-env.sh`：支持 `--export`，按 `data-model.md` 强制校验 `IsolatedHostCache.root`、`IsolatedRun.dshHome` 与 `IsolatedRun.workspace` 不与 `~/.dsh`、当前仓库或主仓库重叠；从 `package.json` 读取唯一锁定的 `@deepseek-ai/dsh-*` 版本安装隔离宿主，预置独立 `test-workspace` 样本文件；将 `npm i` 与 `dsh plugin add` 详细输出写入隔离日志文件，正常仅打印简明阶段行并在失败时回显日志尾部
- [X] T017 [P] [US3] 重构 `.dsh/skills/real-device-test/scripts/register-workspace.mjs`：按 `data-model.md` 强制校验 `IsolatedRun.dshHome`（profile 目录）与 `IsolatedRun.workspace` 不与 `~/.dsh` 及插件仓库重叠，支持跨平台路径格式
- [X] T018 [P] [US3] 新建 `.dsh/skills/real-device-test/scripts/gui-down.sh`：按 `data-model.md` 校验 `IsolatedRun.dshHome` 隔离性，读取 `IsolatedRun.guiPid`（纯正整数 OS PID），在 Windows 用 `MSYS_NO_PATHCONV=1 tasklist/taskkill`、在 POSIX 用 `kill` 精确停止进程树并删除 `gui.pid`
- [X] T019 [US3] 重构 `.dsh/skills/real-device-test/scripts/gui-up.sh`：校验 `IsolatedRun.dshHome` 与 `RDT_DSH_PKG` 隔离性，直接调用隔离宿主 `dsh` 可执行文件，使用 Node `net.createServer()` 跨平台检测端口，写入真实 OS PID 到 `IsolatedRun.guiPid`，剥离 ANSI 转义序列提取 URL/token，启动失败或超时时自动调用 `gui-down.sh` 清理
- [X] T020 [P] [US3] 更新 `.dsh/skills/real-device-test/scripts/mock-provider.mjs`：强制要求 `RDT_DSH_PKG` 并禁止回退全局 `@deepseek-ai/dsh`，保持模板 `ECHO_CASE` 响应约定
- [X] T021 [P] [US3] 重构 `.dsh/skills/real-device-test/scripts/run-test.mjs`：强制要求 `RDT_DSH_PKG` 与 `RDT_WORKSPACE`（对应 `IsolatedRun.workspace`）并校验隔离不变量，将 `create()` 会话 `cwd` 改为 `RDT_WORKSPACE`，删除 `catch` 块中重复执行 B5 的缺陷代码
- [X] T022 [P] [US3] 更新 `.dsh/skills/real-device-test/scripts/browser-test.mjs`：增加隔离路径校验与 `console.error`/`pageerror` 采集及零报错断言，保留模板 C1–C5 交互流程并适配独立 `test-workspace`

**Checkpoint**: 四重隔离实机测试在真实 DSH 宿主上全量通过且无残留进程。

---

## Phase 5: User Story 4 - 升级宪章至 v3.0.0 并同步模板、技能与文档 (Priority: P2)

**Goal**: 按单一归属原则升级项目宪章至 v3.0.0（含原则 II、IV、VII 与 Governance 阶段测试门禁表），同步 Spec 模板、技能、`docs/` 与实机参考文档。

**Independent Test**: 逐文件核查宪章、模板、技能与文档无冲突、无失效路径引用且无跨文档复述。

- [X] T023 [US4] 升级 `.specify/constitution.md` 至 v3.0.0：重构原则 II 为「测试原则（不可协商）」五项条款；更新原则 IV 交付门禁为 `pnpm format && pnpm run full-check`；新增原则 VII「脚本输出克制」；在 Governance 增加「Spec 阶段测试门禁」对照表；更新 Sync Impact Report 与版本行
- [X] T024 [P] [US4] 更新 `.specify/templates/tasks-template.md` 与 `.dsh/skills/speckit-tasks/SKILL.md`：移除 `Tests are OPTIONAL` 与按需写测试的冲突表述
- [X] T025 [P] [US4] 更新 `.dsh/skills/speckit-worktree-finish/SKILL.md` 与 `.dsh/skills/release/SKILL.md`：交付门禁引用 `.specify/constitution.md` 原则 IV 与原则 II，将 CI 等待、合并等待与发版 CI 等待改为调用 `.specify/scripts/wait-pr-checks.sh`、`wait-pr-merge.sh` 与 `wait-ci-run.sh`
- [X] T026 [P] [US4] 更新 `.dsh/skills/real-device-test/SKILL.md`、`.dsh/skills/real-device-test/references/cases.md` 与 `.dsh/skills/real-device-test/references/pitfalls.md`：同步四重隔离约束、`--export`、`gui-down.sh` 与排障说明
- [X] T027 [P] [US4] 更新 `docs/development.md`、`docs/i18n.md` 与 `docs/known-risks.md`：按 `data-model.md` 第 4 节单一归属映射清除失效测试文件与 `~/.dsh-local` 引用，同步测试分层、命令清单、新增轮询脚本清单与文件地图

**Checkpoint**: 全部治理文档与技能口径一致、零失效引用。

---

## Phase 6: Polish & Final Verification（收尾验收）

**Purpose**: 补充 `CHANGELOG.md` 条目，执行全量门禁、轮询脚本非 TTY 模拟验证与四重隔离 DSH 实机端到端验证。

- [X] T028 更新 `CHANGELOG.md` 在 `## Unreleased` 下补充本次变更条目
- [X] T029 运行 `pnpm format && pnpm run full-check`，确认退出码 0，并复核全部保留测试符合宪章原则 II
- [X] T030 按 `specs/036-tests-and-scripts/quickstart.md` 第 2 节执行非 TTY 轮询脚本模拟验证，并按第 3 节执行四重隔离 DSH 实机端到端验证，确认全部通过且本机 `~/.dsh` 与项目仓库零污染

---

## Phase 7: Remediation（问题 I-001 修复与复验）

**Purpose**: 修复 `I-001`：Windows Git Bash 下 `gui-up.sh` 使用 Node `child_process.spawn` 直接启动隔离 `@deepseek-ai/dsh` CLI 入口并记录真实 `IsolatedRun.guiPid`，`gui-down.sh` 通过 `process.kill(pid, 0)` 校验进程彻底退出。

- [X] T031 [US3] 修复 `.dsh/skills/real-device-test/scripts/gui-up.sh` 与 `.dsh/skills/real-device-test/scripts/gui-down.sh`（来源 `I-001`）：遵循 `data-model.md` 的 `IsolatedRun.guiPid` 约束，以 Node `spawn(..., { detached: true })` 直接启动隔离 `@deepseek-ai/dsh` 入口并记录精确 OS PID，复验 `gui-down.sh` 停止后无残留进程且 `$RDT_RUN_ROOT` 可立即删除

---

## Phase 8: Constitution Polish（问题 I-002 写作规范优化）

**Purpose**: 按 `AGENTS.md` 写作规范优化 `.specify/constitution.md`，移除变更过程注释与括号补充，拆分超长句为短句和列表。

- [X] T032 [US4] 按 `AGENTS.md` 写作规范重写 `.specify/constitution.md`（来源 `I-002`）并运行 `pnpm format && pnpm run full-check`

---

## Dependencies & Execution Order

- **Phase 1（Setup & Foundational）** → 阻塞 Phase 2；Phase 3、4、5 中不依赖 `yaml` 的任务可独立展开，实施时按 Phase 1 → 2 → 3 → 4 → 5 → 6 顺序逐阶段提交。
- **MVP Scope**: Phase 1 + Phase 2 + Phase 3 即可交付重构后的单测/发布防线与无刷屏轮询脚本；完整交付包含 Phase 4（四重隔离实机）与 Phase 5–6（宪章与文档收口及实机验证）。
