# Feature Specification: 处理全部 PR 轮询异常

**Feature Branch**: `fix/043-pr-polling-exceptions`

**Created**: 2026-12-26

**Status**: Draft

**变更类别**: 模板变更

**Input**: User description: "解决只轮询 CI 和 comment 的问题：当前没有考虑其他因素（例如与主分支冲突、未同步到最新主分支等）。要求处理全部的 PR 异常。"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - CI 等待阶段同步识别全部 PR 异常 (Priority: P1)

维护者在 `speckit-worktree-finish` 第 6 步运行 `wait-pr-checks.sh` 等待 CI 时，若 PR 存在与主分支冲突、未同步到最新主分支、已关闭、已合并、处于 Draft、目标基线分支不匹配或收到人工评审反馈，脚本立即识别并退出，不再在 `no checks reported yet` 或检查轮询中无限空等。

**Why this priority**: PR 存在冲突时 GitHub Actions 不会触发检查，当前 `wait-pr-checks.sh` 只轮询 `gh pr checks` 会永久卡死在等待检查注册阶段。

**Independent Test**: 使用 `WORKTREE_GH` 桩脚本和隔离临时 git 仓库分别模拟冲突、落后主分支、Draft、关闭、已合并、目标分支不匹配与 CI 期间人工评论，验证 `wait-pr-checks.sh` 在首轮或变化轮立即响应并退出。

**Acceptance Scenarios**:

1. **Given** PR 的 `mergeable` 为 `CONFLICTING` 或 `mergeStateStatus` 为 `DIRTY`，且尚无任何 CI 检查报告，**When** 运行 `wait-pr-checks.sh <PR>`，**Then** 脚本立即输出 `[wait-pr-checks] CONFLICTING: ...` 并以非零退出码退出，不再等待 `no checks reported yet`。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
2. **Given** PR 的 `mergeStateStatus` 为 `BEHIND`，或 `baseRefOid` 领先于 `headRefOid`（未同步到最新主分支），**When** 运行 `wait-pr-checks.sh <PR>`，**Then** 脚本立即输出 `[wait-pr-checks] BEHIND: ...` 并以非零退出码退出。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本及临时 git 仓库验证]`
3. **Given** PR 处于 `CLOSED`、`DRAFT`、目标基线分支不匹配（`--base-branch`）或收到新的非 bot 评审反馈/评论，**When** 运行 `wait-pr-checks.sh <PR>`，**Then** 脚本立即输出对应的 `[wait-pr-checks] <TOKEN>: ...` 诊断信息并以非零退出码退出。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
4. **Given** PR 在 CI 等待期间已被他人合并（`state === "MERGED"`），**When** 运行 `wait-pr-checks.sh <PR>`，**Then** 脚本立即输出 `[wait-pr-checks] MERGED: ...` 并以退出码 `0` 退出。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
5. **Given** PR 无上述异常且 CI 检查正常推进，**When** 检查从 pending 变为全部通过或任一失败/取消，**Then** 脚本保持原则 VII 克制输出，通过时退出 `0`，失败/取消时快速失败退出 `1`。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`

---

### User Story 2 - 合并等待阶段识别全部 PR 异常 (Priority: P1)

维护者在 `speckit-worktree-finish` 第 7 步运行 `wait-pr-merge.sh` 等待合并时，脚本除处理合并、关闭、冲突与人工评审反馈外，还持续监测未同步到最新主分支（`BEHIND`）、CI 后续失败或取消（`CHECKS_FAILED`）、PR 转为 Draft（`DRAFT`）、异常规则阻断（`BLOCKED`）以及目标基线分支变更（`BASE_MISMATCH`），并以清晰终态令牌退出以便交付流程自动恢复或报告。

**Why this priority**: CI 通过后进入合并等待阶段仍可能因主分支推进、CI 重跑失败、转为 Draft 或规则阻断导致 PR 永远无法合入。

**Independent Test**: 使用 `WORKTREE_GH` 桩脚本和隔离临时 git 仓库模拟每类 PR 异常状态转换，验证 `wait-pr-merge.sh` 输出准确终态令牌、保持原则 VII 克制输出且不误报正常审批等待。

