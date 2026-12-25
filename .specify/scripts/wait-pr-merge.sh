#!/usr/bin/env bash
# Wait for a PR to be merged or hit any PR exception.
#
# Usage: wait-pr-merge.sh [--initial-interval SEC] [--long-interval SEC]
#                         [--switch-after SEC] [--max-errors N]
#                         [--base-branch NAME] <PR>
#
# Progress lines are written to stderr only on start and state changes (zero
# output during unchanged cycles). Prints one terminal token to stdout:
# MERGED, CLOSED <closedAt>, BASE_MISMATCH <branch>, CONFLICTING, DRAFT, BEHIND,
# FEEDBACK, CHECKS_FAILED, or BLOCKED. WORKTREE_GH overrides gh.
set -euo pipefail

GH="${WORKTREE_GH:-gh}"
INITIAL_INTERVAL=10
LONG_INTERVAL=30
SWITCH_AFTER=300
MAX_ERRORS=5
BASE_BRANCH=""
PR=""

die() {
  echo "ERROR: [wait-pr-merge] $*" >&2
  exit 1
}

is_positive_int() {
  [[ "$1" =~ ^[1-9][0-9]*$ ]]
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --initial-interval)
      [[ $# -ge 2 ]] || die "--initial-interval requires a value"
      is_positive_int "$2" || die "--initial-interval must be a positive integer"
      INITIAL_INTERVAL="$2"
      shift
      ;;
    --long-interval)
      [[ $# -ge 2 ]] || die "--long-interval requires a value"
      is_positive_int "$2" || die "--long-interval must be a positive integer"
      LONG_INTERVAL="$2"
      shift
      ;;
    --switch-after)
      [[ $# -ge 2 ]] || die "--switch-after requires a value"
      is_positive_int "$2" || die "--switch-after must be a positive integer"
      SWITCH_AFTER="$2"
      shift
      ;;
    --max-errors)
      [[ $# -ge 2 ]] || die "--max-errors requires a value"
      is_positive_int "$2" || die "--max-errors must be a positive integer"
      MAX_ERRORS="$2"
      shift
      ;;
    --base-branch)
      [[ $# -ge 2 ]] || die "--base-branch requires a value"
      BASE_BRANCH="$2"
      shift
      ;;
    -h | --help)
      sed -n '2,11p' "$0"
      exit 0
      ;;
    -*)
      die "unknown argument: $1"
      ;;
    *)
      [[ -z "$PR" ]] || die "unexpected argument: $1"
      PR="$1"
      ;;
  esac
  shift
done

[[ -n "$PR" ]] || die "PR number, URL, or branch is required"

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

OUT_FILE="$TMP_DIR/out.json"
ERR_FILE="$TMP_DIR/err.txt"
BASELINE_FILE="$TMP_DIR/baseline.json"
STATE_FILE="$TMP_DIR/state.json"

if ! "$GH" pr view "$PR" --json state,isDraft,mergedAt,closedAt,mergeable,mergeStateStatus,baseRefName,baseRefOid,headRefName,headRefOid,reviewDecision,reviews,comments,statusCheckRollup,url >"$OUT_FILE" 2>"$ERR_FILE"; then
  err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
  die "failed to read initial PR #${PR} baseline: ${err_msg:-unknown error}"
fi

base_info="$(node -e '
const fs = require("node:fs");
const d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const expectedBase = String(process.argv[4] || d.baseRefName || "");
const isBot = (item) => {
  const author = item && typeof item === "object" ? item.author : null;
  if (!author || typeof author !== "object") return false;
  if (author.is_bot === true) return true;
  return /\[bot\]$/i.test(String(author.login ?? ""));
};
const isEmptyApproval = (item) =>
  String(item?.state ?? "").toUpperCase() === "APPROVED" &&
  String(item?.body ?? "").trim() === "";
const feedbackMap = {};
(Array.isArray(d.reviews) ? d.reviews : []).forEach((item, idx) => {
  if (isBot(item) || isEmptyApproval(item)) return;
  const login = String(item?.author?.login ?? "");
  const ts = String(item?.submittedAt ?? "");
  const key = item?.id ? `review:${item.id}` : `review:${idx}:${login}:${ts}`;
  feedbackMap[key] = `${String(item?.state ?? "")}|${String(item?.body ?? "")}`;
});
(Array.isArray(d.comments) ? d.comments : []).forEach((item, idx) => {
  if (isBot(item)) return;
  const login = String(item?.author?.login ?? "");
  const ts = String(item?.createdAt ?? "");
  const key = item?.id ? `comment:${item.id}` : `comment:${idx}:${login}:${ts}`;
  feedbackMap[key] = `COMMENT|${String(item?.body ?? "")}`;
});
const baseline = {
  reviewDecision: String(d.reviewDecision ?? ""),
  expectedBaseBranch: expectedBase,
  baseRefOid: String(d.baseRefOid ?? ""),
  headRefOid: String(d.headRefOid ?? ""),
  feedbackMap,
};
fs.writeFileSync(process.argv[2], JSON.stringify(baseline));
fs.writeFileSync(process.argv[3], JSON.stringify({ checkedBaseOid: "", checkedHeadOid: "", isBehind: false, blockedStreak: 0 }));
process.stdout.write(`${Object.keys(feedbackMap).length}\n${expectedBase || "unknown"}\n`);
' "$OUT_FILE" "$BASELINE_FILE" "$STATE_FILE" "$BASE_BRANCH")"

{
  IFS= read -r base_count || true
  IFS= read -r base_branch_label || true
} <<<"$base_info"

echo "[wait-pr-merge] waiting for PR #${PR} merge or exceptions (base=${base_branch_label}, baseline=${base_count})" >&2

start="$(date +%s)"
prev_sig=""
errors=0

while :; do
  set +e
  "$GH" pr view "$PR" --json state,isDraft,mergedAt,closedAt,mergeable,mergeStateStatus,baseRefName,baseRefOid,headRefName,headRefOid,reviewDecision,reviews,comments,statusCheckRollup,url >"$OUT_FILE" 2>"$ERR_FILE"
  rc=$?
  set -e

  if [[ "$rc" -ne 0 ]]; then
    err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
    errors=$((errors + 1))
    if [[ "$errors" -eq 1 ]]; then
      echo "[wait-pr-merge] query failed, retrying: ${err_msg:-exit $rc}" >&2
    fi
    if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
      die "aborted after ${MAX_ERRORS} consecutive query errors: ${err_msg:-exit $rc}"
    fi
  else
    parsed="$(node -e '
const fs = require("node:fs");
const { execFileSync } = require("node:child_process");

const [outPath, baselinePath, statePath, prArg] = process.argv.slice(1);

let d;
try {
  d = JSON.parse(fs.readFileSync(outPath, "utf8"));
} catch (err) {
  const msg = String(err.message || err).replace(/[\r\n]+/g, " ");
  process.stdout.write(`parse_error\n${msg}\n`);
  process.exit(0);
}

const baseline = JSON.parse(fs.readFileSync(baselinePath, "utf8"));
const cache = JSON.parse(fs.readFileSync(statePath, "utf8"));
let cacheDirty = false;

const isBot = (item) => {
  const author = item && typeof item === "object" ? item.author : null;
  if (!author || typeof author !== "object") return false;
  if (author.is_bot === true) return true;
  return /\[bot\]$/i.test(String(author.login ?? ""));
};
const isEmptyApproval = (item) =>
  String(item?.state ?? "").toUpperCase() === "APPROVED" &&
  String(item?.body ?? "").trim() === "";

const buildFeedbackMap = (doc) => {
  const map = {};
  (Array.isArray(doc.reviews) ? doc.reviews : []).forEach((item, idx) => {
    if (isBot(item) || isEmptyApproval(item)) return;
    const login = String(item?.author?.login ?? "");
    const ts = String(item?.submittedAt ?? "");
    const key = item?.id ? `review:${item.id}` : `review:${idx}:${login}:${ts}`;
    map[key] = `${String(item?.state ?? "")}|${String(item?.body ?? "")}`;
  });
  (Array.isArray(doc.comments) ? doc.comments : []).forEach((item, idx) => {
    if (isBot(item)) return;
    const login = String(item?.author?.login ?? "");
    const ts = String(item?.createdAt ?? "");
    const key = item?.id ? `comment:${item.id}` : `comment:${idx}:${login}:${ts}`;
    map[key] = `COMMENT|${String(item?.body ?? "")}`;
  });
  return map;
};

const computeIsBehind = (doc) => {
  const mergeStateStatus = String(doc.mergeStateStatus ?? "");
  if (mergeStateStatus === "BEHIND") return true;
  const baseOid = String(doc.baseRefOid ?? "");
  const headOid = String(doc.headRefOid ?? "");
  const baseBranch = String(doc.baseRefName ?? "");
  const headBranch = String(doc.headRefName ?? "");
  if (!baseOid || !headOid) return false;
  if (cache.checkedBaseOid === baseOid && cache.checkedHeadOid === headOid) {
    return Boolean(cache.isBehind);
  }
  let inRepo = false;
  try {
    execFileSync("git", ["rev-parse", "--is-inside-work-tree"], { stdio: "ignore" });
    inRepo = true;
  } catch {}
  const hex40 = /^[0-9a-f]{40}$/i;
  const hasCommit = (oid) => {
    try {
      execFileSync("git", ["cat-file", "-e", `${oid}^{commit}`], { stdio: "ignore" });
      return true;
    } catch {
      return false;
    }
  };
  let behind = false;
  let resolvedByGit = false;
  if (inRepo && hex40.test(baseOid) && hex40.test(headOid)) {
    if (!hasCommit(baseOid) && baseBranch) {
      try { execFileSync("git", ["fetch", "--quiet", "origin", baseBranch], { stdio: "ignore" }); } catch {}
    }
    if (!hasCommit(headOid) && headBranch) {
      try { execFileSync("git", ["fetch", "--quiet", "origin", headBranch], { stdio: "ignore" }); } catch {}
    }
    if (hasCommit(baseOid) && hasCommit(headOid)) {
      resolvedByGit = true;
      try {
        execFileSync("git", ["merge-base", "--is-ancestor", baseOid, headOid], { stdio: "ignore" });
        behind = false;
      } catch {
        behind = true;
      }
    }
  }
  if (!resolvedByGit) {
    behind = Boolean(baseline.baseRefOid && baseOid !== baseline.baseRefOid && headOid === baseline.headRefOid);
  }
  cache.checkedBaseOid = baseOid;
  cache.checkedHeadOid = headOid;
  cache.isBehind = behind;
  cacheDirty = true;
  return behind;
};

const state = String(d.state ?? "");
const closedAt = d.closedAt ? String(d.closedAt) : (d.mergedAt ? String(d.mergedAt) : "none");
const mergeable = String(d.mergeable ?? "");
const mergeStateStatus = String(d.mergeStateStatus ?? "");
const baseRefName = String(d.baseRefName ?? "");
const headOid = String(d.headRefOid ?? "");
const reviewDecision = String(d.reviewDecision ?? "");
const urlSuffix = d.url ? ` ${d.url}` : "";

const rollup = Array.isArray(d.statusCheckRollup) ? d.statusCheckRollup : [];
const failedChecks = [];
const pendingChecks = [];
let passedChecks = 0;
for (const item of rollup) {
  if (!item || typeof item !== "object") continue;
  const name = String(item.name ?? item.context ?? item.workflowName ?? "<unnamed>");
  const link = item.detailsUrl || item.targetUrl || item.link || "";
  const linkSuffix = link ? ` ${link}` : "";
  if (typeof item.bucket === "string") {
    const bucket = item.bucket.toLowerCase();
    if (bucket === "fail" || bucket === "cancel") {
      failedChecks.push(`[wait-pr-merge] FAILED: ${name} (${item.state ?? bucket})${linkSuffix}`);
    } else if (bucket === "pass" || bucket === "skipping") {
      passedChecks += 1;
    } else {
      pendingChecks.push(name);
    }
    continue;
  }
  if ("status" in item || item.__typename === "CheckRun") {
    const itemStatus = String(item.status ?? "").toUpperCase();
    const conclusion = String(item.conclusion ?? "").toUpperCase();
    if (itemStatus !== "COMPLETED" && !conclusion) {
      pendingChecks.push(name);
    } else if (conclusion === "SUCCESS" || conclusion === "SKIPPED" || conclusion === "NEUTRAL") {
      passedChecks += 1;
    } else {
      failedChecks.push(`[wait-pr-merge] FAILED: ${name} (${conclusion || itemStatus || "FAILED"})${linkSuffix}`);
    }
  } else {
    const ctxState = String(item.state ?? "").toUpperCase();
    if (ctxState === "SUCCESS") {
      passedChecks += 1;
    } else if (ctxState === "PENDING" || ctxState === "EXPECTED" || !ctxState) {
      pendingChecks.push(name);
    } else {
      failedChecks.push(`[wait-pr-merge] FAILED: ${name} (${ctxState})${linkSuffix}`);
    }
  }
}

const currentFeedback = buildFeedbackMap(d);
const feedbackChanged = Object.entries(currentFeedback).some(
  ([k, v]) => !Object.prototype.hasOwnProperty.call(baseline.feedbackMap, k) || baseline.feedbackMap[k] !== v
);
const decisionChanged = reviewDecision === "CHANGES_REQUESTED" && baseline.reviewDecision !== "CHANGES_REQUESTED";

const finish = (out) => {
  if (cacheDirty) {
    fs.writeFileSync(statePath, JSON.stringify(cache));
  }
  process.stdout.write(out);
  process.exit(0);
};

if (state === "MERGED") {
  finish("done\nMERGED\n");
}
if (state === "CLOSED") {
  finish(`done\nCLOSED ${closedAt}\n`);
}
if (baseline.expectedBaseBranch && baseRefName && baseRefName !== baseline.expectedBaseBranch) {
  finish(`done\nBASE_MISMATCH ${baseRefName}\n[wait-pr-merge] BASE_MISMATCH: expected ${baseline.expectedBaseBranch}, got ${baseRefName}${urlSuffix}\n`);
}
if (mergeable === "CONFLICTING" || mergeStateStatus === "DIRTY") {
  finish(`done\nCONFLICTING\n[wait-pr-merge] CONFLICTING: PR #${prArg} conflicts with ${baseRefName || "base"}${urlSuffix}\n`);
}
if (d.isDraft === true || mergeStateStatus === "DRAFT") {
  finish(`done\nDRAFT\n[wait-pr-merge] DRAFT: PR #${prArg} is a draft${urlSuffix}\n`);
}
const isBehind = computeIsBehind(d);
if (mergeStateStatus === "BEHIND" || (mergeable !== "UNKNOWN" && isBehind)) {
  finish(`done\nBEHIND\n[wait-pr-merge] BEHIND: PR #${prArg} is not synced with latest ${baseRefName || "base"}${urlSuffix}\n`);
}
if (decisionChanged || feedbackChanged) {
  const reason = decisionChanged ? "reviewDecision=CHANGES_REQUESTED" : "new or updated review/comment";
  finish(`done\nFEEDBACK\n[wait-pr-merge] FEEDBACK: ${reason}${urlSuffix}\n`);
}
if (failedChecks.length > 0 || (mergeStateStatus === "UNSTABLE" && pendingChecks.length === 0)) {
  if (failedChecks.length === 0) {
    failedChecks.push(`[wait-pr-merge] FAILED: mergeStateStatus=UNSTABLE${urlSuffix}`);
  }
  finish(`done\nCHECKS_FAILED\n${failedChecks.join("\n")}\n`);
}

const unexpectedBlocked =
  mergeStateStatus === "BLOCKED" &&
  mergeable === "MERGEABLE" &&
  pendingChecks.length === 0 &&
  failedChecks.length === 0 &&
  (reviewDecision === "" || reviewDecision === "APPROVED");
const nextStreak = unexpectedBlocked ? (Number(cache.blockedStreak) || 0) + 1 : 0;
if (nextStreak !== (Number(cache.blockedStreak) || 0)) {
  cache.blockedStreak = nextStreak;
  cacheDirty = true;
}
if (nextStreak >= 2) {
  finish(`done\nBLOCKED\n[wait-pr-merge] BLOCKED: PR #${prArg} checks passed and no approval required, but mergeStateStatus=BLOCKED${urlSuffix}\n`);
}

const checksLabel =
  rollup.length === 0
    ? "NONE"
    : pendingChecks.length > 0
      ? `${passedChecks}/${rollup.length} (${pendingChecks.length} pending)`
      : `${passedChecks}/${rollup.length}`;
const signature = `${state}|${mergeable}|${mergeStateStatus}|${reviewDecision}|${baseRefName}|${headOid}|${checksLabel}|${Object.keys(currentFeedback).length}`;
const summary = `state=${state || "UNKNOWN"} mergeable=${mergeable || "UNKNOWN"} mergeState=${mergeStateStatus || "UNKNOWN"} review=${reviewDecision || "NONE"} checks=${checksLabel}`;
finish(`waiting\n${signature}\n${summary}\n`);
' "$OUT_FILE" "$BASELINE_FILE" "$STATE_FILE" "$PR")"

    kind="${parsed%%$'\n'*}"
    after_kind="${parsed#*$'\n'}"
    field1="${after_kind%%$'\n'*}"
    if [[ "$after_kind" == *$'\n'* ]]; then
      field2="${after_kind#*$'\n'}"
    else
      field2=""
    fi

    case "$kind" in
      parse_error)
        err_msg="$field1"
        errors=$((errors + 1))
        if [[ "$errors" -eq 1 ]]; then
          echo "[wait-pr-merge] invalid response, retrying: $err_msg" >&2
        fi
        if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
          die "aborted after ${MAX_ERRORS} consecutive parse errors: $err_msg"
        fi
        ;;
      done)
        if [[ -n "$field2" ]]; then
          printf '%s\n' "$field2" >&2
        fi
        echo "$field1"
        exit 0
        ;;
      waiting)
        errors=0
        if [[ "$field1" != "$prev_sig" ]]; then
          echo "[wait-pr-merge] $field2" >&2
          prev_sig="$field1"
        fi
        ;;
    esac
  fi

  if (( $(date +%s) - start < SWITCH_AFTER )); then
    sleep "$INITIAL_INTERVAL"
  else
    sleep "$LONG_INTERVAL"
  fi
done
