#!/usr/bin/env bash
# Wait until the npm registry reports the target version as the latest version.
#
# Usage: wait-npm-version.sh [--package NAME] [--version VERSION]
#                            [--interval SEC] [--timeout SEC] [--max-errors N]
#
# Package name and version default to the repository package.json. Emits one
# start line, one line when the observed version changes, and one final result
# line (zero output during unchanged polling cycles). Exits 0 when the observed
# version matches; non-zero on timeout, repeated query errors, or invalid args.
# NPM_BIN overrides npm.
set -euo pipefail

NPM="${NPM_BIN:-npm}"
INTERVAL=10
TIMEOUT=300
MAX_ERRORS=5
PACKAGE=""
VERSION=""
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
PKG_FILE="$ROOT_DIR/package.json"

die() {
  echo "ERROR: [wait-npm-version] $*" >&2
  exit 1
}

is_positive_int() {
  [[ "$1" =~ ^[1-9][0-9]*$ ]]
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package)
      [[ $# -ge 2 ]] || die "--package requires a value"
      PACKAGE="$2"
      shift
      ;;
    --version)
      [[ $# -ge 2 ]] || die "--version requires a value"
      VERSION="$2"
      shift
      ;;
    --interval)
      [[ $# -ge 2 ]] || die "--interval requires a value"
      is_positive_int "$2" || die "--interval must be a positive integer"
      INTERVAL="$2"
      shift
      ;;
    --timeout)
      [[ $# -ge 2 ]] || die "--timeout requires a value"
      is_positive_int "$2" || die "--timeout must be a positive integer"
      TIMEOUT="$2"
      shift
      ;;
    --max-errors)
      [[ $# -ge 2 ]] || die "--max-errors requires a value"
      is_positive_int "$2" || die "--max-errors must be a positive integer"
      MAX_ERRORS="$2"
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
      die "unexpected argument: $1"
      ;;
  esac
  shift
done

if [[ -z "$PACKAGE" || -z "$VERSION" ]]; then
  [[ -f "$PKG_FILE" ]] || die "package.json not found: $PKG_FILE"
  pkg_fields="$(node -e '
const fs = require("node:fs");
let d;
try {
  d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
} catch (err) {
  console.error("invalid package.json: " + String(err.message || err));
  process.exit(1);
}
const name = d && typeof d.name === "string" ? d.name.trim() : "";
const version = d && typeof d.version === "string" ? d.version.trim() : "";
process.stdout.write(name + "\n" + version);
' "$PKG_FILE")" || die "failed to read $PKG_FILE"
  pkg_name="${pkg_fields%%$'\n'*}"
  pkg_version="${pkg_fields#*$'\n'}"
  [[ -n "$PACKAGE" ]] || PACKAGE="$pkg_name"
  [[ -n "$VERSION" ]] || VERSION="$pkg_version"
fi

[[ -n "$PACKAGE" ]] || die "package name is empty"
[[ -n "$VERSION" ]] || die "target version is empty"

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

ERR_FILE="$TMP_DIR/err.txt"

echo "[wait-npm-version] waiting for ${PACKAGE}@${VERSION} (interval=${INTERVAL}s, timeout=${TIMEOUT}s)"

start="$(date +%s)"
prev_version=""
last_version=""
errors=0

while :; do
  now="$(date +%s)"
  if (( now - start >= TIMEOUT )); then
    if [[ -n "$last_version" ]]; then
      echo "[wait-npm-version] TIMEOUT: ${PACKAGE} expected ${VERSION}, last=${last_version} after ${TIMEOUT}s"
    else
      echo "[wait-npm-version] TIMEOUT: ${PACKAGE} expected ${VERSION}, no version observed after ${TIMEOUT}s"
    fi
    exit 1
  fi

  set +e
  out="$("$NPM" view "$PACKAGE" version 2>"$ERR_FILE")"
  rc=$?
  set -e

  current="$(printf '%s' "$out" | tr -d '\r' | awk 'NF { gsub(/^[ \t]+|[ \t]+$/, ""); print; exit }')"

  if [[ "$rc" -ne 0 || -z "$current" ]]; then
    err_msg="$(head -n 1 "$ERR_FILE" | tr -d '\r')"
    [[ -n "$err_msg" ]] || err_msg="empty response"
    errors=$((errors + 1))
    if [[ "$errors" -eq 1 ]]; then
      echo "[wait-npm-version] query failed, retrying: ${err_msg}" >&2
    fi
    if [[ "$errors" -ge "$MAX_ERRORS" ]]; then
      die "aborted after ${MAX_ERRORS} consecutive query errors: ${err_msg}"
    fi
  else
    errors=0
    last_version="$current"
    if [[ "$current" == "$VERSION" ]]; then
      echo "[wait-npm-version] MATCH: ${PACKAGE}@${current}"
      exit 0
    fi
    if [[ "$current" != "$prev_version" ]]; then
      echo "[wait-npm-version] current=${current}"
      prev_version="$current"
    fi
  fi

  now="$(date +%s)"
  remaining=$((TIMEOUT - (now - start)))
  if (( remaining <= 0 )); then
    continue
  fi
  if (( remaining < INTERVAL )); then
    sleep "$remaining"
  else
    sleep "$INTERVAL"
  fi
done
