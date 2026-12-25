# Data Model: 处理全部 PR 轮询异常

## Entities

### PRBaseline

存储在 `$TMP_DIR/baseline.json`，在启动等待时采集一次。

| Field | Type | Constraints / Validation |
| --- | --- | --- |
| `reviewDecision` | string | 初始 `gh pr view` 返回的 `reviewDecision`（`""` / `"APPROVED"` / `"CHANGES_REQUESTED"` / `"REVIEW_REQUIRED"`） |
| `expectedBaseBranch` | string | 若传入 `--base-branch <NAME>` 则取参数值，否则取初始 `baseRefName` |
| `baseRefOid` | string | 初始 `baseRefOid`（可为空字符串） |
| `headRefOid` | string | 初始 `headRefOid`（可为空字符串） |
| `feedbackMap` | `Record<string, string>` | 过滤 bot 与无正文纯 `APPROVED` 后的有效评审/评论映射，键为稳定标识，值为 `state|body` |

### PRPollCache

存储在 `$TMP_DIR/state.json`，在轮询循环内由单次 `node -e` 维护。

| Field | Type | Constraints / Validation |
| --- | --- | --- |
| `checkedBaseOid` | string | 上次完成 git DAG 祖先核验的 `baseRefOid` |
| `checkedHeadOid` | string | 上次完成 git DAG 祖先核验的 `headRefOid` |
| `isBehind` | boolean | 上次祖先核验得出的落后结论 |
| `blockedStreak` | number | 非正常等待状态下连续观测到 `mergeStateStatus === "BLOCKED"` 的次数（`>= 0`）；满足异常条件且达到 `2` 时触发 `BLOCKED`，其余情况归零 |

### PRWaitSnapshot

每轮由 `gh pr view --json` 采集的快照字段：

- `state`: `"OPEN" | "CLOSED" | "MERGED"`
- `isDraft`: `boolean`
- `mergeable`: `"MERGEABLE" | "CONFLICTING" | "UNKNOWN"`
- `mergeStateStatus`: `"BEHIND" | "BLOCKED" | "CLEAN" | "DIRTY" | "DRAFT" | "HAS_HOOKS" | "UNKNOWN" | "UNSTABLE"`
- `baseRefName`: `string`
- `baseRefOid`: `string`
- `headRefName`: `string`
- `headRefOid`: `string`
- `closedAt`: `string | null`
- `mergedAt`: `string | null`
- `reviewDecision`: `string`
- `reviews`: `Array<{ id?, author?, body?, state?, submittedAt? }>`
- `comments`: `Array<{ id?, author?, body?, createdAt?, includesCreatedEdit? }>`
- `statusCheckRollup`: `Array<CheckRun | StatusContext>`
- `url`: `string`

## Evaluation Precedence & Terminal Outcomes

| Priority | Condition | `wait-pr-checks.sh` Outcome | `wait-pr-merge.sh` Outcome |
| --- | --- | --- | --- |
| 1 | `state === "MERGED"` | 打印 `MERGED` 并退出 `0` | stdout `MERGED`，退出 `0` |
| 2 | `state === "CLOSED"` | 打印 `CLOSED` 并退出 `1` | stdout `CLOSED <closedAt\|mergedAt\|none>`，退出 `0` |
| 3 | `expectedBaseBranch` 非空且 `baseRefName !== expectedBaseBranch` | 打印 `BASE_MISMATCH` 并退出 `1` | stdout `BASE_MISMATCH <baseRefName>`，退出 `0` |
| 4 | `mergeable === "CONFLICTING" \|\| mergeStateStatus === "DIRTY"` | 打印 `CONFLICTING` 并退出 `1` | stdout `CONFLICTING`，退出 `0` |
| 5 | `isDraft === true \|\| mergeStateStatus === "DRAFT"` | 打印 `DRAFT` 并退出 `1` | stdout `DRAFT`，退出 `0` |
| 6 | `mergeStateStatus === "BEHIND"` 或 `isBehind === true` | 打印 `BEHIND` 并退出 `1` | stdout `BEHIND`，退出 `0` |
| 7 | `CHANGES_REQUESTED` 新转入或 `feedbackMap` 出现新增/编辑的非 bot 有效反馈 | 打印 `FEEDBACK` 并退出 `1` | stdout `FEEDBACK`，退出 `0` |
| 8 | 检查失败/取消/超时/启动失败/过时/错误，或 `mergeStateStatus === "UNSTABLE"` 且无 pending | 逐项打印 `FAILED: ...` 并退出 `1` | stderr 打印失败项，stdout `CHECKS_FAILED`，退出 `0` |
| 9 | `mergeStateStatus === "BLOCKED"`、`mergeable === "MERGEABLE"`、无 pending/失败检查、`reviewDecision` 为 `""` 或 `"APPROVED"` 且 `blockedStreak >= 2` | 继续等待检查完成 | stderr 打印原因，stdout `BLOCKED`，退出 `0` |
| 10 | 全部检查通过（仅 `wait-pr-checks.sh`） | 打印 `PASS: <N> check(s) completed` 并退出 `0` | 继续等待合并 |
