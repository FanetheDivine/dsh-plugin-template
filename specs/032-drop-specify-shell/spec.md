# Feature Specification: 精简 `.specify/` 外壳，沉淀自有开发工作流

**Feature Branch**: `refactor/032-drop-specify-shell`

**Created**: 2026-12-17

**Status**: Approved

**Input**: User description: "移除 `.specify/` 中的上游外壳：hook 机制、上游 bash 脚本、integration 账本、双份渲染源与 workflow；保留宪章、5 个产物模板、6 个 worktree 脚本与配置；精简 `.dsh/skills/` 中的工作流 skill；`AGENTS.md` 主流程显式列出 `speckit-worktree-create`；同步文档与测试。决策变更：保留 `.specify/` 目录，保留的文件放在其中，删除该删的文件，并把各文件的层级打薄。"

**变更类别**: 模板变更

## Open Decisions

<!--
Status values:
- Draft: the current full document is not approved or waived.
- Approved: the user approved the current full document.
- Waived: the user waived the review and accepted the recorded risks.
Record each undecided question with a stable id and its dependencies.
-->

- 无待确认决策

## Clarifications

### Session 2026-12-17

- [D-001]、[D-002]、[D-003] Q: 宪章、worktree 脚本与产物模板迁到仓库哪里？ -> A: 用户变更决策：保留 `.specify/` 目录，三类资产都放在其中并打薄层级。原先「宪章放独立文件夹、sh 放 skill 目录」的约定作废，布局见 D-008。
- [D-008] Q: `.specify/` 打薄后的布局？ -> A: `.specify/constitution.md`、`.specify/worktree-config.yml`、`.specify/templates/*.md`、`.specify/scripts/*.sh`，最深两层。
- [D-004] Q: 是否保留 `speckit-*` 前缀？ -> A: 保留，文档继续称「Spec Kit 流程」。
- [D-005] Q: 宪章换路径是否修订版本号？ -> A: 不修订。正文只更新路径引用。
- [D-006] Q: `CHANGELOG.md` 的 `Unreleased` 中旧 `.specify/` 路径如何处理？ -> A: 改写为新路径，并新增本次变更条目；`changelogs/` 归档保持原样。
- [D-007] Q: `tests/worktree-extension.test.ts` 是否更名？ -> A: 保留文件名，只改脚本路径与描述文字。
- [假设] Q: 编号方式、`feature.json` 与 `speckit-specify` 的入口约束是否按默认？ -> A: 按默认：三位顺序号；移除 `feature.json`；不在特性 worktree 时停止并指引执行 `speckit-worktree-create`。

## Review Record

- 2026-12-17 | Decision: Approved | Scope: current full document | Open items: none | Risks: 基于旧布局的 worktree 合并 main 后改用新路径；编号方式固定为三位顺序号

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Agent 按显式主流程开始需求 (Priority: P1)

Agent 收到需求后，按 `AGENTS.md` 主流程第 1 步执行 `speckit-worktree-create`，创建占号分支与 worktree，再进入 `speckit-specify`。整个过程不读取任何 hook 配置。

**Why this priority**: 建 worktree 是每个需求的第一步，当前藏在 hook 里，容易漏执行。

**Independent Test**: 阅读 `AGENTS.md` 主流程表与两个 skill，确认入口为 `speckit-worktree-create`，且 skill 中没有 hook 检查段。

**Acceptance Scenarios**:

1. **Given** 主工作区干净且位于 `main`，**When** Agent 执行 `speckit-worktree-create`，**Then** `.specify/` 中的脚本创建 `<type>/<NNN>-<name>` 分支与 `worktrees/<NNN>-<name>` worktree。
2. **Given** Agent 位于特性 worktree，**When** 执行 `speckit-specify`，**Then** 它按当前分支定位 `specs/<NNN>-<name>/`，并直接读取 `.specify/` 中的 spec 模板。
3. **Given** Agent 不在特性 worktree，**When** 执行 `speckit-specify`，**Then** 它停止并指引先执行 `speckit-worktree-create`。

---

