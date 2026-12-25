# Implementation Plan: 加固工作流与实机测试脚本

**Branch**: `fix/042-harden-workflow-scripts` | **Date**: 2026-12-25 | **Spec**: [spec.md](./spec.md)

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

加固 `.specify/scripts/` 与 `.dsh/skills/` 中的工作流和实机测试脚本：`finish-worktree.sh` 增加已注册 worktree 校验、长路径移除、带重试回退删除与先本地后远程的清理顺序；`create-worktree.sh` 在远程占号前检查目标目录避免孤儿分支；`wait-pr-merge.sh` 修复 `CHANGES_REQUESTED` 重启循环与 bot 评论过滤，并与 `wait-pr-checks.sh`、`wait-ci-run.sh` 统一合并为每轮单次 Node 解析；`real-device-test` 三脚本统一 shebang 与 `--help`、支持默认参数与 `gui-down.sh --clean`，同步更新 skill 文档。

## Technical Context

**Language/Version**: Bash、Node.js >= 24.9（脚本内嵌 JSON 与文件系统逻辑）、Markdown

**Primary Dependencies**: 无新增依赖；沿用 `git`、`gh`、`node`

**Storage**: N/A

**Testing**: 遵循宪章原则 II，不在 `tests/` 中新增 shell 脚本单测；采用隔离临时 git 仓库、模拟 `WORKTREE_GH` 桩脚本与直接执行实机脚本验证，收尾执行 `pnpm format && pnpm run full-check`

**Target Platform**: Windows Git Bash、Linux、macOS

**Project Type**: DSH 插件模板仓库

**Performance Goals**: 轮询脚本每轮状态解析仅启动 1 次 Node 进程

**Constraints**: 保持现有位置参数与 JSON 输出键向后兼容；遵守宪章原则 V（公开/仓库相对路径）与原则 VII（克制输出）；全部 `.sh` 脚本保持 LF 行尾与 `100755` 索引 mode

**Scale/Scope**: 8 个 shell 脚本与 2 个 skill 文档（必要时同步 `speckit-worktree-finish/SKILL.md`）

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 结论 | 说明 |
| --- | --- | --- |
| I. 宿主依赖版本 | N/A | 不修改 `package.json` 或 `pnpm-workspace.yaml` 依赖。 |
| II. 测试原则 | PASS | 范围：仅改仓库工作流与实机测试脚本及 skill 文档，不改动插件行为。单测：不新增，遵守禁止测试 shell 脚本规则。确定性：验证步骤全部使用隔离临时目录与桩脚本。实机验证：不改动插件前端 UI、DOM 或宿主通信，仅执行实机脚本 CLI 生命周期验证。发布回归：不修改进包资产，由 `pnpm run full-check` 回归 `package-pack` 与 `dist-freshness`。 |
| III. 文档结构 | PASS | 同步更新 `.dsh/skills/real-device-test/SKILL.md` 与 `references/pitfalls.md`，单一归属不变。 |
| IV. 质量门禁 | PASS | 交付前通过 `pnpm format && pnpm run full-check`。 |
| V. 公开引用 | PASS | 所有文档与脚本路径为仓库相对路径或占位符。 |
| VI. 前端 UI 风格 | N/A | 无界面变更。 |
| VII. 脚本输出克制 | PASS | 轮询脚本维持启动 1 行、状态变化 1 行、未变化 0 行与终态 1 行，不引入周期性全表刷新。 |

**函数边界清单**: 无插件源码函数变更。脚本边界如下：

- `finish-worktree.sh`：未注册路径拒绝、主工作区拒绝、脏工作区/未推送拒绝、正常 `--merged`/`--abandon`、远程删除失败退出码 `5` 与 `WARNINGS`、`fs.rmSync` 重试。
- `create-worktree.sh`：目标目录已存在时零远程占号残留、正常占号创建、`--dry-run`。
- `wait-pr-merge.sh`：初始 `CHANGES_REQUESTED` 继续等待、新转 `CHANGES_REQUESTED` 触发 `FEEDBACK`、bot 评论过滤、人工/作者评论触发 `FEEDBACK`、合并/关闭/冲突终态、连续错误超限。
- `wait-pr-checks.sh` / `wait-ci-run.sh`：空检查/进行中/通过/失败/解析错误/查询错误，每轮单次 Node 调用。
- `setup-env.sh` / `gui-up.sh` / `gui-down.sh`：`--help`、默认 `$PWD` 与 `--profile`、缺省 `RDT_PROFILE`、`--clean` 隔离校验与删除（含无 `gui.pid` 场景）。

**隔离实机场景**: 在临时 `RDT_RUN_ROOT` 下执行简化命令链路（`setup-env.sh --export` → `gui-up.sh` → `gui-down.sh --clean`），验证隔离目录自动清理且不触碰 `~/.dsh` 与仓库。

## Project Structure

### Documentation (this feature)

```text
specs/042-harden-workflow-scripts/
├── spec.md
├── research.md
├── plan.md
├── quickstart.md
└── tasks.md
```

### Source Code (repository root)

```text
.specify/scripts/
├── create-worktree.sh
├── finish-worktree.sh
├── wait-pr-checks.sh
└── wait-pr-merge.sh

.dsh/skills/
├── release/scripts/
│   └── wait-ci-run.sh
└── real-device-test/
    ├── SKILL.md
    ├── references/pitfalls.md
    └── scripts/
        ├── setup-env.sh
        ├── gui-up.sh
        └── gui-down.sh
```

**Structure Decision**: 仅就地修改上述现有脚本与文档，不新增模块或外部依赖。

## Complexity Tracking

无。
