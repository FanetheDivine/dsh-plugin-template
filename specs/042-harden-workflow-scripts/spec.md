# Feature Specification: 加固工作流与实机测试脚本

**Feature Branch**: `fix/042-harden-workflow-scripts`

**Created**: 2026-12-25

**Status**: Draft

**变更类别**: 模板变更

**Input**: User description: "一起处理 1、2、3、4 项脚本改进：加固 finish-worktree.sh、修复 create-worktree.sh 占号残留、优化 wait-pr-merge.sh 及轮询脚本、简化并统一 real-device-test 脚本。"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 可靠清理特性 worktree（`finish-worktree.sh`） (Priority: P1)

维护者在 Windows 或 POSIX 环境下执行 `finish-worktree.sh` 清理已合并或放弃的 worktree 时，脚本校验目标为已注册的关联 worktree，在长路径或短暂文件句柄占用下可靠完成删除，并保留清晰的错误诊断信息。

**Why this priority**: Windows 下清理 worktree 失败会留下半删除目录、孤立本地分支和已删远程分支，且重跑存在误判主工作区风险。

**Independent Test**: 在临时 git 仓库中分别测试正常清理、对未注册目录拒绝执行、以及长路径/回退删除路径，验证退出码、输出与仓库状态。

**Acceptance Scenarios**:

1. **Given** `--path` 指向未注册在 `git worktree list` 中的普通目录或清理残留目录，**When** 运行 `finish-worktree.sh`，**Then** 脚本以非零退出码拒绝执行，保留原目录与主工作区 `main` 分支，输出明确错误。 `[Unit: N/A — 工作流脚本；通过隔离临时 git 仓库验证]`
2. **Given** 目标为已注册且已合并的关联 worktree，**When** 运行 `finish-worktree.sh --json --merged --path <worktree>`，**Then** 脚本启用长路径选项移除 worktree，在回退 `fs.rmSync` 时带重试机制吸收短暂 `EPERM`，先完成本地 worktree 与分支清理再删除远程分支，输出合法 JSON。 `[Unit: N/A — 工作流脚本；通过隔离临时 git 仓库验证]`
3. **Given** `git worktree remove` 失败触发回退删除，**When** 脚本进入回退分支，**Then** 原命令的错误原因输出到 stderr，不再静默丢弃。 `[Unit: N/A — 工作流脚本；通过隔离临时 git 仓库验证]`
4. **Given** `--merged` 模式本地清理完成后删除远程分支失败，**When** 脚本结束，**Then** 本地 worktree 与分支已清理干净，脚本以退出码 `5` 退出并在 `WARNINGS` 中记录失败原因。 `[Unit: N/A — 工作流脚本；通过隔离临时 git 仓库验证]`

---

### User Story 2 - 避免 `create-worktree.sh` 产生远程孤儿占号分支 (Priority: P1)

维护者在本地 `worktrees/` 残留同名目录的情况下运行 `create-worktree.sh` 时，脚本在推送远程占号前发现冲突，或在任意后续失败时回收已推送的远程占号分支，不在远程留下孤儿分支。

**Why this priority**: 占号残留会占用下一个 spec 编号并污染远程仓库分支列表。

**Independent Test**: 在隔离本地+裸远程仓库中预先创建同名残留目录后运行 `create-worktree.sh`，确认命令报错退出且远程仓库无新增分支。

**Acceptance Scenarios**:

1. **Given** 主工作区 `worktrees/<NNN>-<slug>` 已存在同名目录，**When** 运行 `create-worktree.sh --short-name <slug>`，**Then** 脚本以非零退出码报错退出，且本地和远程仓库均无新增占号分支。 `[Unit: N/A — 工作流脚本；通过隔离临时 git 仓库验证]`
2. **Given** 占号成功但在创建 worktree 前后发生异常，**When** 脚本中止，**Then** 脚本清理本地与远程占号分支。 `[Unit: N/A — 工作流脚本；通过隔离临时 git 仓库验证]`

---

### User Story 3 - 准确等待 PR 合并反馈并减少轮询开销 (Priority: P2)

维护者通过 `wait-pr-merge.sh` 等待 PR 合并或评审反馈时，已处于 `CHANGES_REQUESTED` 状态的 PR 在推送修复并重启等待后能持续等待复审；bot 评论不会误报 `FEEDBACK`；人工评论（含仓库所有者自身评论）仍正常触发 `FEEDBACK`。同时 `wait-pr-merge.sh`、`wait-pr-checks.sh`、`wait-ci-run.sh` 每轮仅启动单次 Node 解析进程。

**Why this priority**: 评审要求修改后重启等待会立刻死循环退出，bot 评论也会打断交付等待。

**Independent Test**: 使用模拟 `WORKTREE_GH` 桩脚本运行 `wait-pr-merge.sh`、`wait-pr-checks.sh` 与 `wait-ci-run.sh`，验证初始 `CHANGES_REQUESTED`、bot 评论过滤、人工评论触发、终态输出与单次 Node 解析。