### User Story 2 - Agent 在 Windows 上无脚本报错地推进流程 (Priority: P1)

clarify、plan、tasks、analyze、checklist、converge、implement、intake 与 constitution 各 skill 直接按当前分支定位 feature 目录并读取模板与宪章，不调用上游 bash 脚本。

**Why this priority**: 上游脚本在 Windows 上因 `python3` stub 报错，阻断流程。

**Independent Test**: 在 Windows 上依次执行各 skill 的定位步骤，确认只用 git 分支名与文件读取即可得到 feature 目录、模板与宪章。

**Acceptance Scenarios**:

1. **Given** 当前分支为 `refactor/032-drop-specify-shell`，**When** 执行 `speckit-plan`，**Then** feature 目录解析为 `specs/032-drop-specify-shell/`，plan 模板从 `.specify/` 的新路径读取。
2. **Given** 当前分支名不符合 `<type>/<NNN>-<name>`，**When** 执行任一需要 feature 目录的 skill，**Then** skill 停止并报告分支不符合约定。

---

### User Story 3 - 维护者只维护一份自有资产 (Priority: P2)

维护者修改 skill、模板或脚本时只改一处文件，不再计算 manifest 哈希、不再双份渲染扩展命令。

**Why this priority**: 账本与双份源增加同步负担，且本地 skill 已不再接受上游刷新。

**Independent Test**: 检查 `.specify/` 只含保留资产，`docs/development.md` 的维护说明不含哈希与渲染步骤。

**Acceptance Scenarios**:

1. **Given** 本变更已合并，**When** 列出 `.specify/` 的跟踪文件，**Then** 只有宪章、5 个模板、6 个脚本与 `worktree-config.yml`。
2. **Given** 本变更已合并，**When** 搜索指向已删除或已移动的 `.specify/` 路径的引用，**Then** 只在 `specs/` 与 `changelogs/` 历史记录中出现。
3. **Given** 维护者修改 worktree 脚本，**When** 运行 `pnpm full-check`，**Then** 相关测试从新路径运行脚本并通过。

### Edge Cases

