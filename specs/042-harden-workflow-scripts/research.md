# Research: 加固工作流与实机测试脚本

## Repository Findings

- `.specify/scripts/finish-worktree.sh`：
  - 第 47-54 行检查 `$WT_PATH` 为目录后直接运行 `git -C "$WT_PATH" rev-parse --abbrev-ref HEAD`，未校验 `$WT_PATH` 是否为 `git worktree list --porcelain` 中已注册的 linked worktree。部分清理失败后重跑时，git 会向上回退到主仓库，将 `BRANCH_NAME` 识别为 `main`。
  - 第 57-73 行在 `--merged` 模式下先删除远程分支，再执行本地清理。
  - 第 76 行 `git -C "$MAIN_WORKTREE" worktree remove --force "$WT_PATH" 2>/dev/null` 丢弃了 stderr，且未启用 `core.longpaths=true`。
  - 第 80 行回退 `node -e "require('fs').rmSync(process.argv[1], {recursive:true, force:true})"` 未设置 `maxRetries` 与 `retryDelay`，Windows 下遇到短暂句柄占用直接抛出 `EPERM`。
  - 文件顶部注释已说明远程步骤失败在本地清理后以退出码 `5` 退出并写入 `WARNINGS`，目前仅 `--abandon` 路径遵守该约定。
- `.specify/scripts/create-worktree.sh`：
  - 第 178 行推送远程占号分支，第 212 行才检查 `[[ -e "$WORKTREE_PATH" ]]`。本地残留同名目录时会直接 `die`，未调用 `release_claim "$BRANCH_NAME"`，在远程留下孤儿占号分支。
- `.specify/scripts/wait-pr-merge.sh`、`.specify/scripts/wait-pr-checks.sh`、`.dsh/skills/release/scripts/wait-ci-run.sh`：
  - `wait-pr-merge.sh` 第 78-88 行仅记录 `reviews.length + comments.length` 作为基线，未记录初始 `reviewDecision`。第 135 行直接判断 `reviewDecision === "CHANGES_REQUESTED"`，导致 PR 处于变更请求状态时重启等待会在首轮立即退出。
  - `wait-pr-merge.sh` 第 86 行与第 126-127 行未过滤 bot 评论；在单人维护仓库中，仓库所有者会在自己的 PR 下评论，因此需保留人工（含 PR 作者）评论触发 `FEEDBACK`，仅过滤 bot 评论。
  - 三个轮询脚本每轮循环各自执行 3 到 4 次 `node -e` 子进程来解析同一份 JSON，在 Windows Git Bash 下有重复进程启动开销。
- `.dsh/skills/real-device-test/scripts/` 与文档：
  - `setup-env.sh`、`gui-up.sh`、`gui-down.sh` 第 1 行使用硬编码 `#!/bin/bash`，且不支持 `-h | --help`；仓库其余 `.sh` 脚本均使用 `#!/usr/bin/env bash` 并支持 `-h | --help`。
  - `setup-env.sh` 第 40 行将仓库路径设为必填位置参数，导致 `.dsh/skills/real-device-test/SKILL.md` 第 36 行与 `references/pitfalls.md` 第 12 行需要传入 `"$(pwd)"` 与时间戳 profile。
  - `gui-up.sh` 第 7 行与 `gui-down.sh` 第 6 行要求显式传入 `<profile名>`，未回落到环境变量 `RDT_PROFILE`。
  - `gui-down.sh` 仅停止 GUI 进程并删除 `gui.pid`，清理 `$RDT_RUN_ROOT` 需要额外手动执行 `rm -rf "$RDT_RUN_ROOT"`。
- 宪章约束（`.specify/constitution.md`）：
  - 原则 II：禁止在 `pnpm test:code` 中测试仓库或工作流 shell 脚本；本次不新增 vitest 单测，通过隔离临时仓库、模拟 `gh` 桩脚本与实际脚本执行验证。
  - 原则 IV：交付前运行 `pnpm format && pnpm run full-check`。
  - 原则 V：脚本与文档仅使用仓库内相对路径或公开引用。
  - 原则 VII：所有脚本保持非 TTY 安全的克制输出，轮询脚本在状态未变化周期输出 0 行。

## Technical Decisions

### Decision 1: `finish-worktree.sh` 已注册校验与清理顺序

