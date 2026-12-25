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