- 旧 worktree 基于旧布局的提交创建：合并 `origin/main` 后旧路径消失，该 worktree 按新路径继续工作。
- `create-worktree.sh` 校验 base ref 含工作流配置：校验目标改为新布局中的文件，base ref 缺少该文件时报错。
- `speckit-constitution` 更新宪章：读写新路径的宪章与模板。
- 历史 `specs/` 与 `changelogs/` 中的旧 `.specify/` 路径保持原样，不视为有效引用。
- 分支名无编号段，例如 `main`：需要 feature 目录的 skill 停止并给出指引。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `.specify/` MUST 只保留宪章、`spec`、`plan`、`tasks`、`checklist`、`constitution` 5 个产物模板、6 个 worktree 脚本与 `worktree-config.yml`，布局为 `.specify/constitution.md`、`.specify/worktree-config.yml`、`.specify/templates/` 与 `.specify/scripts/`。
- **FR-002**: 以下文件 MUST 删除：`.specify/scripts/bash/` 中的 6 个上游脚本、`extensions.yml`、`extensions/.registry`、`extensions/worktree/extension.yml`、`extensions/worktree/commands/`、`extensions/worktree/config-template.yml`、`integrations/`、`workflows/`、`init-options.json`、`integration.json`、`memory/.constitution-template.json` 与 `.specify/.gitignore`。
- **FR-003**: 宪章、模板与脚本的内容 MUST 保持不变，只更新其中指向已移动文件的路径。
- **FR-004**: `create-worktree.sh` 对 base ref 的工作流配置校验 MUST 改为检查新布局中的文件；脚本间的相对引用与配置读取 MUST 随新布局更新。
- **FR-005**: `.dsh/skills/` 中的工作流 skill MUST 删除全部 extension hook 检查段，包括执行前检查、执行后钩子与 Done When 中的钩子条目。
- **FR-006**: 需要 feature 目录的 skill MUST 由当前 git 分支 `<type>/<NNN>-<name>` 推出 `specs/<NNN>-<name>/`，并直接读取所需文件。
- **FR-007**: skill MUST 直接读取 `.specify/` 中的模板文件，不调用任何模板解析脚本。
- **FR-008**: skill 中指向宪章、模板与 worktree 脚本的路径 MUST 指向新布局。
- **FR-009**: skill front matter MUST 不再引用上游来源文件，来源字段反映本仓库自有。
- **FR-010**: `speckit-worktree-create` 与 `speckit-worktree-finish` MUST 删除 `before_specify` 与 `after_implement` hook 的文案。
- **FR-011**: `speckit-specify` MUST 要求在特性 worktree 中执行，feature 目录取自当前分支；不在特性 worktree 时停止并指引执行 `speckit-worktree-create`。
- **FR-012**: `AGENTS.md` 的 `## 主流程` 表 MUST 把 `speckit-worktree-create` 列为步骤 1，其余步骤顺延为 2–8，`speckit-intake` 保留为表末无编号行；节首句的入口 skill 同步改为 `speckit-worktree-create`。
- **FR-013**: `docs/development.md` MUST 更新流程表、宪章链接、维护说明与文件地图，删除计算 manifest SHA-256 与渲染 `extension.yml` 的步骤。
- **FR-014**: 其余文档中指向宪章的链接 MUST 指向新路径，包括 `docs/how-it-works.md`、`docs/known-risks.md` 与 `docs/template-conversion.md`。
- **FR-015**: `tests/worktree-extension.test.ts` 与 `tests/sync-main.test.ts` MUST 从新路径运行脚本，覆盖的行为保持不变。
- **FR-016**: 根目录 `.gitignore` MUST 删除 `.specify/extensions/*/.specify-dev/` 条目。
- **FR-017**: `src/` 运行时源码 MUST 保持不变。
- **FR-018**: `CHANGELOG.md` MUST 增加本次变更条目，并把 `Unreleased` 中的旧 `.specify/` 路径改写为新路径；`changelogs/` 归档保持原样。
- **FR-019**: 工作流 skill MUST 保留 `speckit-*` 命名，文档继续称「Spec Kit 流程」。
- **FR-020**: 宪章版本号 MUST 保持 2.2.0。

### Key Entities

- **宪章**：项目硬约束，由 `speckit-plan` 与 `speckit-analyze` 逐条核对，由 `speckit-constitution` 修订。
- **产物模板**：`spec`、`plan`、`tasks`、`checklist`、`constitution` 五个 Markdown 骨架，供对应 skill 生成产物。
- **worktree 脚本**：创建、同步、校验与清理特性 worktree 的 bash 脚本及其配置。
- **feature 目录**：`specs/<NNN>-<name>/`，由当前分支名推出。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `git ls-files .specify` 恰好列出 13 个文件：宪章、5 个模板、6 个脚本与 `worktree-config.yml`。
- **SC-002**: 在 `specs/` 与 `changelogs/` 之外搜索已删除或已移动的 `.specify/` 路径，结果为 0 处。
- **SC-003**: 在 `.dsh/skills/` 中搜索 `extensions.yml` 与 `hooks.`，结果为 0 处。
- **SC-004**: `pnpm format && pnpm full-check` 退出码为 0，worktree 与 sync-main 测试全部通过。
- **SC-005**: `git diff main -- src/` 输出为空。
- **SC-006**: `demo_echo` 示例与 README 保持可用；全部新增与修改的路径符合宪章原则 V；技术文档符合原则 III 的单一归属。

## Assumptions

- feature 编号固定为三位顺序号，由 `create-worktree.sh` 分配；`timestamp` 编号方式随 `init-options.json` 一并移除。
- `.specify/feature.json` 的指针机制移除，feature 目录始终由当前分支推出。
- `config-template.yml` 与 `worktree-config.yml` 内容相同，只保留 `worktree-config.yml`。
- `.specify/memory/.constitution-template.json` 是上游哈希记录，随上游外壳删除。
- 主工作区中现存的其他 worktree 不在本变更范围内。
