# Implementation Plan: 处理全部 PR 轮询异常

**Branch**: `fix/043-pr-polling-exceptions` | **Date**: 2026-12-26 | **Spec**: [spec.md](./spec.md)

## Summary

升级 `.specify/scripts/wait-pr-checks.sh`、`.specify/scripts/wait-pr-merge.sh` 与 `.dsh/skills/speckit-worktree-finish/SKILL.md`，消除「只轮询 CI 和 comment」的盲区。两个轮询脚本在每轮单次 `node -e` 解析中统一覆盖全部 PR 终态与异常（`MERGED`、`CLOSED`、`BASE_MISMATCH`、`CONFLICTING`、`DRAFT`、`BEHIND`、`FEEDBACK`、`FAILED`/`CHECKS_FAILED`、`BLOCKED`），同步更新 `docs/development.md` 与 `CHANGELOG.md`。

## Technical Context

**Language/Version**: Bash (`#!/usr/bin/env bash`, Git Bash / POSIX) + Node.js >= 24.9 (`node:fs`, `node:child_process`)

**Primary Dependencies**: `gh` CLI (overrideable via `WORKTREE_GH`), `git` CLI

**Storage**: 临时会话目录 `$TMP_DIR` (`baseline.json`, `state.json`, `view.json`, `checks.json`, `err.txt`)

**Testing**: 隔离临时 git 仓库与 `WORKTREE_GH` 桩脚本验证（按宪章原则 II 不在 `tests/` 新增 shell 脚本 vitest 用例）；仓库门禁 `pnpm format && pnpm run full-check`

**Target Platform**: Windows (Git Bash / MSYS2) 与 POSIX (Linux / macOS)

**Project Type**: 模板工作流脚本与 Spec Kit skill

**Performance Goals**: 未变化周期零输出、零冗余 `git fetch`、每轮最多启动 1 次 Node 进程

**Constraints**: 遵守宪章原则 II、III、IV、V、VII；脚本保持 LF 行尾与 `100755` 可执行位

**Scale/Scope**: 2 个轮询脚本、1 个 skill 文档、1 处开发者文档条目、1 条 CHANGELOG 记录

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 检查结果 | 说明 |
| --- | --- | --- |
| I. 宿主依赖版本 | 通过 | 不改动 `package.json`、`pnpm-workspace.yaml` 或任何依赖 |
| II. 测试原则 | 通过 | 变更限定在工作流 shell 脚本与文档，不编写测试 shell 脚本的 vitest 用例，改用 `WORKTREE_GH` 桩脚本与临时 git 仓库完成完整边界验证 |
| III. 文档结构 | 通过 | 只更新归属文档 `docs/development.md` 中的脚本职责条目与 `CHANGELOG.md` `## Unreleased`；skill 与文档不相互复述 |
| IV. 质量门禁 | 通过 | 收尾执行 `pnpm format && pnpm run full-check` 并保证退出码 0 |
| V. 公开引用 | 通过 | 仅使用仓库内相对路径与标准工具说明，无本机路径或私网 URL |
| VI. 前端 UI 风格 | 不适用 | 不涉及前端 UI 变更 |
| VII. 脚本输出克制 | 通过 | 启动 1 行、状态变化 1 行、未变化周期 0 行、终态/错误超限输出清晰结论；不调用 `--watch` |

## Project Structure

### Documentation (this feature)

```text
specs/043-pr-polling-exceptions/
├── spec.md              # 需求规格
├── research.md          # 仓库调研与技术决策
├── plan.md              # 本实现计划
├── data-model.md        # PR 快照、基线与异常状态模型
├── quickstart.md        # 可运行的桩脚本与临时仓库验收步骤
└── tasks.md             # 任务拆分（/speckit-tasks 生成）
```

### Source Code (repository root)

```text
.specify/scripts/
├── wait-pr-checks.sh    # 升级：CI 轮询同步监测全部 PR 异常
└── wait-pr-merge.sh     # 升级：合并轮询覆盖 BEHIND、CHECKS_FAILED、DRAFT、BLOCKED、BASE_MISMATCH 等全部异常
.dsh/skills/speckit-worktree-finish/
└── SKILL.md             # 升级：第 6/7 步全量异常处置与远程分支头同步
docs/
└── development.md       # 更新两脚本职责说明
CHANGELOG.md             # 补充 ## Unreleased 条目
```

**Structure Decision**: 沿用既有 `.specify/scripts/` 与 `.dsh/skills/speckit-worktree-finish/` 布局，不新增额外脚本文件，保持外部调用路径稳定。

## Complexity Tracking

无偏离宪章条款。