**Acceptance Scenarios**:

1. **Given** PR 在合并等待期间主分支推进，表现为 `mergeStateStatus === "BEHIND"` 或 `baseRefOid` 不再是 `headRefOid` 的祖先（即使分支保护未开启严格最新检查），**When** `wait-pr-merge.sh <PR>` 轮询，**Then** 脚本在 stdout 输出 `BEHIND` 并以 `0` 退出。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本及临时 git 仓库验证]`
2. **Given** PR 在合并等待期间出现 `statusCheckRollup` 失败/取消/超时/启动失败/过时/错误或 `mergeStateStatus === "UNSTABLE"`，**When** `wait-pr-merge.sh <PR>` 轮询，**Then** 脚本在 stderr 输出失败检查详情并在 stdout 输出 `CHECKS_FAILED`，以 `0` 退出。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
3. **Given** PR 变为 Draft（`isDraft === true` 或 `mergeStateStatus === "DRAFT"`）或目标基线分支与预期不符（`--base-branch` 或基线变更），**When** `wait-pr-merge.sh <PR>` 轮询，**Then** 脚本在 stdout 输出 `DRAFT` 或 `BASE_MISMATCH <actual>` 并以 `0` 退出。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
4. **Given** PR `mergeable === "MERGEABLE"`、全部检查已完成且通过、`reviewDecision` 为空或 `APPROVED`，但 `mergeStateStatus` 连续保持 `BLOCKED`（例如未解决评审会话、要求签名提交、要求线性历史或缺少必选状态检查），**When** `wait-pr-merge.sh <PR>` 轮询，**Then** 脚本在 stdout 输出 `BLOCKED` 并在 stderr 说明原因，以 `0` 退出；若 `reviewDecision === "REVIEW_REQUIRED"` 或仍有检查 pending，则继续正常等待，不误报 `BLOCKED`。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
5. **Given** PR 收到无正文的纯 `APPROVED` 评审，**When** `wait-pr-merge.sh <PR>` 轮询，**Then** 脚本仅在状态摘要中更新 `review=APPROVED` 并继续等待合并，不误报 `FEEDBACK`；若新增非 bot 的评论、`CHANGES_REQUESTED` 评审或编辑已有人工评论正文，则输出 `FEEDBACK` 并退出 `0`。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`
6. **Given** PR 关闭（`state === "CLOSED"`），**When** `wait-pr-merge.sh <PR>` 轮询，**Then** 脚本输出 `CLOSED <closedAt>`（无 `closedAt` 时回退 `mergedAt` 或 `none`）并退出 `0`。 `[Unit: N/A — 轮询脚本；通过模拟 WORKTREE_GH 桩脚本验证]`

---

### User Story 3 - 交付流程与文档闭环处理全部 PR 异常 (Priority: P2)

执行 `/speckit-worktree-finish` 的 Agent 根据 `wait-pr-checks.sh` 与 `wait-pr-merge.sh` 返回的每一种 PR 异常采取对应恢复动作，并在重启前先同步可能已被外部更新的远程特性分支提交。

**Why this priority**: 轮询脚本识别异常后，Skill 与开发者文档必须给出一致的处置与重启同步动作，才能实现端到端闭环处理。

**Independent Test**: 审阅 `.dsh/skills/speckit-worktree-finish/SKILL.md` 与 `docs/development.md`，确认全部异常令牌都有明确处置路径且与脚本契约一致。

**Acceptance Scenarios**:

1. **Given** `.dsh/skills/speckit-worktree-finish/SKILL.md` 第 6 步与第 7 步，**When** 轮询返回 `CONFLICTING`、`BEHIND`、`FAILED`/`CHECKS_FAILED`、`FEEDBACK`、`DRAFT`、`BLOCKED`、`BASE_MISMATCH`、`CLOSED` 或 `MERGED`，**Then** 每种结果均有明确处置步骤，且重启第 2 步前会处理远程分支头先于本地提交的情况。 `[Unit: N/A — 流程文档；通过契约对照与质量门禁验证]`
2. **Given** `docs/development.md` 的「维护 worktree 与轮询脚本」节，**When** 查阅脚本职责说明，**Then** `wait-pr-checks.sh` 与 `wait-pr-merge.sh` 的说明准确覆盖全部 PR 异常监测。 `[Unit: N/A — 技术文档；通过质量门禁验证]`

