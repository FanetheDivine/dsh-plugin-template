#!/bin/bash
# 按隔离 profile 记录的 gui.pid 精确停止本次实机测试启动的 GUI 进程，不影响本机其他进程。
# 用法：bash gui-down.sh <profile名>
set -euo pipefail

PROFILE=${1:?用法: bash gui-down.sh <profile名>}
if [ -z "${DSH_HOME:-}" ]; then
  echo "错误：DSH_HOME 未设置，拒绝停止未知进程" >&2
  exit 1
fi

# 拒绝触碰用户默认 ~/.dsh
node -e '
const path = require("node:path");
const os = require("node:os");
const norm = (p) => {
  const r = path.resolve(p).replace(/\\+/g, "/").replace(/\/+$/, "");
  return process.platform === "win32" ? r.toLowerCase() : r;
};
const userDsh = norm(path.join(os.homedir(), ".dsh"));
const isoHome = norm(process.argv[1]);
if (isoHome === userDsh || isoHome.startsWith(userDsh + "/") || userDsh.startsWith(isoHome + "/")) {
  console.error(`错误：gui-down.sh 拒绝在用户目录 (${userDsh}) 中操作`);
  process.exit(1);
}
' "$DSH_HOME"

if command -v cygpath >/dev/null 2>&1; then
  PDIR=$(cygpath -u "$DSH_HOME")/profiles/$PROFILE
else
  PDIR="$DSH_HOME/profiles/$PROFILE"
fi

PID_FILE="$PDIR/gui.pid"
if [ ! -f "$PID_FILE" ]; then
  echo "未找到 $PID_FILE，无需停止"
  exit 0
fi

PID=$(tr -d '\r\n ' <"$PID_FILE")
if ! printf '%s' "$PID" | grep -qE '^[1-9][0-9]*$'; then
  echo "错误：$PID_FILE 内容不是合法 PID：$PID" >&2
  exit 1
fi

if command -v taskkill >/dev/null 2>&1; then
  if MSYS_NO_PATHCONV=1 tasklist /FI "PID eq $PID" /NH 2>/dev/null | grep -qE "[[:space:]]$PID[[:space:]]"; then
    MSYS_NO_PATHCONV=1 taskkill /F /T /PID "$PID" >/dev/null
  fi
  if MSYS_NO_PATHCONV=1 tasklist /FI "PID eq $PID" /NH 2>/dev/null | grep -qE "[[:space:]]$PID[[:space:]]"; then
    echo "错误：未能停止隔离测试 GUI 进程 $PID" >&2
    exit 1
  fi
else
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID" 2>/dev/null || true
    for _ in 1 2 3 4 5; do
      kill -0 "$PID" 2>/dev/null || break
      sleep 1
    done
    if kill -0 "$PID" 2>/dev/null; then
      kill -9 "$PID" 2>/dev/null || true
    fi
  fi
  if kill -0 "$PID" 2>/dev/null; then
    echo "错误：未能停止隔离测试 GUI 进程 $PID" >&2
    exit 1
  fi
fi

rm -f "$PID_FILE"
echo "已停止隔离测试 GUI 进程 $PID"
