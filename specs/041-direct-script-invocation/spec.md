# Feature Specification: 脚本调用示例改为直接执行

**Feature Branch**: `docs/041-direct-script-invocation`

**Created**: 2026-12-25

**Status**: Draft

**变更类别**: 模板变更

**Input**: User description: "所有调用 sh 的示例直接调用，不要加 bash xx.sh。"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 文档中的脚本示例直接执行 (Priority: P1)

维护者或 Agent 从 skill、参考文档或 spec 的 quickstart 复制脚本命令时，直接执行脚本路径，无需在命令前加 `bash`。

**Why this priority**: 去掉多余解释器前缀后，命令更短，并与 `speckit-worktree-create`、`speckit-worktree-finish` 和 `release` skill 的现有写法一致。

**Independent Test**: 检查受 Git 跟踪的文档与 skill 中不存在 `bash <script>.sh` 形式的调用示例，并直接执行代表性脚本确认可执行。

**Acceptance Scenarios**:

1. **Given** 读者位于仓库根目录并复制 `.dsh/skills/` 或 `specs/` 中的脚本命令，**When** 执行命令，**Then** 命令直接以脚本路径开头，路径指向实际存在的 `.sh` 文件，且脚本在 POSIX 上具备可执行位。 `[Unit: N/A — 文档命令契约；通过全仓检查和直接执行脚本验证]`
2. **Given** 仓库中已有的 `#!/bin/bash`、```bash 代码块标记和「Bash 脚本」等说明文字，**When** 完成示例替换，**Then** shebang、代码块标记与说明文字保持不变。 `[Unit: N/A — 文本范围核对]`

---

### User Story 2 - 脚本帮助与输出给出直接调用命令 (Priority: P1)

用户触发脚本用法提示、错误提示或成功输出时，看到的后续命令直接执行脚本，无需 `bash` 前缀。

**Why this priority**: 脚本输出是用户下一次执行的命令来源，与文档示例保持一致可减少复制后的修改。

**Independent Test**: 触发脚本参数错误与环境未设置错误，查看输出中的用法命令均为直接调用；检查 `setup-env.sh` 输出的后续命令。

**Acceptance Scenarios**:

1. **Given** 用户缺少参数或未设置隔离环境，**When** 脚本输出用法或错误提示，**Then** 提示中的命令使用 `./<script>.sh` 或仓库相对路径直接调用。 `[Unit: N/A — 脚本 CLI 提示核对；通过直接执行脚本验证]`
2. **Given** `setup-env.sh` 在非 export 模式下运行完成，**When** 输出后续命令，**Then** `gui-up.sh` 与 `gui-down.sh` 命令不带 `bash` 前缀。 `[Unit: N/A — 脚本输出核对]`
3. **Given** `gui-up.sh` 需要清理已有 GUI 进程或启动失败，**When** 调用 `gui-down.sh`，**Then** 直接执行脚本路径。 `[Unit: N/A — 脚本内部调用核对]`

---

### Edge Cases

- 脚本用法中的裸文件名（如 `gui-up.sh`）在直接调用时需要 `./` 前缀。
- 示例带有环境变量前缀（如 `WORKTREE_GH="<mock-gh>"`）时，去掉 `bash` 后仍保持合法的 POSIX 赋值语法。
- 历史 spec 中已过时的脚本路径保持原路径，仅调整调用方式。
- `spec-number-lib.sh` 作为被 source 的库文件保持原用法。
- Windows Git Bash、Linux 与 macOS 均通过 shebang 和可执行位解析直接调用。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 受 Git 跟踪文件中所有以 `bash <script>.sh` 调用仓库 `.sh` 脚本的文档示例 MUST 改为直接执行脚本路径。
- **FR-002**: 脚本的用法注释、参数错误提示、错误消息与输出命令中的调用示例 MUST 改为直接执行；裸文件名 MUST 带 `./` 前缀。
- **FR-003**: 脚本之间调用 `.sh` 脚本 MUST 改为直接执行脚本路径。
- **FR-004**: 被直接调用且索引 mode 为 `100644` 的脚本 MUST 改为 `100755`。
- **FR-005**: 变更范围 MUST 排除 shebang、Markdown 代码块语言标记、描述 Bash 的普通文字与无直接调用关系的库文件。
- **FR-006**: 本次变更 MUST 保持脚本原有参数、输出内容（调用方式除外）与业务逻辑。
- **FR-007**: 仓库交付门禁 `pnpm format && pnpm run full-check` MUST 退出码为 0。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 受 Git 跟踪文件中 `bash` 后跟仓库 `.sh` 脚本路径的调用示例数量为 0。
- **SC-002**: 文档与输出示例直接调用的每个 `.sh` 脚本均存在、带 shebang，且 Git 索引 mode 为 `100755`。
- **SC-003**: 直接执行代表性脚本（含参数缺失与 `--help` 路径）不出现 `Permission denied` 或 `command not found`。
- **SC-004**: `pnpm format && pnpm run full-check` 执行退出码为 0。

## Assumptions

- 本次变更属于「模板变更」，同步更新历史 `specs/` 中的 quickstart 命令示例。
- 历史 changelog 中描述「上游 bash 脚本」的文字不属于调用示例，保持不变。
- 脚本内部调用 `gui-up.sh` → `gui-down.sh` 纳入本次统一范围。
- 本次不涉及插件前端 UI 或宿主通信，不需要隔离实机测试。