---

### Edge Cases

- PR 创建或推送后最初几秒内 GitHub 尚未完成合并性计算（`mergeable === "UNKNOWN"`、`mergeStateStatus === "UNKNOWN"`）：不误报冲突或阻断，继续等待直到 GitHub 计算完成（若 `mergeStateStatus === "BEHIND"` 已明确则立即报 `BEHIND`）。
- 仓库未开启 GitHub 分支保护的「Require branches to be up to date before merging」选项时，主分支推进后 `mergeStateStatus` 仍可能为 `CLEAN` 或 `BLOCKED`：通过本地 git 对象核验 `git merge-base --is-ancestor "$baseRefOid" "$headRefOid"` 识别落后（并在缺少对应提交对象时按需 `git fetch`）；当运行在无对应 git 对象的模拟桩环境中时，若 `baseRefOid` 发生变化且 `headRefOid` 未变，同样识别为 `BEHIND`。
- `wait-pr-merge.sh` 启动时 PR 已处于 `CHANGES_REQUESTED` 状态：沿用基线机制避免重启死循环，仅当新收到非 bot 评审/评论、已有人工评论被编辑或重新从非 `CHANGES_REQUESTED` 转为 `CHANGES_REQUESTED` 时触发 `FEEDBACK`。
- bot 评论（`author.is_bot === true` 或 `author.login` 以 `[bot]` 结尾）及无正文纯 `APPROVED` 评审不触发 `FEEDBACK`。
- 远程分支 `headRefOid` 在等待期间被外部更新（如 GitHub Web 端点击 Update branch）：重启修复或基线同步前需先合入远程分支新提交，避免 `git push` 被非快进拒绝。
- 瞬时网络或 API 错误连续发生：按 `--max-errors`（默认 5）容错重试，超限后输出清晰错误原因并以退出码 `1` 中止。
- 所有修改的 `.sh` 脚本保持 LF 行尾、#!/usr/bin/env bash 首行、Git 索引 `100755` 可执行位与每轮最多 1 次 `node -e` 调用。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `wait-pr-checks.sh` MUST 在每轮轮询中同时检查 PR 元数据与 CI 检查，在检测到 `MERGED` 时输出结论并退出 `0`，在检测到 `CONFLICTING`/`DIRTY`、`BEHIND`、`CLOSED`、`DRAFT`、`BASE_MISMATCH` 或新增人工 `FEEDBACK` 时立即快速失败并输出 `[wait-pr-checks] <TOKEN>: <detail>`。
- **FR-002**: `wait-pr-merge.sh` MUST 在每轮轮询中检测全部 PR 终态与异常并向 stdout 输出对应令牌后退出 `0`：`MERGED`、`CLOSED <closedAt>`、`CONFLICTING`、`BEHIND`、`CHECKS_FAILED`、`DRAFT`、`BLOCKED`、`BASE_MISMATCH <actual>`、`FEEDBACK`。
- **FR-003**: `wait-pr-checks.sh` 与 `wait-pr-merge.sh` MUST 同时支持通过 `mergeStateStatus === "BEHIND"` 以及 `baseRefOid` 与 `headRefOid` 祖先关系（本地 git `merge-base --is-ancestor` 核验与模拟环境变化回退）识别「未同步到最新主分支」。
- **FR-004**: `wait-pr-checks.sh` 与 `wait-pr-merge.sh` MUST 支持可选 `--base-branch <NAME>` 参数校验目标基线分支，并在等待期间监测 `baseRefName` 意外变更（`BASE_MISMATCH`）。
- **FR-005**: `wait-pr-merge.sh` MUST 解析 `statusCheckRollup`（覆盖 `CheckRun` 与 `StatusContext`）与 `mergeStateStatus === "UNSTABLE"`，在合并等待期间发现检查失败、取消、超时、需人工操作、启动失败、过时或错误时立即输出 `CHECKS_FAILED`。
- **FR-006**: `wait-pr-merge.sh` MUST 仅在 `mergeable === "MERGEABLE"`、无 pending/失败检查且 `reviewDecision !== "REVIEW_REQUIRED"` 的条件下连续观察到 `mergeStateStatus === "BLOCKED"` 时报告 `BLOCKED`，避免在等待审批或 CI 运行期间误报。
- **FR-007**: `wait-pr-checks.sh` 与 `wait-pr-merge.sh` MUST 过滤 bot 评审/评论及无正文纯 `APPROVED` 评审，并在检测到新转为 `CHANGES_REQUESTED`、新增非 bot 评审/评论或已有非 bot 评审/评论正文变更时触发 `FEEDBACK`（`wait-pr-merge.sh` 启动时若已为 `CHANGES_REQUESTED` 不在首轮误报）。
- **FR-008**: `wait-pr-checks.sh` 与 `wait-pr-merge.sh` MUST 遵守宪章原则 VII 克制输出规范，并在每轮轮询中保持最多 1 次 `node -e` 进程调用。
- **FR-009**: `.dsh/skills/speckit-worktree-finish/SKILL.md` MUST 为上述全部 PR 异常定义明确的恢复或停止动作，包括在重启同步前合入外部更新的远程分支提交。
- **FR-010**: `docs/development.md` MUST 同步更新 `wait-pr-checks.sh` 与 `wait-pr-merge.sh` 的职责描述，`CHANGELOG.md` 在 `## Unreleased` 下补充记录。
- **FR-011**: 仓库交付门禁 `pnpm format && pnpm run full-check` MUST 退出码为 0。

