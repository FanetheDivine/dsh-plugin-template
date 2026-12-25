# Changelog

## Unreleased

### Fixed

- 升级 `.specify/scripts/wait-pr-checks.sh`、`.specify/scripts/wait-pr-merge.sh` 与 `.dsh/skills/speckit-worktree-finish/SKILL.md`：CI 等待与合并等待阶段同步监测冲突（`CONFLICTING`）、未同步最新主分支（`BEHIND`）、CI 失败（`CHECKS_FAILED`）、`DRAFT`、`BLOCKED`、`BASE_MISMATCH`、`CLOSED`、`MERGED` 与 `FEEDBACK`（过滤无正文 `APPROVED` 并检测正文编辑）
