# Quickstart: 处理全部 PR 轮询异常

## 前置条件

- 位于 `fix/043-pr-polling-exceptions` worktree 根目录。
- Node.js >= 24.9、pnpm、`git`、`bash` 可用。

## 验证步骤

### 1. 语法、shebang 与可执行位检查

```sh
for f in .specify/scripts/wait-pr-checks.sh .specify/scripts/wait-pr-merge.sh; do
  bash -n "$f" || exit 1
  head -n 1 "$f" | grep -qx '#!/usr/bin/env bash' || { echo "bad shebang: $f"; exit 1; }
  grep -c 'node -e' "$f"
done
git ls-files -s '*.sh' | grep -v '^100755 ' && exit 1 || true
```

期望：两脚本语法检查通过、首行均为 `#!/usr/bin/env bash`、索引 mode 均为 `100755`，且循环体内各自仅出现 1 次 `node -e`。

### 2. `wait-pr-checks.sh` 全量异常桩脚本与临时仓库验证

在临时目录构造模拟 `WORKTREE_GH` 桩脚本与隔离临时 git 仓库，分别验证：

1. **冲突无检查**：`mergeable: "CONFLICTING"` 且 `gh pr checks` 返回 `no checks reported`（exit 1）→ 立即输出 `[wait-pr-checks] CONFLICTING: ...` 并以 `1` 退出，零等待。
2. **未同步到最新主分支**：
   - `mergeStateStatus: "BEHIND"` → 输出 `[wait-pr-checks] BEHIND: ...` 并退出 `1`。
   - 临时 git 仓库中 `main` 前进一个新提交（`mergeStateStatus: "CLEAN"` 但 `baseRefOid` 非 `headRefOid` 祖先）→ 输出 `[wait-pr-checks] BEHIND: ...` 并退出 `1`。
3. **Draft / Closed / Base Mismatch / Feedback**：分别模拟 `isDraft: true`、`state: "CLOSED"`、`--base-branch main` 下 `baseRefName: "dev"`、CI 期间新增人工评论 → 立即输出对应 `[wait-pr-checks] <TOKEN>: ...` 并退出 `1`。
4. **已合并**：`state: "MERGED"` → 输出 `[wait-pr-checks] MERGED: ...` 并退出 `0`。
5. **正常通过与失败**：重复 pending 期间零输出；全部 pass 退出 `0`；任一 fail/cancel 立即输出 `FAILED:` 并退出 `1`。

### 3. `wait-pr-merge.sh` 全量异常桩脚本与临时仓库验证

在临时目录构造模拟 `WORKTREE_GH` 桩脚本与隔离临时 git 仓库，分别验证：

1. **`BEHIND`**：`mergeStateStatus: "BEHIND"` 与 `mergeStateStatus: "CLEAN"` + 临时 git 仓库 `main` 领先 `headRefOid` → stdout 输出 `BEHIND`，退出 `0`。
2. **`CHECKS_FAILED`**：轮询期间 `statusCheckRollup` 出现 `FAILURE`/`CANCELLED`/`TIMED_OUT`/`ACTION_REQUIRED`/`STARTUP_FAILURE` 或 `StatusContext` `ERROR`，以及 `mergeStateStatus: "UNSTABLE"` → stdout 输出 `CHECKS_FAILED`，退出 `0`。
3. **`DRAFT` & `BASE_MISMATCH`**：轮询期间 `isDraft: true` → `DRAFT`；`baseRefName` 偏离预期 → `BASE_MISMATCH <actual>`。
4. **`BLOCKED` 与误报防护**：
   - `reviewDecision: "REVIEW_REQUIRED"` + `mergeStateStatus: "BLOCKED"` → 继续等待（不报 `BLOCKED`）。
   - `mergeable: "MERGEABLE"` + 全部 checks `SUCCESS` + `reviewDecision: "APPROVED"` + `mergeStateStatus: "BLOCKED"` 连续 2 轮 → stdout 输出 `BLOCKED`，退出 `0`。
5. **反馈过滤与编辑检测**：
   - 初始 `CHANGES_REQUESTED`、新增 bot 评论、新增无正文 `APPROVED` 评审 → 均不触发 `FEEDBACK`，最终 `MERGED`。
   - 新增人工评论、已有人工评论正文被编辑、新转 `CHANGES_REQUESTED` → stdout 输出 `FEEDBACK`，退出 `0`。
6. **`CLOSED`**：`state: "CLOSED"` + `closedAt` → stdout 输出 `CLOSED <closedAt>`，退出 `0`。
7. **克制输出与错误重试**：未变化等待周期 stdout/stderr 均为 0 行；连续查询/解析错误达到 `--max-errors` 时退出 `1`。

### 4. 交付门禁

```sh
pnpm format && pnpm run full-check
```

期望：退出码为 `0`。