**Acceptance Scenarios**:

1. **Given** PR 在启动等待时 `reviewDecision` 已为 `CHANGES_REQUESTED`，**When** 推送修复后重新运行 `wait-pr-merge.sh`，**Then** 脚本继续等待直到 PR 合并、关闭、冲突或出现新的非 bot 评审/评论，不会在首轮误报 `FEEDBACK`。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
2. **Given** PR 在启动等待时 `reviewDecision` 不是 `CHANGES_REQUESTED`，**When** 轮询期间状态变为 `CHANGES_REQUESTED`，**Then** 脚本输出 `FEEDBACK` 并退出 0。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
3. **Given** PR 轮询期间新增一条来自 bot（`login` 以 `[bot]` 结尾或 `is_bot` 为 `true`）的评论，**When** `wait-pr-merge.sh` 轮询，**Then** 脚本忽略该评论继续等待。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
4. **Given** PR 轮询期间新增一条来自人工账号（含 PR 作者/仓库所有者）的评论，**When** `wait-pr-merge.sh` 轮询，**Then** 脚本输出 `FEEDBACK` 并退出 0。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
5. **Given** `wait-pr-merge.sh`、`wait-pr-checks.sh`、`wait-ci-run.sh` 正常运行，**When** 执行每一轮状态解析，**Then** 每轮最多启动 1 次 Node 进程，且保持原则 VII 的克制输出（未变化周期输出 0 行）。 `[Unit: N/A — 轮询脚本；通过脚本检查与桩脚本验证]`

---

### User Story 4 - 简化并统一 `real-device-test` 脚本用法 (Priority: P2)

开发者运行实机测试脚本时，可在仓库根目录直接执行 `eval "$(.dsh/skills/real-device-test/scripts/setup-env.sh --export)"` 而无需手写 `"$(pwd)"` 和时间戳 profile，三个脚本统一采用 `#!/usr/bin/env bash` 并支持 `-h | --help`，`gui-down.sh` 支持 `--clean` 停止进程并安全删除隔离运行目录。

**Why this priority**: 缩短常用命令、统一仓库内脚本 CLI 约定，并免去测试结束后手动执行 `rm -rf "$RDT_RUN_ROOT"`。

**Independent Test**: 分别执行 `--help`、无位置参数 `--export`、省略 profile 的 `gui-up.sh`/`gui-down.sh` 与 `gui-down.sh --clean`，核对隔离保护与清理结果。

**Acceptance Scenarios**:

1. **Given** 用户位于插件仓库根目录，**When** 执行 `eval "$(.dsh/skills/real-device-test/scripts/setup-env.sh --export)"`，**Then** 仓库路径默认取当前目录，profile 自动生成默认值，环境变量正常导出；显式传 `<repo> [profile]` 或 `--profile <name>` 仍完全兼容。 `[Unit: N/A — 实机测试脚本；通过直接执行脚本验证]`
2. **Given** `setup-env.sh`、`gui-up.sh`、`gui-down.sh`，**When** 传入 `-h` 或 `--help`，**Then** 输出简洁用法说明并以 0 退出；脚本首行均为 `#!/usr/bin/env bash`。 `[Unit: N/A — 实机测试脚本；通过直接执行脚本验证]`
3. **Given** 当前 shell 已通过 `setup-env.sh --export` 设置 `RDT_PROFILE` 与 `RDT_RUN_ROOT`，**When** 执行 `.dsh/skills/real-device-test/scripts/gui-up.sh` 与 `.dsh/skills/real-device-test/scripts/gui-down.sh --clean`，**Then** `gui-up.sh` 默认使用 `RDT_PROFILE` 启动 GUI，`gui-down.sh --clean` 停止 GUI 进程并校验隔离不变量后删除 `$RDT_RUN_ROOT`。 `[Unit: N/A — 实机测试脚本；通过直接执行脚本验证]`
4. **Given** `RDT_RUN_ROOT` 未设置或与 `~/.dsh`、插件仓库重叠，**When** 执行 `gui-down.sh --clean`，**Then** 脚本拒绝删除并以非零退出码报错。 `[Unit: N/A — 实机测试脚本；通过直接执行脚本验证]`

---

### Edge Cases

