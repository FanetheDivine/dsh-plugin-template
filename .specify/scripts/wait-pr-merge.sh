#!/usr/bin/env bash
# Wait for a PR to be merged, closed, conflicting, or receive review feedback.
#
# Usage: wait-pr-merge.sh [--initial-interval SEC] [--long-interval SEC]
#                         [--switch-after SEC] [--max-errors N] <PR>
#
# Progress lines are written to stderr only on start and state changes (zero
# output during unchanged cycles). Prints one terminal token to stdout:
# MERGED, CLOSED <mergedAt>, CONFLICTING, or FEEDBACK. WORKTREE_GH overrides gh.
set -euo pipefail

GH="${WORKTREE_GH:-gh}"
INITIAL_INTERVAL=10
LONG_INTERVAL=30
SWITCH_AFTER=300
MAX_ERRORS=5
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
    -h | --help)
      sed -n '2,9p' "$0"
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

if ! "$GH" pr view "$PR" --json reviewDecision,reviews,comments >"$OUT_FILE" 2>"$ERR_FILE"; then
  err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
  die "failed to read initial PR #${PR} baseline: ${err_msg:-unknown error}"
fi

base_info="$(node -e '
const fs = require("node:fs");
const d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const isBot = (item) => {
  const author = item && typeof item === "object" ? item.author : null;
  if (!author || typeof author !== "object") return false;
  if (author.is_bot === true) return true;
  return /\[bot\]$/i.test(String(author.login ?? ""));
};
const reviews = Array.isArray(d.reviews) ? d.reviews.filter((item) => !isBot(item)).length : 0;
const comments = Array.isArray(d.comments) ? d.comments.filter((item) => !isBot(item)).length : 0;
const decision = String(d.reviewDecision ?? "");
process.stdout.write(`${reviews + comments}\n${decision}\n`);
' "$OUT_FILE")"

{
  IFS= read -r base || true
  IFS= read -r base_decision || true
} <<<"$base_info"

echo "[wait-pr-merge] waiting for PR #${PR} merge or feedback (baseline=${base})" >&2

start="$(date +%s)"
prev_sig=""
errors=0

while :; do
  set +e
  "$GH" pr view "$PR" --json state,mergedAt,mergeable,reviewDecision,reviews,comments >"$OUT_FILE" 2>"$ERR_FILE"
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
const base = Number(process.argv[2]);
const baseDecision = String(process.argv[3] ?? "");
const isBot = (item) => {
  const author = item && typeof item === "object" ? item.author : null;
  if (!author || typeof author !== "object") return false;
  if (author.is_bot === true) return true;
  return /\[bot\]$/i.test(String(author.login ?? ""));
};
let d;
try {
  d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
} catch (err) {
  const msg = String(err.message || err).replace(/[\r\n]+/g, " ");
  process.stdout.write(`parse_error\n${msg}\n`);
  process.exit(0);
}
const state = String(d.state ?? "");
const mergedAt = d.mergedAt ? String(d.mergedAt) : "none";
const mergeable = String(d.mergeable ?? "");
const reviewDecision = String(d.reviewDecision ?? "");
const reviews = Array.isArray(d.reviews) ? d.reviews.filter((item) => !isBot(item)).length : 0;
const comments = Array.isArray(d.comments) ? d.comments.filter((item) => !isBot(item)).length : 0;

if (state === "MERGED") {
  process.stdout.write("done\nMERGED\n");
} else if (state === "CLOSED") {
  process.stdout.write(`done\nCLOSED ${mergedAt}\n`);
} else if (mergeable === "CONFLICTING") {
  process.stdout.write("done\nCONFLICTING\n");
} else if ((reviewDecision === "CHANGES_REQUESTED" && baseDecision !== "CHANGES_REQUESTED") || reviews + comments > base) {
  process.stdout.write("done\nFEEDBACK\n");
} else {
  const signature = `${state}|${mergeable}|${reviewDecision}|${reviews}|${comments}`;
  const summary = `state=${state || "UNKNOWN"} mergeable=${mergeable || "UNKNOWN"} review=${reviewDecision || "NONE"}`;
  process.stdout.write(`waiting\n${signature}\n${summary}\n`);
}
' "$OUT_FILE" "$base" "$base_decision")"

    {
      IFS= read -r kind || true
      IFS= read -r field1 || true
      IFS= read -r field2 || true
    } <<<"$parsed"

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
