# Quickstart: 模板测试体系、实机隔离与工作流脚本验证

## 1. 全量质量门禁（单测 + 构建 + 产物测试）

```sh
pnpm install
pnpm format && pnpm run full-check
```

预期结果：
- 退出码 `0`。
- `test:code` 仅包含 `plugin`、`config-form`、`tool-schema`、`dist-freshness`、`pack-report`、`dependency-versions` 六个测试文件，零 shell 脚本、零静态文案、零 `renderToStaticMarkup`、零 `makeClientCtx`。
- `test:dist` 执行 `package-pack.test.ts`，通过单一事实源覆盖全部构建产物与进出包边界。

## 2. 轮询脚本克制输出验证（非 TTY 管道 + 模拟 `WORKTREE_GH`）

在临时目录构造模拟 `gh` 脚本，模拟「无检查 → 连续 3 次 pending → 1 次状态变化 → 全部 pass」以及「fail-fast」与「连续错误超限」场景：

```sh
# 分别用管道运行以模拟非 TTY 后台任务：
WORKTREE_GH="<mock-gh>" bash .specify/scripts/wait-pr-checks.sh --interval 1 123 | cat
WORKTREE_GH="<mock-gh>" bash .specify/scripts/wait-pr-merge.sh 123 | cat
WORKTREE_GH="<mock-gh>" bash .specify/scripts/wait-ci-run.sh --interval 1 999 | cat
```

预期结果：
- 输出不含任何 `Refreshing ...` 或 `Press Ctrl+C`。
- 连续重复 `pending` 轮询期间输出 `0` 行。
- 启动、状态变化与终态各输出 `1` 行清晰信息。
- 通过退出 `0`，失败或连续错误超限退出非 `0`。

## 3. 四重隔离 DSH 实机端到端验证

前置条件：已运行 `pnpm format && pnpm run full-check` 且本机已安装 Chrome。

```sh
# 1) 搭建四重隔离环境并导出隔离环境变量
eval "$(bash .dsh/skills/real-device-test/scripts/setup-env.sh --export "$(pwd)" "rdt-$(date +%Y%m%d-%H%M%S)")"

# 2) 后端装载与热重载用例（A1, B1-B5）
(cd "$RDT_PROFILE_DIR" && node run-test.mjs)

# 3) 启动隔离 GUI 并执行浏览器用例（C1-C5 + 控制台 0 error）
eval "$(bash .dsh/skills/real-device-test/scripts/gui-up.sh "$RDT_PROFILE")"
node .dsh/skills/real-device-test/scripts/browser-test.mjs

# 4) 精确停止隔离 GUI 进程并验证无残留
bash .dsh/skills/real-device-test/scripts/gui-down.sh "$RDT_PROFILE"
```

预期结果：
- `setup-env.sh` 独立安装与 `package.json` 锁定版本一致的 `@deepseek-ai/dsh@0.2.2-rc.5`，创建独立 `DSH_HOME`、独立 profile 与独立非仓库 `test-workspace`。
- `run-test.mjs` 与 `browser-test.mjs` 全部用例 PASS，退出码 `0`，浏览器 `console.error` 与 `pageerror` 为 `0`。
- `gui-down.sh` 停止 `gui.pid` 对应进程树并删除 `gui.pid`。
- 本机 `~/.dsh` 与项目仓库 `git status` 均无任何改动。
