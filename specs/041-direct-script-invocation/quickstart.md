# Quickstart: 脚本调用示例改为直接执行

## 前置条件

- 位于 `docs/041-direct-script-invocation` 分支的 worktree 根目录。
- Node.js 与 pnpm 满足 `package.json` 要求。

## 验证步骤

1. 检查仓库内不再存在以 `bash` 调用仓库 `.sh` 脚本的命令示例：

   ```sh
   git grep -n -E 'bash[[:space:]]+[^[:space:]]+\.sh' -- . ':!specs/041-direct-script-invocation'
   ```

   期望：无匹配，退出码 1。

2. 检查全部 `.sh` 脚本的 Git 索引 mode 均为 `100755`：

   ```sh
   git ls-files -s '*.sh'
   ```

   期望：每行均以 `100755` 开头。

3. 直接执行脚本，确认 shebang 与可执行位生效：

   ```sh
   .specify/scripts/sync-main.sh --help
   .specify/scripts/sync-baseline.sh --help
   .specify/scripts/wait-pr-checks.sh --help
   .specify/scripts/wait-pr-merge.sh --help
   .dsh/skills/release/scripts/wait-ci-run.sh --help
   .dsh/skills/release/scripts/wait-npm-version.sh --help
   ```

   期望：均输出用法并以 0 退出，不出现 `Permission denied` 或 `command not found`。

4. 触发缺少参数的用法提示：

   ```sh
   .dsh/skills/real-device-test/scripts/setup-env.sh </dev/null
   .dsh/skills/real-device-test/scripts/gui-up.sh
   .dsh/skills/real-device-test/scripts/gui-down.sh
   ```

   期望：输出用法提示，其中命令使用从仓库根目录可直接执行的路径，不出现 `bash` 前缀；退出码为 1。

5. 执行文档中的直接调用链路：

   ```sh
   eval "$(.dsh/skills/real-device-test/scripts/setup-env.sh --export "$(pwd)" "rdt-check")"
   eval "$(.dsh/skills/real-device-test/scripts/gui-up.sh "$RDT_PROFILE")"
   .dsh/skills/real-device-test/scripts/gui-down.sh "$RDT_PROFILE"
   ```

   期望：三条命令均正常执行，`gui-up.sh` 输出 GUI 地址，`gui-down.sh` 停止对应进程并退出 0。

6. 运行交付门禁：

   ```sh
   pnpm format && pnpm run full-check
   ```

   期望：退出码为 0。

## 预期结果

- 文档示例、脚本提示与脚本内部调用均直接执行 `.sh` 脚本。
- 全部 `.sh` 脚本为 `100755`。
- `pnpm format && pnpm run full-check` 通过。
