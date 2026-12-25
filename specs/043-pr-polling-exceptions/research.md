# Research: 处理全部 PR 轮询异常

## Repository Findings

- `.specify/scripts/wait-pr-checks.sh`：当前仅循环调用 `gh pr checks "$PR" --json bucket,name,state,link`，未查询 `gh pr view` 的 PR 状态。当 PR 存在合并冲突（GitHub Actions 不触发检查）、落后主分支、被关闭、转为 Draft 或在 CI 期间收到评审反馈时，脚本无法识别异常，会在 `no checks reported yet` 或检查等待中持续空等。
- `.specify/scripts/wait-pr-merge.sh`：当前调用 `gh pr view "$PR" --json state,mergedAt,mergeable,reviewDecision,reviews,comments`，仅处理 `MERGED`、`CLOSED`、`mergeable === "CONFLICTING"` 与新增非 bot 评论/`CHANGES_REQUESTED`。存在以下盲区：
  - 未查询 `mergeStateStatus`、`isDraft`、`baseRefName`、`baseRefOid`、`headRefOid`、`closedAt` 与 `statusCheckRollup`。
  - 未检测 `BEHIND`（包括 GitHub `mergeStateStatus === "BEHIND"`，以及仓库未开启严格最新分支保护时 `baseRefOid` 已领先 `headRefOid` 的情况）。
  - 未检测合并等待期间 CI 重新触发或失败（`statusCheckRollup` 失败或 `mergeStateStatus === "UNSTABLE"`）。
  - 未检测 `DRAFT` PR 与 `BLOCKED` 异常（CI 已全通过且无需审批/已审批，但因未解决会话、线性历史、签名提交等规则被阻断）。
  - 未检测 PR 目标基线分支变化或与期望基线分支不匹配（`BASE_MISMATCH`）。
  - `state === "CLOSED"` 时打印 `CLOSED ${mergedAt}`（未合并时恒为 `none`），未输出 `closedAt`。
  - 未过滤无正文的纯 `APPROVED` 评审，可能导致审批触发无意义的 `FEEDBACK` 重推并作废既有审批；也未检测已有人工评论的内容编辑。
- `.dsh/skills/speckit-worktree-finish/SKILL.md`：第 6 步与第 7 步仅列出 `FAILED`、`MERGED`、`CLOSED`、`CONFLICTING`、`FEEDBACK` 的处置路径，缺少 `BEHIND`、`CHECKS_FAILED`、`DRAFT`、`BLOCKED`、`BASE_MISMATCH` 与远程分支头变化后的同步处置。
- `docs/development.md`：第 180–181 行记录 `wait-pr-checks.sh` 与 `wait-pr-merge.sh` 的职责描述，需同步反映全部 PR 异常检测能力。
- 宪章约束（`.specify/constitution.md`）：
  - 原则 II：工作流 shell 脚本不在 `tests/` 中新增 vitest 用例，改用隔离临时 git 仓库与 `WORKTREE_GH` 桩脚本验证。
  - 原则 III：每条技术信息只在一处维护；`CHANGELOG.md` 按分支规则在 push 或 merge 时补充 `## Unreleased` 条目。
  - 原则 IV：交付门禁 `pnpm format && pnpm run full-check` 必须退出码为 0。
  - 原则 VII：轮询脚本必须保持克制输出（启动 1 行、状态变化 1 行、未变化 0 行、终态/错误超限输出结论），每轮仅启动 1 次 `node -e`（延续 `042` 约定）。
- GitHub `gh pr view --json` 实测可用字段包含 `state,isDraft,mergeable,mergeStateStatus,baseRefName,baseRefOid,headRefName,headRefOid,reviewDecision,reviews,comments,closedAt,mergedAt,statusCheckRollup,url`。

## Technical Decisions

*待 `/speckit-plan` Phase 0 补充。*
