#!/usr/bin/env bash
# Wait for a GitHub Actions workflow run to complete with restrained output.
#
# Usage: wait-ci-run.sh [--interval SEC] [--max-errors N] <run-id>
#
# Emits one start line, one line when status changes, and one final result line
# (zero output during unchanged polling cycles). Exits 0 on success/skipped/neutral,
# non-zero otherwise. WORKTREE_GH overrides gh.
set -euo pipefail

GH="${WORKTREE_GH:-gh}"
INTERVAL=15
MAX_ERRORS=5
RUN_ID=""

die() {
  echo "ERROR: [wait-ci-run] $*" >&2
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
    -h | --help)
      sed -n '2,8p' "$0"
      exit 0
      ;;
    -*)
      die "unknown argument: $1"
      ;;
    *)
      [[ -z "$RUN_ID" ]] || die "unexpected argument: $1"
      RUN_ID="$1"
      ;;
  esac
  shift
done

[[ -n "$RUN_ID" ]] || die "workflow run id is required"

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

OUT_FILE="$TMP_DIR/out.json"
ERR_FILE="$TMP_DIR/err.txt"

echo "[wait-ci-run] waiting for run #${RUN_ID} (interval=${INTERVAL}s)"

prev_sig=""
errors=0

while :; do
  set +e
  "$GH" run view "$RUN_ID" --json status,conclusion,name,url >"$OUT_FILE" 2>"$ERR_FILE"
  rc=$?
  set -e

  if [[ "$rc" -ne 0 ]]; then
    err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
    errors=$((errors + 1))
    if [[ "$errors" -eq 1 ]]; then
      echo "[wait-ci-run] query failed, retrying: ${err_msg:-exit $rc}" >&2
    fi
    if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
      die "aborted after ${MAX_ERRORS} consecutive query errors: ${err_msg:-exit $rc}"
    fi
    sleep "$INTERVAL"
    continue
  fi

  parsed="$(node -e '
const fs = require("node:fs");
let d;
try {
  d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
} catch (err) {
  process.stdout.write(JSON.stringify({ kind: "parse_error", message: String(err.message || err) }));
  process.exit(0);
}
const name = String(d.name ?? "workflow");
const status = String(d.status ?? "unknown");
const conclusion = String(d.conclusion ?? "");
const url = String(d.url ?? "");
if (status === "completed") {
  const ok = conclusion === "success" || conclusion === "skipped" || conclusion === "neutral";
  process.stdout.write(JSON.stringify({ kind: ok ? "passed" : "failed", name, conclusion, url }));
} else {
  process.stdout.write(JSON.stringify({ kind: "running", signature: `${name}|${status}`, summary: `${name}: ${status}` }));
}
' "$OUT_FILE")"

  kind="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).kind)' "$parsed")"
  case "$kind" in
    parse_error)
      err_msg="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).message)' "$parsed")"
      errors=$((errors + 1))
      if [[ "$errors" -eq 1 ]]; then
        echo "[wait-ci-run] invalid response, retrying: $err_msg" >&2
      fi
      if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
        die "aborted after ${MAX_ERRORS} consecutive parse errors: $err_msg"
      fi
      ;;
    passed)
      node -e '
const d = JSON.parse(process.argv[1]);
const url = d.url ? ` ${d.url}` : "";
console.log(`[wait-ci-run] PASS: ${d.name} (${d.conclusion})${url}`);
' "$parsed"
      exit 0
      ;;
    failed)
      node -e '
const d = JSON.parse(process.argv[1]);
const url = d.url ? ` ${d.url}` : "";
console.log(`[wait-ci-run] FAILED: ${d.name} (${d.conclusion || "unknown"})${url}`);
' "$parsed"
      exit 1
      ;;
    running)
      errors=0
      sig="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).signature)' "$parsed")"
      if [[ "$sig" != "$prev_sig" ]]; then
        summary="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).summary)' "$parsed")"
        echo "[wait-ci-run] $summary"
        prev_sig="$sig"
      fi
      ;;
  esac

  sleep "$INTERVAL"
done
