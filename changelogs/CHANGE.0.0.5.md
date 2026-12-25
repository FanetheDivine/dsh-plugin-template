# Changelog

## [0.0.5] - 2026-12-25

## Unreleased

### Changed

- 简化并统一 `.dsh/skills/real-device-test/scripts/` 脚本：`setup-env.sh`、`gui-up.sh`、`gui-down.sh` 统一使用 `#!/usr/bin/env bash` 并支持 `--help`；`setup-env.sh` 仓库路径默认取当前目录并支持 `--profile`；`gui-up.sh` 与 `gui-down.sh` 默认取 `RDT_PROFILE`；`gui-down.sh` 新增 `--clean` 校验隔离不变量后删除 `RDT_RUN_ROOT`；同步更新 `SKILL.md` 与 `pitfalls.md`
- 合并 `.specify/scripts/wait-pr-merge.sh`、`wait-pr-checks.sh` 与 `.dsh/skills/release/scripts/wait-ci-run.sh` 每轮循环为单次 Node 解析
- 文档示例、脚本提示与脚本内部调用统一直接执行 `.sh` 脚本，移除 `bash` 前缀；补齐 6 个脚本的 Git 可执行位；修正失效的 `wait-ci-run.sh` 示例路径与用法提示路径

### Fixed

- `.specify/scripts/finish-worktree.sh` 校验目标为已注册关联 worktree、启用 `core.longpaths=true` 并保留错误输出、为回退 `fs.rmSync` 增加重试，并将 `--merged` 调整为先本地清理后删远程分支（远程失败记录 `WARNINGS` 并退出 `5`）
- `.specify/scripts/create-worktree.sh` 在推送远程占号前检查目标 worktree 目录是否存在，避免本地冲突产生远程孤儿占号分支
- `.specify/scripts/wait-pr-merge.sh` 基线记录初始 `reviewDecision` 避免已有 `CHANGES_REQUESTED` 时重启循环，并过滤 bot 评论同时保留人工评论触发 `FEEDBACK`