### Key Entities

- **PRWaitSnapshot**: 单轮轮询观测的 PR 状态快照，包含生命周期状态（`state`、`isDraft`、`closedAt`、`mergedAt`）、合并性（`mergeable`、`mergeStateStatus`）、分支头信息（`baseRefName`、`baseRefOid`、`headRefName`、`headRefOid`）、检查汇总（`statusCheckRollup` / `gh pr checks`）与评审反馈指纹（`reviewDecision`、过滤 bot 及空审批后的非 bot `reviews` 与 `comments`）。
- **PRBaseline**: 启动等待时采集的初始基线，记录 `reviewDecision`、非 bot 有效反馈指纹、初始 `baseRefName` / `baseRefOid` / `headRefOid`。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: `wait-pr-checks.sh` 在 PR 存在冲突（无 CI 检查）、落后主分支、Draft、已关闭、基线不匹配或收到人工评论时 100% 立即退出，零无限等待。
- **SC-002**: `wait-pr-merge.sh` 覆盖 `MERGED`、`CLOSED`、`CONFLICTING`、`BEHIND`、`CHECKS_FAILED`、`DRAFT`、`BLOCKED`、`BASE_MISMATCH`、`FEEDBACK` 全部 9 类终态/异常，在未变化等待周期输出 0 行，每轮最多启动 1 次 Node 进程。
- **SC-003**: 正常等待审批（`REVIEW_REQUIRED`）、检查重跑 `PENDING`、bot 评论、无正文 `APPROVED` 与初始 `CHANGES_REQUESTED` 重启场景下误报率为 0。
- **SC-004**: `pnpm format && pnpm run full-check` 执行退出码为 0。

## Assumptions

- 本次变更属于「模板变更」，不修改插件运行时源码与 npm 发布包内容。
- 依据宪章原则 II，不在 `tests/` 中新增 shell 脚本的 vitest 用例，改以隔离临时 git 仓库与 `WORKTREE_GH` 桩脚本验证全部场景。
- 复用 `042` 保留单人维护仓库中 PR 作者本人评论触发 `FEEDBACK` 的策略。
