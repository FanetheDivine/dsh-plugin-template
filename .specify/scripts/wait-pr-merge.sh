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

if ! "$GH" pr view "$PR" --json reviews,comments >"$OUT_FILE" 2>"$ERR_FILE"; then
  err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
  die "failed to read initial PR #${PR} baseline: ${err_msg:-unknown error}"
fi

base="$(node -e '
const fs = require("node:fs");
const d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const count = (Array.isArray(d.reviews) ? d.reviews.length : 0) + (Array.isArray(d.comments) ? d.comments.length : 0);
process.stdout.write(String(count));
' "$OUT_FILE")"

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
let d;
try {
  d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
} catch (err) {
  process.stdout.write(JSON.stringify({ kind: "parse_error", message: String(err.message || err) }));
  process.exit(0);
}
const state = String(d.state ?? "");
const mergedAt = d.mergedAt ? String(d.mergedAt) : "none";
const mergeable = String(d.mergeable ?? "");
const reviewDecision = String(d.reviewDecision ?? "");
const reviews = Array.isArray(d.reviews) ? d.reviews.length : 0;
const comments = Array.isArray(d.comments) ? d.comments.length : 0;

if (state === "MERGED") {
  process.stdout.write(JSON.stringify({ kind: "done", token: "MERGED" }));
} else if (state === "CLOSED") {
  process.stdout.write(JSON.stringify({ kind: "done", token: `CLOSED ${mergedAt}` }));
} else if (mergeable === "CONFLICTING") {
  process.stdout.write(JSON.stringify({ kind: "done", token: "CONFLICTING" }));
} else if (reviewDecision === "CHANGES_REQUESTED" || reviews + comments > base) {
  process.stdout.write(JSON.stringify({ kind: "done", token: "FEEDBACK" }));
} else {
  const signature = `${state}|${mergeable}|${reviewDecision}|${reviews}|${comments}`;
  const summary = `state=${state || "UNKNOWN"} mergeable=${mergeable || "UNKNOWN"} review=${reviewDecision || "NONE"}`;
  process.stdout.write(JSON.stringify({ kind: "waiting", signature, summary }));
}
' "$OUT_FILE" "$base")"

    kind="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).kind)' "$parsed")"
    case "$kind" in
      parse_error)
        err_msg="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).message)' "$parsed")"
        errors=$((errors + 1))
        if [[ "$errors" -eq 1 ]]; then
          echo "[wait-pr-merge] invalid response, retrying: $err_msg" >&2
        fi
        if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
          die "aborted after ${MAX_ERRORS} consecutive parse errors: $err_msg"
        fi
        ;;
      done)
        token="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).token)' "$parsed")"
        echo "$token"
        exit 0
        ;;
      waiting)
        errors=0
        sig="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).signature)' "$parsed")"
        if [[ "$sig" != "$prev_sig" ]]; then
          summary="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).summary)' "$parsed")"
          echo "[wait-pr-merge] $summary" >&2
          prev_sig="$sig"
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
