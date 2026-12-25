# Quickstart: 加固工作流与实机测试脚本

## 前置条件

- 位于 `fix/042-harden-workflow-scripts` worktree 根目录。
- Node.js >= 24.9、pnpm、`git` 可用。

## 验证步骤

### 1. 语法、shebang 与可执行位检查

```sh
for f in .specify/scripts/*.sh .dsh/skills/release/scripts/*.sh .dsh/skills/real-device-test/scripts/*.sh; do
  bash -n "$f" || exit 1
  head -n 1 "$f" | grep -qx '#!/usr/bin/env bash' || { echo "bad shebang: $f"; exit 1; }
done
git ls-files -s '*.sh' | grep -v '^100755 ' && exit 1 || true
```

期望：全部脚本语法通过、首行均为 `#!/usr/bin/env bash`、索引 mode 均为 `100755`。

### 2. `finish-worktree.sh` 与 `create-worktree.sh` 隔离临时仓库验证

在临时目录构造裸远程 `origin.git` 与克隆主仓库 `repo`（包含 `.specify/scripts/`），验证：

1. 在 `repo/worktrees/001-leftover` 预先创建同名普通目录后运行 `create-worktree.sh --json --type fix --short-name leftover`：
   - 期望：退出非零，`git ls-remote --heads origin` 无 `fix/001-leftover`。
2. 对未注册目录 `repo/worktrees/001-leftover` 运行 `finish-worktree.sh --json --merged --path <path>`：
   - 期望：退出码 `1`，报错非已注册 worktree，原目录和主仓库 `main` 均不受影响。
3. 正常创建 worktree 后运行 `finish-worktree.sh --json --merged --path <wt>`：
   - 期望：退出码 `0`，输出合法 JSON（`REMOTE_DELETED: true`），worktree、本地分支与远程分支均已删除。
4. 正常创建 worktree 后破坏远程 URL 模拟远程删除失败，再运行 `finish-worktree.sh --json --merged --path <wt>`：
   - 期望：本地 worktree 与分支清理完毕，退出码 `5`，JSON `WARNINGS` 非空。

### 3. `wait-pr-merge.sh`、`wait-pr-checks.sh`、`wait-ci-run.sh` 桩脚本验证

用临时目录构造模拟 `WORKTREE_GH` 桩脚本，验证：

1. `wait-pr-merge.sh`：
   - 初始 `reviewDecision: "CHANGES_REQUESTED"` + 1 条人类评论 → 轮询中新增 bot 评论（`login: "codecov[bot]"`）→ 仍继续等待 → 最终变为 `MERGED`，输出 `MERGED` 并退出 `0`。
   - 初始 `reviewDecision: ""` → 轮询中变为 `CHANGES_REQUESTED` → 输出 `FEEDBACK` 并退出 `0`。
   - 初始 `reviewDecision: "CHANGES_REQUESTED"` → 轮询中新增一条作者本人/人工评论 → 输出 `FEEDBACK` 并退出 `0`。
2. `wait-pr-checks.sh`：
   - 无检查 → 重复 pending（验证未变化周期输出 0 行）→ pass，退出 `0`；fail-fast 退出 `1`。
3. `wait-ci-run.sh`：
   - queued → in_progress → completed/success，退出 `0`；completed/failure 退出 `1`。
4. 核对三个脚本循环体内各仅出现 1 次 `node -e`。

### 4. `real-device-test` 脚本验证

```sh
.dsh/skills/real-device-test/scripts/setup-env.sh --help
.dsh/skills/real-device-test/scripts/gui-up.sh --help
.dsh/skills/real-device-test/scripts/gui-down.sh --help
```

期望：三个命令均输出用法并以 `0` 退出。

验证简化调用链路与 `--clean`（使用独立临时 `RDT_RUN_ROOT`）：

```sh
eval "$(.dsh/skills/real-device-test/scripts/setup-env.sh --export)"
eval "$(.dsh/skills/real-device-test/scripts/gui-up.sh)"
.dsh/skills/real-device-test/scripts/gui-down.sh --clean
```

期望：
- `setup-env.sh --export` 默认取当前目录作为仓库并导出全部 `RDT_*` 与 `DSH_HOME`。
- `gui-up.sh` 默认取 `$RDT_PROFILE` 启动隔离 GUI 并导出 `RDT_GUI_URL`、`RDT_GUI_PID`。
- `gui-down.sh --clean` 停止 GUI 进程并删除 `$RDT_RUN_ROOT`，确认该目录已不存在。
- 将 `RDT_RUN_ROOT` 设为仓库路径或 `~/.dsh` 时，`gui-down.sh --clean` 拒绝执行并退出非零。

### 5. 交付门禁

```sh
pnpm format && pnpm run full-check
```

期望：退出码为 `0`。
