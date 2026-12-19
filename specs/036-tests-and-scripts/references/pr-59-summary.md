# Reference: dsh-plugin-practical-tool-bundle PR #59

- **Source URL**: https://github.com/FanetheDivine/dsh-plugin-practical-tool-bundle/pull/59
- **Head Commit**: `a97e7f1260a1db1a700e8323f0963489ea38649c`
- **Title**: `test: refactor test suite and upgrade constitution to v3.0.0`
- **Fetched**: 2026-12-20

## Summary of Changes in PR #59

1. **Constitution v3.0.0 (`.specify/constitution.md`)**
   - Principle II redefined as「测试原则（不可协商）」with 5 rules:
     1. 只测试插件行为：范围限于插件自身行为与最小发布防线（`package-pack`、`dependency-versions`），禁止测试 `README.md`、仓库或工作流 shell 脚本、静态文案与标点风格、CSS 源码字面值、提示词与默认值原文复述、历史已删功能名否定断言。
     2. 函数单测聚焦输入输出与边界：纯 Node 环境测试后端与前端纯逻辑函数，禁止假 DOM、`renderToStaticMarkup` 静态 HTML 冒充交互、假 HTTP 路由胶水、自指断言与测 mock 自身。
     3. 零环境假设：禁止探测宿主机软件、禁止因 OS/权限静默跳过断言、禁止用真实 `setTimeout` 控制并发时序；依赖外部能力用显式依赖注入或隔离临时目录，并发用异步栅栏或假时钟，用例结束后还原全局状态。
     4. 前端与前后端通信实机验证：使用真实 DSH 加载当前插件执行端到端测试，满足四项硬性隔离约束（同版本独立 `@deepseek-ai/dsh`、独立 `DSH_HOME` 不触碰 `~/.dsh`、独立 profile 与独立 `test-workspace`、禁止使用项目仓库或 worktree 作为工作区）。
     5. 发布内容回归与宿主升级提醒：`package-pack` 结合全量产物新鲜度校验回归进出包清单；`dsh` 版本变更后提醒执行实机测试。
   - Principle IV updated: 日常局部验证 `pnpm format && pnpm check`；交付与合并门禁 `pnpm format && pnpm run full-check`。
   - Governance added「Spec 阶段测试门禁」table covering `specify`/`clarify`, `plan`, `tasks`, `analyze`/`converge`, `implement`, `worktree-finish`.
   - Removed `Tests are OPTIONAL` from `.specify/templates/tasks-template.md` and `.dsh/skills/speckit-tasks/SKILL.md`; updated `.dsh/skills/speckit-worktree-finish/SKILL.md` to reference Constitution Principle IV / II.

2. **Test Suite & Build Product Single Source of Truth**
   - Deleted non-plugin script, static metadata/copy, fake DOM, and bundle eval tests (`gui-up.test.ts`, `sync-main.test.ts`, `worktree-extension.test.ts`, `release-archive.test.mjs`, `metadata.test.ts`, `client-bundle.test.ts`, etc.).
   - Exported `HOST_ENTRIES` and `CLIENT_BUNDLE_FILES` from `tsdown.config.ts`.
   - Updated `tests/support/dist-freshness.ts` to derive `expectedBuildProducts()` from `tsdown.config.ts` and `package.json` `exports`.
   - Simplified `tests/package-pack.test.ts` to validate tarball inclusion/exclusion boundaries using `expectedBuildProducts()` and `package.json` `exports`, removing `dist/client.js` source string checks.
   - Updated `tests/dependency-versions.test.ts` to parse `pnpm-workspace.yaml` and `pnpm-lock.yaml` with `yaml`.
   - Enabled `clearMocks: true` and `restoreMocks: true` in `vitest.config.ts`.
   - Slimmed `tests/helpers.ts` and `tests/support/primitives.ts`.

3. **Isolated Real-Device Test Suite (`.dsh/skills/real-device-test/`)**
   - `setup-env.sh`: supports `--export`, validates overlap against `~/.dsh`, repo, and primary repo (for worktrees), resolves exact `@deepseek-ai/dsh-*` version from `package.json`, installs isolated `@deepseek-ai/dsh` into `<tmpdir>/dsh-rdt-host/dsh-<ver>`, creates isolated `DSH_HOME`, profile, and pre-populated `test-workspace`.
   - `register-workspace.mjs`: enforces non-overlap with `~/.dsh` and plugin repo, cross-platform path formatting.
   - `gui-up.sh`: requires isolated `DSH_HOME` and `RDT_DSH_PKG`, refuses `~/.dsh`, invokes isolated `dsh` binary directly, checks port availability via Node `net.createServer()`, records real Windows/POSIX PID into `gui.pid`, strips ANSI sequences when parsing URL/token, cleans up on failure.
   - `gui-down.sh`: newly added; stops only the PID recorded in `gui.pid` using `MSYS_NO_PATHCONV=1 tasklist/taskkill` on Windows or `kill` on POSIX.
   - `mock-provider.mjs`: requires `RDT_DSH_PKG`, refuses fallback to global `dsh`.
   - `run-test.mjs` & `browser-test.mjs`: verify isolation invariants and console zero-error assertions.
