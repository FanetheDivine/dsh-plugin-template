#!/usr/bin/env bash
# Wait for all CI checks of a PR to finish while monitoring all PR exceptions.
#
# Usage: wait-pr-checks.sh [--interval SEC] [--max-errors N] [--base-branch NAME] <PR>
#
# Emits one start line, one line on each check-state change, and one final
# summary line (zero output during unchanged polling cycles). Fails fast when
# any check fails/cancels or when the PR hits CONFLICTING, BEHIND, DRAFT,
# CLOSED, BASE_MISMATCH, or new non-bot FEEDBACK. Exits 0 on PASS or MERGED.
# WORKTREE_GH overrides gh.
set -euo pipefail

GH="${WORKTREE_GH:-gh}"
INTERVAL=15
MAX_ERRORS=5
BASE_BRANCH=""
PR=""

die() {
  echo "ERROR: [wait-pr-checks] $*" >&2
  exit 1
}

is_positive_int() {
  [[ "$1" =~ ^[1-9][0-9]*$ ]]
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --interval)
      [[ $# -ge 2 ]] || die "--interval requires a value"
      is_positive_int "$2" || die "--interval must be a positive integer"
      INTERVAL="$2"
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
      sed -n '2,10p' "$0"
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

VIEW_FILE="$TMP_DIR/view.json"
CHECKS_FILE="$TMP_DIR/checks.json"
ERR_FILE="$TMP_DIR/err.txt"
CHECKS_ERR_FILE="$TMP_DIR/checks_err.txt"
BASELINE_FILE="$TMP_DIR/baseline.json"
STATE_FILE="$TMP_DIR/state.json"

if ! "$GH" pr view "$PR" --json state,isDraft,mergeable,mergeStateStatus,baseRefName,baseRefOid,headRefName,headRefOid,reviewDecision,reviews,comments,closedAt,mergedAt,url >"$VIEW_FILE" 2>"$ERR_FILE"; then
  err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
  die "failed to read initial PR #${PR} baseline: ${err_msg:-unknown error}"
fi

node -e '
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
' "$VIEW_FILE" "$BASELINE_FILE" "$STATE_FILE" "$BASE_BRANCH"

echo "[wait-pr-checks] waiting for PR #${PR} checks (interval=${INTERVAL}s)"

prev_sig=""
errors=0

while :; do
  set +e
  "$GH" pr view "$PR" --json state,isDraft,mergeable,mergeStateStatus,baseRefName,baseRefOid,headRefName,headRefOid,reviewDecision,reviews,comments,closedAt,mergedAt,url >"$VIEW_FILE" 2>"$ERR_FILE"
  view_rc=$?
  set -e

  if [[ "$view_rc" -ne 0 ]]; then
    err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
    errors=$((errors + 1))
    if [[ "$errors" -eq 1 ]]; then
      echo "[wait-pr-checks] query failed, retrying: ${err_msg:-exit $view_rc}" >&2
    fi
    if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
      die "aborted after ${MAX_ERRORS} consecutive query errors: ${err_msg:-exit $view_rc}"
    fi
    sleep "$INTERVAL"
    continue
  fi

  : >"$CHECKS_FILE"
  : >"$CHECKS_ERR_FILE"
  set +e
  "$GH" pr checks "$PR" --json bucket,name,state,link >"$CHECKS_FILE" 2>"$CHECKS_ERR_FILE"
  checks_rc=$?
  set -e

  parsed="$(node -e '
const fs = require("node:fs");
const { execFileSync } = require("node:child_process");

const [viewPath, checksPath, checksErrPath, checksRcStr, baselinePath, statePath, prArg] = process.argv.slice(1);
const checksRc = Number(checksRcStr);

let d;
try {
  d = JSON.parse(fs.readFileSync(viewPath, "utf8"));
} catch (err) {
  const msg = String(err.message || err).replace(/[\r\n]+/g, " ");
  process.stdout.write(`parse_error\n${msg}\n`);
  process.exit(0);
}

const baseline = JSON.parse(fs.readFileSync(baselinePath, "utf8"));
const cache = JSON.parse(fs.readFileSync(statePath, "utf8"));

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
  fs.writeFileSync(statePath, JSON.stringify(cache));
  return behind;
};

const state = String(d.state ?? "");
const mergeable = String(d.mergeable ?? "");
const mergeStateStatus = String(d.mergeStateStatus ?? "");
const baseRefName = String(d.baseRefName ?? "");
const closedAt = d.closedAt ? String(d.closedAt) : (d.mergedAt ? String(d.mergedAt) : "none");
const reviewDecision = String(d.reviewDecision ?? "");
const urlSuffix = d.url ? ` ${d.url}` : "";

if (state === "MERGED") {
  process.stdout.write(`merged\n[wait-pr-checks] MERGED: PR #${prArg} is already merged${urlSuffix}\n`);
  process.exit(0);
}
if (state === "CLOSED") {
  process.stdout.write(`exception\n[wait-pr-checks] CLOSED: PR #${prArg} was closed (${closedAt})${urlSuffix}\n`);
  process.exit(0);
}
if (baseline.expectedBaseBranch && baseRefName && baseRefName !== baseline.expectedBaseBranch) {
  process.stdout.write(`exception\n[wait-pr-checks] BASE_MISMATCH: expected ${baseline.expectedBaseBranch}, got ${baseRefName}${urlSuffix}\n`);
  process.exit(0);
}
if (mergeable === "CONFLICTING" || mergeStateStatus === "DIRTY") {
  process.stdout.write(`exception\n[wait-pr-checks] CONFLICTING: PR #${prArg} has merge conflicts with ${baseRefName || "base"}${urlSuffix}\n`);
  process.exit(0);
}
if (d.isDraft === true || mergeStateStatus === "DRAFT") {
  process.stdout.write(`exception\n[wait-pr-checks] DRAFT: PR #${prArg} is a draft${urlSuffix}\n`);
  process.exit(0);
}
const isBehind = computeIsBehind(d);
if (mergeStateStatus === "BEHIND" || (mergeable !== "UNKNOWN" && isBehind)) {
  process.stdout.write(`exception\n[wait-pr-checks] BEHIND: PR #${prArg} is not synced with latest ${baseRefName || "base"}${urlSuffix}\n`);
  process.exit(0);
}

const currentFeedback = buildFeedbackMap(d);
const feedbackChanged = Object.entries(currentFeedback).some(
  ([k, v]) => !Object.prototype.hasOwnProperty.call(baseline.feedbackMap, k) || baseline.feedbackMap[k] !== v
);
const decisionChanged = reviewDecision === "CHANGES_REQUESTED" && baseline.reviewDecision !== "CHANGES_REQUESTED";
if (decisionChanged || feedbackChanged) {
  const reason = decisionChanged ? "reviewDecision=CHANGES_REQUESTED" : "new or updated review/comment";
  process.stdout.write(`exception\n[wait-pr-checks] FEEDBACK: PR #${prArg} received review feedback (${reason})${urlSuffix}\n`);
  process.exit(0);
}

const checksRaw = fs.readFileSync(checksPath, "utf8").trim();
const checksErr = fs.readFileSync(checksErrPath, "utf8");
if (checksRc !== 0 && checksRc !== 8 && !checksRaw) {
  if (/no checks reported/i.test(checksErr)) {
    process.stdout.write("empty\n");
    process.exit(0);
  }
  const firstErr = checksErr.split(/\r?\n/)[0] || `exit ${checksRc}`;
  process.stdout.write(`query_error\n${firstErr}\n`);
  process.exit(0);
}

let items;
try {
  items = checksRaw ? JSON.parse(checksRaw) : [];
} catch (err) {
  const msg = String(err.message || err).replace(/[\r\n]+/g, " ");
  process.stdout.write(`parse_error\n${msg}\n`);
  process.exit(0);
}
if (!Array.isArray(items)) {
  process.stdout.write("parse_error\nexpected JSON array\n");
  process.exit(0);
}
if (items.length === 0) {
  process.stdout.write("empty\n");
  process.exit(0);
}

const sorted = [...items].sort((a, b) => String(a.name ?? "").localeCompare(String(b.name ?? "")));
const failed = [];
const pending = [];
let passed = 0;
for (const item of sorted) {
  const bucket = String(item.bucket ?? "").toLowerCase();
  if (bucket === "fail" || bucket === "cancel") {
    const name = String(item.name ?? "<unnamed>");
    const itemState = String(item.state ?? bucket);
    const link = item.link ? ` ${item.link}` : "";
    failed.push(`[wait-pr-checks] FAILED: ${name} (${itemState})${link}`);
  } else if (bucket === "pass" || bucket === "skipping") {
    passed += 1;
  } else {
    pending.push(String(item.name ?? "<unnamed>"));
  }
}
const signature = sorted.map((item) => `${item.name ?? ""}=${item.bucket ?? ""}`).join(";");
if (failed.length > 0) {
  process.stdout.write(`failed\n${failed.join("\n")}\n`);
} else if (pending.length === 0) {
  process.stdout.write(`passed\n${sorted.length}\n`);
} else {
  const summary = `${passed}/${sorted.length} passed, ${pending.length} pending (${pending.join(", ")})`;
  process.stdout.write(`pending\n${signature}\n${summary}\n`);
}
' "$VIEW_FILE" "$CHECKS_FILE" "$CHECKS_ERR_FILE" "$checks_rc" "$BASELINE_FILE" "$STATE_FILE" "$PR")"

  kind="${parsed%%$'\n'*}"
  rest="${parsed#*$'\n'}"

  case "$kind" in
    query_error)
      err_msg="$rest"
      errors=$((errors + 1))
      if [[ "$errors" -eq 1 ]]; then
        echo "[wait-pr-checks] query failed, retrying: $err_msg" >&2
      fi
      if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
        die "aborted after ${MAX_ERRORS} consecutive query errors: $err_msg"
      fi
      ;;
    parse_error)
      err_msg="$rest"
      errors=$((errors + 1))
      if [[ "$errors" -eq 1 ]]; then
        echo "[wait-pr-checks] invalid response, retrying: $err_msg" >&2
      fi
      if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
        die "aborted after ${MAX_ERRORS} consecutive parse errors: $err_msg"
      fi
      ;;
    empty)
      errors=0
      if [[ "$prev_sig" != "NO_CHECKS" ]]; then
        echo "[wait-pr-checks] no checks reported yet, waiting..."
        prev_sig="NO_CHECKS"
      fi
      ;;
    merged)
      printf '%s\n' "$rest"
      exit 0
      ;;
    exception)
      printf '%s\n' "$rest"
      exit 1
      ;;
    passed)
      echo "[wait-pr-checks] PASS: ${rest} check(s) completed"
      exit 0
      ;;
    failed)
      printf '%s\n' "$rest"
      exit 1
      ;;
    pending)
      errors=0
      {
        IFS= read -r sig || true
        IFS= read -r summary || true
      } <<<"$rest"
      if [[ "$sig" != "$prev_sig" ]]; then
        echo "[wait-pr-checks] $summary"
        prev_sig="$sig"
      fi
      ;;
  esac

  sleep "$INTERVAL"
done
