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

### Decision 1: 双脚本协同与统一异常优先级

- **Decision**: 保留 `wait-pr-checks.sh`（第 6 步）与 `wait-pr-merge.sh`（第 7 步）两个独立脚本与各自 CLI 定位，让两个脚本在每轮循环均执行完整的 PR 异常评估，统一按以下优先级判定：`MERGED` > `CLOSED` > `BASE_MISMATCH` > `CONFLICTING` > `DRAFT` > `BEHIND` > `FEEDBACK` > `FAILED`/`CHECKS_FAILED` > `BLOCKED`。
- **Rationale**: 既保持既有文档与工作流分阶段语义（CI 门禁完成即转入合并等待），又确保无论异常发生在 CI 启动前、CI 运行中还是 CI 通过后的等待阶段，均在第一时间响应。
- **Alternatives considered**: 合并为单一 `wait-pr.sh` 脚本。会破坏 `docs/development.md`、既有引用及分步反馈节奏，改动面更大且无额外收益。

### Decision 2: 「未同步到最新主分支（`BEHIND`）」双重判定

- **Decision**: 在 `node -e` 单次解析中同时依据（1）`mergeStateStatus === "BEHIND"`，以及（2）本地 git DAG 祖先检查 `git merge-base --is-ancestor "$baseRefOid" "$headRefOid"`（仅在首次或 `baseRefOid`/`headRefOid` 变化且本地缺少提交对象时按需执行 `git fetch --quiet origin <branch>`）识别落后；当运行在无对应 git 对象的模拟桩环境且 `baseRefOid` 相对基线前进但 `headRefOid` 未变时，同样判定为 `BEHIND`。
- **Rationale**: 即使仓库未开启 GitHub 分支保护的严格最新分支要求（`mergeStateStatus` 仍显示 `CLEAN` 或 `BLOCKED`），也能准确捕获主分支推进；未变化周期不触发 `git fetch`，零额外网络开销。
- **Alternatives considered**: 每轮无条件 `git fetch origin main`。会增加轮询网络请求与错误面。

### Decision 3: 单次 `node -e` + `$TMP_DIR` 状态文件协议

- **Decision**: 将启动基线与跨轮缓存（`baseline.json`、`state.json`）保存在 `$TMP_DIR`，`wait-pr-checks.sh` 每轮通过 1 次 `gh pr view` + 1 次 `gh pr checks` + 1 次 `node -e` 完成全部解析；`wait-pr-merge.sh` 每轮通过 1 次 `gh pr view`（含 `statusCheckRollup`）+ 1 次 `node -e` 完成全部解析。
- **Rationale**: 遵守 `042` 确立的每轮最多 1 次 Node 进程约束与原则 VII 克制输出，避免多行 JSON/文本经 bash 变量传递产生转义问题，并支持追踪 `BLOCKED` 连续计数（连续 2 轮才触发，避免 GitHub 最终一致性瞬态抖动）。
- **Alternatives considered**: 在 bash 侧用多次 `node -e` 或正则解析 JSON。会在 Windows Git Bash 下显著增加进程启动开销并引入解析脆弱性。

### Decision 4: 反馈指纹与 `BLOCKED` 误报防护

- **Decision**: 过滤 bot（`author.is_bot === true` 或 `author.login` 匹配 `/\[bot\]$/i`）与无正文纯 `APPROVED` 评审（`state === "APPROVED"` 且 `body.trim() === ""`），构建 `key -> state|body` 映射检测新增或编辑的人工反馈；`BLOCKED` 仅在 `mergeable === "MERGEABLE"`、无 pending/失败检查且 `reviewDecision !== "REVIEW_REQUIRED"` 下连续出现 2 轮时上报。
- **Rationale**: 保护维护者审批不被无意义重启重推作废，同时捕获评论正文编辑与真正卡死合并的规则阻断（未解决会话、签名提交、线性历史等），避免把正常等待审批（`REVIEW_REQUIRED`）误判为异常。
- **Alternatives considered**: 凡 `mergeStateStatus === "BLOCKED"` 立即退出。会在所有需要人工审批的 PR 上首轮即误报退出。
