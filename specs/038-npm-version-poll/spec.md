# Feature Specification: 发布流程轮询 npm 版本

**Feature Branch**: `chore/038-npm-version-poll`

**Created**: 2026-12-23

**Status**: Draft

**变更类别**: 模板变更

**Input**: User description: "把 release skill 中确认 npm 上的版本与 `package.json` 一致的单次 `npm view dsh-plugin-template version` 改为用专用 shell 脚本轮询。"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - 发布后自动等待 npm 版本与本地版本一致 (Priority: P1)

执行 `/release` 的 Agent 跟踪 CI 完成后，运行专用轮询脚本，无需手工反复执行 `npm view` 比对版本；脚本在 npm 版本同步到位时输出一致结论并退出 0，在超时或查询持续失败时输出原因并以非 0 退出。

**Why this priority**: npm 同步存在延迟，单次查询会在发布刚完成时误判；轮询脚本把等待、状态反馈与超时兜底收敛到一处。

**Independent Test**: 对同一脚本分别模拟 npm 返回旧版本、随后返回目标版本、持续返回目标版本、持续查询失败与超时场景，验证输出行数、结论行与退出码。

**Acceptance Scenarios**:

1. **Given** 仓库 `package.json` 的 `name` 与 `version` 为当前包名和目标版本，**When** 运行 `.specify/scripts/wait-npm-version.sh` 且 npm 首次返回目标版本，**Then** 脚本输出启动行和版本一致结论行并退出 0。 `[Unit: Function I/O]`
2. **Given** npm 先后返回旧版本、目标版本，**When** 脚本持续轮询，**Then** 启动行之后在观测版本变化时各输出一行摘要，版本未变化的周期零输出，匹配后输出结论行并退出 0。 `[Unit: Function I/O]`
3. **Given** npm 在 `--timeout` 内始终未返回目标版本，**When** 轮询超时，**Then** 脚本输出包含最后观测版本与超时原因的失败行并退出非 0。 `[Unit: Function I/O]`
4. **Given** `npm view` 连续失败或返回空内容达到 `--max-errors`，**When** 脚本收到连续错误，**Then** 脚本输出错误原因并退出非 0。 `[Unit: Function I/O]`

---

### User Story 2 - `release` skill 与文档统一引用轮询脚本 (Priority: P2)

执行 `/release` 时第 5 步直接运行 `.specify/scripts/wait-npm-version.sh`，失败处理表描述轮询超时的处理，脚本清单文档收录该脚本。

**Why this priority**: skill 是发布流程的唯一入口，文档清单保持脚本可发现。

**Independent Test**: 核对 `.dsh/skills/release/SKILL.md`、`docs/development.md` 与 `CHANGELOG.md` 对脚本的引用与说明。

**Acceptance Scenarios**:

1. **Given** `/release` 流程执行到确认 npm 版本步骤，**When** 阅读 `.dsh/skills/release/SKILL.md`，**Then** 步骤给出 `.specify/scripts/wait-npm-version.sh` 调用片段，失败处理表覆盖轮询超时情形。 `[Unit: Function I/O]`
2. **Given** 维护者查看 `.specify/scripts/` 脚本清单，**When** 阅读 `docs/development.md`，**Then** 清单列出 `wait-npm-version.sh` 及其职责。 `[Unit: Function I/O]`

---

### Edge Cases

- `package.json` 缺少 `name` 或 `version` 时，脚本输出错误并以非 0 退出。
- `npm view` 返回多行或带 `\r` 的输出时，脚本只取首个有效行并去除空白。
- 轮询间隔大于剩余等待时间时，脚本在超时点结束，不额外睡满一个间隔。
- 参数非法（非正整数、未知选项、缺少值）时，脚本输出错误并以非 0 退出。
- `--package` 与 `--version` 覆盖后，以覆盖值为准。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: 仓库 MUST 新增可执行脚本 `.specify/scripts/wait-npm-version.sh`，默认从仓库根目录 `package.json` 读取包名与目标版本，支持 `--package <name>` 与 `--version <version>` 覆盖。
- **FR-002**: 脚本 MUST 轮询 `npm view <package> version`，当返回值等于目标版本时输出一致结论并退出 0。
- **FR-003**: 脚本 MUST 支持 `--interval <sec>`（默认 10）、`--timeout <sec>`（默认 300）与 `--max-errors <n>`（默认 5），参数非法时输出错误并以非 0 退出。
- **FR-004**: 脚本 MUST 遵循宪章原则 VII 的克制输出：启动时输出一行含包名、目标版本、间隔与超时的等待说明；观测版本变化时输出一行状态摘要；未变化周期零输出；终态输出结论或错误原因。
- **FR-005**: 脚本 MUST 在超时、连续查询失败或连续输出为空超限时输出原因并以非 0 退出；超时结论包含最后观测版本。
- **FR-006**: `.dsh/skills/release/SKILL.md` MUST 将第 5 步改为调用 `.specify/scripts/wait-npm-version.sh`，并更新失败处理表中 npm 版本未更新的条目为轮询超时处理。
- **FR-007**: `docs/development.md` 脚本清单 MUST 增加 `wait-npm-version.sh` 条目；`CHANGELOG.md` 的 `## Unreleased` MUST 增加对应条目。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 脚本在 npm 已发布目标版本、延迟发布、超时与持续查询失败四类场景下输出行数与退出码符合约定。
- **SC-002**: `release` skill 与 `docs/development.md` 对脚本的引用一致，无残留单次 `npm view dsh-plugin-template version` 调用。
- **SC-003**: `pnpm format && pnpm run full-check` 退出码为 0。

## Assumptions

- 本变更只涉及仓库工作流脚本、skill 与文档，不修改插件源码与前端界面，无需实机测试；按宪章原则 II 不为 shell 脚本编写单元测试。
- `npm view` 查询的是当前配置的 npm registry，脚本不新增 registry 参数。
- 轮询超时后由 `/release` 流程报告给用户，由用户确认发布状态后决定后续操作。
