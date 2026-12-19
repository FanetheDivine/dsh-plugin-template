# Data Model & Contracts: 模板测试体系、实机隔离与工作流脚本优化

## 1. 测试分层模型

| 层级 | 执行入口 | 运行环境 | 覆盖范围 | 明确边界 |
| --- | --- | --- | --- | --- |
| 函数边界单元测试 | `pnpm test:code` | 纯 Node（Vitest `code` project） | `src/` 纯函数与最小后端接线、`tests/support/` 工具函数、`dependency-versions` | 零 DOM/JSX 渲染、零前端假 `ctx`、零 shell 脚本测试、零静态文案/元数据断言、零宿主机探测 |
| 最小发布防线 | `pnpm test:dist`（`pnpm build` 末尾执行） | 纯 Node（Vitest `dist` project） | `package-pack.test.ts` + `assertFreshDist`（由 `tsdown.config.ts` 与 `package.json` `exports` 派生） | 仅验全量构建产物新鲜度与 `npm pack --dry-run` 进出包边界，不做 `dist/client.js` 源码字符串断言 |
| 四重隔离实机测试 | `.dsh/skills/real-device-test/` | 同版本独立 `@deepseek-ai/dsh` + Playwright Chrome | 宿主装载、`demo_echo` 工具对话与热重载、前端示例行、插件页、配置页保存/校验、浏览器控制台 0 error | 全程隔离 `~/.dsh` 与插件仓库/worktree |

## 2. 轮询脚本输出与退出契约（宪章原则 VII）

### PollingScriptConfig（公共参数与约束）

| Field | Type | Constraints |
| --- | --- | --- |
| `PollingScriptConfig.interval` | integer (seconds) | `>= 1`；`wait-pr-checks.sh` 与 `wait-ci-run.sh` 默认 `15`；`wait-pr-merge.sh` 前 300s 为 `10`，之后为 `30` |
| `PollingScriptConfig.maxErrors` | integer | `>= 1`，默认 `5`；连续 `gh` 查询失败达到上限时输出错误并退出 `1`，成功后归零 |
| `PollingScriptConfig.ghBin` | string | 由环境变量 `WORKTREE_GH` 指定，默认 `gh` |
| `PollingScriptConfig.signature` | string | 每轮由排序后的检查/状态字段构造；与上一轮相同时输出 `0` 行，变化时输出 `1` 行 |

### 各脚本状态与退出码

| 脚本 | 输入 | 启动输出 | 状态变化输出 | 终态输出与退出码 |
| --- | --- | --- | --- | --- |
| `wait-pr-checks.sh` | `[--interval N] <PR>` | `[wait-pr-checks] waiting for PR #<PR> checks (interval=<N>s)` | 无检查时打印 1 次 `no checks reported yet`；有检查时按签名变化打印 `<pass>/<total> passed, <pending> pending` | 全部 `pass`/`skipping` → 打印 `PASS: <total> check(s) completed` 退出 `0`；任一 `fail`/`cancel` → 逐项打印 `FAILED: <name> (<state>) <link>` 退出 `1`；连续错误超限 → 打印 `ERROR: ...` 退出 `1` |
| `wait-pr-merge.sh` | `<PR>` | stderr 打印 `[wait-pr-merge] waiting for PR #<PR> merge/feedback (baseline=<N>)` | stderr 在 `mergeable`/`reviewDecision` 变化时打印 1 行 | stdout 打印终态令牌 `MERGED` / `CLOSED <mergedAt>` / `CONFLICTING` / `FEEDBACK` 并退出 `0`；连续错误超限 → stderr 打印 `ERROR: ...` 退出 `1` |
| `wait-ci-run.sh` | `[--interval N] <run-id>` | `[wait-ci-run] waiting for run #<id> (interval=<N>s)` | `status` 变化时打印 `[wait-ci-run] <name>: <status>` | `completed` 且 `conclusion` 为 `success`/`skipped`/`neutral` → 打印 `PASS: <name> (<conclusion>) <url>` 退出 `0`；其他 `conclusion` → 打印 `FAILED: <name> (<conclusion>) <url>` 退出 `1` |

## 3. 实机测试四重隔离目录拓扑

| Entity / Path | Location | Invariants |
| --- | --- | --- |
| `IsolatedHostCache.root` | `${RDT_HOST_CACHE:-<tmpdir>/dsh-rdt-host}/dsh-<lockedVersion>` | MUST NOT overlap `~/.dsh`、插件仓库或主仓库；版本 MUST 与 `package.json` 全部 `@deepseek-ai/dsh-*` 锁定版本严格一致 |
| `IsolatedRun.dshHome` | `${RDT_RUN_ROOT:-<tmpdir>/dsh-rdt-runs/<profile>}/dsh-home` | MUST NOT overlap `~/.dsh`、插件仓库或主仓库；独立存放 `profiles/<profile>` |
| `IsolatedRun.workspace` | `${RDT_RUN_ROOT}/test-workspace` | MUST NOT overlap 插件仓库或主仓库（含 worktree）；包含预置样本文件并注册到隔离 `test-storage/workspace.json` |
| `IsolatedRun.guiPid` | `<dshHome>/profiles/<profile>/gui.pid` | 纯正整数真实 OS PID（Windows MSYS 取 `/proc/$PID/winpid`）；由 `gui-up.sh` 写入、`gui-down.sh` 精确停止并删除 |

## 4. 文档单一归属映射（宪章原则 III）

| 主题 | 唯一归属文档 | 其他文档引用方式 |
| --- | --- | --- |
| 五项测试原则、交付门禁、脚本输出克制原则与 Spec 阶段测试门禁表 | `.specify/constitution.md` | 技能与 `docs/` 仅放链接引用，不复述细则 |
| 本地命令、测试文件清单、worktree 与轮询脚本清单、文件地图 | `docs/development.md` | `AGENTS.md` 索引链接 |
| 隔离实机测试四项约束、执行步骤与环境变量 | `.dsh/skills/real-device-test/SKILL.md` | `docs/development.md`、`docs/known-risks.md` 链接引用 |
| 国际化规范与核对方式 | `docs/i18n.md` | `docs/development.md` 链接引用 |
| 宿主版本与隔离实机已知风险 | `docs/known-risks.md` | `AGENTS.md` 索引链接 |