- **Decision**: 从 `git -C "$WT_PATH" worktree list --porcelain` 解析全部 `worktree` 条目，用 `(cd "$entry" && pwd)` 统一规范化路径，拒绝第一项（主工作区）和未匹配任何关联 worktree 的路径。`--merged` 模式在前置校验后先删本地 worktree（`git -c core.longpaths=true worktree remove --force`，stdout 重定向到 stderr，保留 stderr；失败后回退 `fs.rmSync(..., { recursive: true, force: true, maxRetries: 5, retryDelay: 500 })` 并 `worktree prune`）和本地分支，最后删远程分支；远程失败记入 `WARNINGS` 并退出 `5`。
- **Rationale**: 规范化比较兼容 Windows Git Bash 的 `D:/` 与 `/d/` 路径差异；本地先清理可避免远程已删而本地残留的不一致状态；`WARNINGS` 与退出码 `5` 与文件顶部注释及 `--abandon` 模式保持一致。
- **Alternatives considered**:
  - 仅靠 `[[ -f "$WT_PATH/.git" ]]` 判断：半删除目录若残留 `.git` 文件仍会通过，不如比对 `git worktree list --porcelain` 权威。
  - 保持远程先删：本地长路径或瞬时占用失败时会造成远程分支已删但本地残留，重试困难。

### Decision 2: `create-worktree.sh` 占号前路径检查与回收

- **Decision**: 在占号循环内、创建本地分支与推送远程前校验 `[[ ! -e "$MAIN_WORKTREE/worktrees/$FEATURE_NAME" ]]`；占号后任何步骤失败均调用 `release_claim "$BRANCH_NAME"`。
- **Rationale**: 在产生任何远程副作用前拦截本地目录冲突，保证失败后零残留。
- **Alternatives considered**:
  - 将 `worktrees/` 目录纳入最大编号计算：会把已删除或废弃的残留目录误算作有效 spec 编号，隐藏本地垃圾目录问题。

### Decision 3: `wait-pr-merge.sh` 反馈基线与单次 Node 解析协议

- **Decision**: 基线同时采集 `reviewDecision` 与过滤 bot 后的 `reviews + comments` 总数。bot 判定为 `author.is_bot === true` 或 `author.login` 匹配 `/\[bot\]$/i`，保留 PR 作者/仓库所有者评论触发 `FEEDBACK`。三个轮询脚本每轮循环只调用一次 `node -e`，以按行输出的简单协议（首行为 `kind`，后续行为字段或已格式化输出行）交由 bash `read` 消费。
- **Rationale**: 解决 `CHANGES_REQUESTED` 状态重启死循环，兼容单人维护者在自己 PR 下留言的工作流，同时将 Windows 下每轮 Node 进程启动次数从 3-4 次降为 1 次。
- **Alternatives considered**:
  - 忽略 PR 作者评论：在单人维护仓库中会导致仓库所有者在自己 PR 下留言时无法触发 `FEEDBACK`。
  - 全部轮询脚本改用 Node 重写：改动面大且改变 `.sh` 入口约定，单次 `node -e` 已足够消除重复进程启动开销。

### Decision 4: `real-device-test` 脚本参数兼容与 `--clean` 隔离校验

- **Decision**: 三个脚本统一采用 `#!/usr/bin/env bash` 与 `-h | --help`。`setup-env.sh` 仓库路径默认 `$PWD`，新增 `--profile <name>` 选项并保留 `[<repo> [profile]]` 位置参数兼容；`gui-up.sh` 与 `gui-down.sh` 缺省 profile 取 `$RDT_PROFILE`。`gui-down.sh --clean` 在停进程（或确认无 `gui.pid`）后，用 Node 校验 `$RDT_RUN_ROOT` 非根目录、包含 `$DSH_HOME` 且不与 `~/.dsh`、`os.homedir()`、`$RDT_REPO` 或当前 git 仓库（含主仓库）重叠，再以带重试的 `fs.rmSync` 删除。
- **Rationale**: 简化常用命令的同时保持向后兼容，`--clean` 沿用四重隔离不变量防止误删宿主或仓库目录。
- **Alternatives considered**:
  - 仅用 `rm -rf "$RDT_RUN_ROOT"`：缺少隔离校验且 Windows 停进程后易遇到瞬时 `EPERM`。