- Windows Git Bash 下 `git worktree list --porcelain` 输出 `D:/...`，而 `pwd` 输出 `/d/...`，`finish-worktree.sh` 校验已注册 worktree 时需统一规范化路径格式。
- `finish-worktree.sh` 在 `--abandon` 与 `--merged` 模式下遇到远程分支已被 GitHub 自动删除时，继续视为正常并跳过远程删除。
- `gui-down.sh --clean` 在 `gui.pid` 不存在（GUI 未启动或已停止）时，仍继续校验并清理 `$RDT_RUN_ROOT`。
- `wait-pr-merge.sh` 初始基线读取同样过滤 bot 评论，保证基线计数与轮询计数口径一致。
- `setup-env.sh` 在仓库根目录外运行且未传路径参数时，因缺少 `package.json` 或无效配置报错退出，不触碰 `~/.dsh`。
- 所有修改的 `.sh` 脚本保持 LF 行尾与 Git 索引 `100755` 可执行位。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `finish-worktree.sh` MUST 校验 `--path` 对应目录为 `git worktree list --porcelain` 中已注册的非主关联 worktree，未注册时拒绝执行并退出 1。
- **FR-002**: `finish-worktree.sh` MUST 使用 `git -c core.longpaths=true worktree remove --force` 并保留错误输出；回退 `fs.rmSync` MUST 配置重试参数（`maxRetries` 与 `retryDelay`）。
- **FR-003**: `finish-worktree.sh --merged` MUST 在前置状态校验（工作区干净、无未推送提交）通过后，先执行本地 worktree 与分支清理，再删除远程分支；本地清理完成但远程删除失败时 MUST 记录 `WARNINGS` 并以退出码 `5` 退出。
- **FR-004**: `create-worktree.sh` MUST 在推送远程占号分支前检查目标 `worktrees/<NNN>-<slug>` 路径是否已存在；若占号后发生失败，MUST 调用 `release_claim` 清理本地与远程占号分支。
- **FR-005**: `wait-pr-merge.sh` MUST 在启动基线中记录初始 `reviewDecision` 与非 bot 的 `reviews + comments` 总数；仅当 `reviewDecision` 由非 `CHANGES_REQUESTED` 转为 `CHANGES_REQUESTED` 或新增非 bot 的 review/comment 时输出 `FEEDBACK`。
- **FR-006**: `wait-pr-merge.sh` MUST 过滤 bot 评论与 bot review（`author.is_bot === true` 或 `author.login` 以 `[bot]` 结尾），并保留人工账号（含 PR 作者）评论触发 `FEEDBACK`。
- **FR-007**: `wait-pr-merge.sh`、`wait-pr-checks.sh` 与 `wait-ci-run.sh` MUST 将每轮 JSON 响应解析合并为单次 Node 进程调用，并遵守宪章原则 VII 的克制输出规则。
- **FR-008**: `.dsh/skills/real-device-test/scripts/` 中的 `setup-env.sh`、`gui-up.sh`、`gui-down.sh` MUST 统一使用 `#!/usr/bin/env bash` 并支持 `-h | --help`。
- **FR-009**: `setup-env.sh` MUST 将仓库路径设为可选参数（默认取当前工作目录），支持 `--profile <name>` 选项，并保持原有 `[<repo> [profile]]` 位置参数兼容。
- **FR-010**: `gui-up.sh` 与 `gui-down.sh` MUST 在未传 profile 位置参数时默认使用环境变量 `RDT_PROFILE`。
- **FR-011**: `gui-down.sh` MUST 支持 `--clean` 选项，在停止 GUI（或确认无运行中进程）后校验 `$RDT_RUN_ROOT` 隔离不变量（不与 `~/.dsh`、`$RDT_REPO` 或当前仓库重叠）并以带重试的方式删除 `$RDT_RUN_ROOT`。
- **FR-012**: `.dsh/skills/real-device-test/SKILL.md` 与 `references/pitfalls.md` MUST 同步更新为简化后的调用示例与 `--clean` 说明。
- **FR-013**: 仓库交付门禁 `pnpm format && pnpm run full-check` MUST 退出码为 0。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `finish-worktree.sh` 面对未注册路径时 100% 拒绝且不触碰主工作区；正常清理与远程失败退出码（`0` / `5`）符合契约。
- **SC-002**: `create-worktree.sh` 在目标目录已存在时退出非零，且远程仓库残留占号分支数为 0。
- **SC-003**: `wait-pr-merge.sh` 在初始 `CHANGES_REQUESTED` 与新增 bot 评论场景下不误报 `FEEDBACK`，在新增人工评论或新转为 `CHANGES_REQUESTED` 时立即输出 `FEEDBACK`；三个轮询脚本每轮循环仅触发 1 次 Node 调用。
- **SC-004**: `setup-env.sh --export`、`gui-up.sh`、`gui-down.sh --clean` 均可通过简化命令完成完整隔离初始化、启动、停止与运行目录清理，且三脚本 `--help` 均退出 0。
- **SC-005**: `pnpm format && pnpm run full-check` 执行退出码为 0。

## Assumptions

- 本次变更属于「模板变更」，不改动插件运行时源码与发布包内容。
- 依据宪章原则 II，不在 `tests/` 中新增针对 shell 脚本的 vitest 测试，改以临时仓库、模拟 `WORKTREE_GH` 桩脚本与直接执行脚本完成功能验证。
- `wait-pr-merge.sh` 保留 PR 作者/仓库所有者评论触发 `FEEDBACK`，以适配单人维护者在自己 PR 下给 Agent 留言的工作流。
- `speckit-worktree-finish/SKILL.md` 中对 `finish-worktree.sh` 的退出码 `5` 说明在需要时同步覆盖 `--merged` 模式的 `WARNINGS` 报告。
