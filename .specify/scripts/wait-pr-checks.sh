#!/usr/bin/env bash
# Wait for all CI checks of a PR to finish with restrained non-TTY-safe output.
#
# Usage: wait-pr-checks.sh [--interval SEC] [--max-errors N] <PR>
#
# Emits one start line, one line on each check-state change, and one final
# summary line (zero output during unchanged polling cycles). Fails fast when
# any check enters fail or cancel. WORKTREE_GH overrides gh.
set -euo pipefail

GH="${WORKTREE_GH:-gh}"
INTERVAL=15
MAX_ERRORS=5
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
    -h | --help)
      sed -n '2,8p' "$0"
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

echo "[wait-pr-checks] waiting for PR #${PR} checks (interval=${INTERVAL}s)"

prev_sig=""
errors=0

while :; do
  set +e
  "$GH" pr checks "$PR" --json bucket,name,state,link >"$OUT_FILE" 2>"$ERR_FILE"
  rc=$?
  set -e

  if [[ "$rc" -ne 0 && "$rc" -ne 8 && ! -s "$OUT_FILE" ]]; then
    err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
    if grep -qi "no checks reported" "$ERR_FILE"; then
      errors=0
      if [[ "$prev_sig" != "NO_CHECKS" ]]; then
        echo "[wait-pr-checks] no checks reported yet, waiting..."
        prev_sig="NO_CHECKS"
      fi
      sleep "$INTERVAL"
      continue
    fi
    errors=$((errors + 1))
    if [[ "$errors" -eq 1 ]]; then
      echo "[wait-pr-checks] query failed, retrying: ${err_msg:-exit $rc}" >&2
    fi
    if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
      die "aborted after ${MAX_ERRORS} consecutive query errors: ${err_msg:-exit $rc}"
    fi
    sleep "$INTERVAL"
    continue
  fi

  parsed="$(node -e '
const fs = require("node:fs");
const raw = fs.readFileSync(process.argv[1], "utf8").trim();
let items;
try {
  items = raw ? JSON.parse(raw) : [];
} catch (err) {
  process.stdout.write(JSON.stringify({ kind: "parse_error", message: String(err.message || err) }));
  process.exit(0);
}
if (!Array.isArray(items)) {
  process.stdout.write(JSON.stringify({ kind: "parse_error", message: "expected JSON array" }));
  process.exit(0);
}
if (items.length === 0) {
  process.stdout.write(JSON.stringify({ kind: "empty" }));
  process.exit(0);
}
const sorted = [...items].sort((a, b) => String(a.name ?? "").localeCompare(String(b.name ?? "")));
const failed = [];
const pending = [];
let passed = 0;
for (const item of sorted) {
  const bucket = String(item.bucket ?? "").toLowerCase();
  if (bucket === "fail" || bucket === "cancel") {
    failed.push({
      name: String(item.name ?? "<unnamed>"),
      state: String(item.state ?? bucket),
      link: String(item.link ?? ""),
    });
  } else if (bucket === "pass" || bucket === "skipping") {
    passed += 1;
  } else {
    pending.push(String(item.name ?? "<unnamed>"));
  }
}
const signature = sorted.map((item) => `${item.name ?? ""}=${item.bucket ?? ""}`).join(";");
if (failed.length > 0) {
  process.stdout.write(JSON.stringify({ kind: "failed", failed, total: sorted.length }));
} else if (pending.length === 0) {
  process.stdout.write(JSON.stringify({ kind: "passed", total: sorted.length }));
} else {
  const summary = `${passed}/${sorted.length} passed, ${pending.length} pending (${pending.join(", ")})`;
  process.stdout.write(JSON.stringify({ kind: "pending", signature, summary }));
}
' "$OUT_FILE")"

  kind="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).kind)' "$parsed")"

  case "$kind" in
    parse_error)
      err_msg="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).message)' "$parsed")"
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
    passed)
      total="$(node -e 'process.stdout.write(String(JSON.parse(process.argv[1]).total))' "$parsed")"
      echo "[wait-pr-checks] PASS: ${total} check(s) completed"
      exit 0
      ;;
    failed)
      node -e '
const data = JSON.parse(process.argv[1]);
for (const item of data.failed) {
  const link = item.link ? ` ${item.link}` : "";
  console.log(`[wait-pr-checks] FAILED: ${item.name} (${item.state})${link}`);
}
' "$parsed"
      exit 1
      ;;
    pending)
      errors=0
      sig="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).signature)' "$parsed")"
      if [[ "$sig" != "$prev_sig" ]]; then
        summary="$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).summary)' "$parsed")"
        echo "[wait-pr-checks] $summary"
        prev_sig="$sig"
      fi
      ;;
  esac

  sleep "$INTERVAL"
done
